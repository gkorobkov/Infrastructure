import http from 'node:http';
import crypto from 'node:crypto';
import { ProxyError, reportError } from './proxy-errors.js';
import { forward } from './proxy-forward.js';
import { safeHost } from './proxy-security.js';

export const PROXY_VERSION = '1.1.0';
export const DEFAULT_CONFIG = Object.freeze({
  port:8080, connectTimeoutMs:15000, idleTimeoutMs:120000,
  maxBodyBytes:20*1024*1024, maxRedirects:5,
});
const methods = ['GET','POST','PUT','PATCH','DELETE','HEAD','OPTIONS'];

function httpToken(value){return /^[!#$%&'*+.^_`|~0-9a-z-]+$/i.test(value);}
function clientOrigin(value) {
  if (value === undefined) return 'none';
  if (value === 'null') return 'opaque';
  // Log only a canonical Origin, never unvalidated header values.
  try {
    const url = new URL(value);
    if (['http:', 'https:'].includes(url.protocol) && url.origin === value) return url.origin;
  } catch {}
  return 'other';
}

function preflight(request,response,allowedMethods) {
  const desired=request.headers['access-control-request-method'].toUpperCase();
  if(!allowedMethods.includes(desired)) throw new ProxyError(405,'PROXY_METHOD_NOT_ALLOWED','Unsupported method.');
  const wanted=request.headers['access-control-request-headers']||'';
  const headers=wanted.split(',').map(h=>h.trim().toLowerCase()).filter(Boolean);
  if(headers.some(h=>!httpToken(h))) throw new ProxyError(400,'PROXY_INVALID_HEADER','Invalid preflight header.');
  response.setHeader('Access-Control-Allow-Methods',allowedMethods.join(', '));
  response.setHeader('Access-Control-Allow-Headers',headers.join(', '));
  response.setHeader('Access-Control-Max-Age','600');
  if(request.headers['access-control-request-private-network']==='true') response.setHeader('Access-Control-Allow-Private-Network','true');
  response.writeHead(204);response.end();
}

export function createProxyServer(options={}) {
  const config = {
    ...DEFAULT_CONFIG,
    lookupDns: options.lookupDns,
    ...(options.resolveTarget ? {resolveTarget:options.resolveTarget} : {}),
    ...Object.fromEntries(Object.keys(DEFAULT_CONFIG).filter(k=>options[k]!==undefined).map(k=>[k,options[k]])),
  };
  const stats={requests:0,active:0,completed:0,failed:0,aborted:0,health:0,preflights:0,relay:0,uploadBytes:0,downloadBytes:0};
  const server = http.createServer(async(request,response)=>{
    const requestId = crypto.randomUUID();
    const started = Date.now();
    const method=methods.includes(request.method)?request.method:'OTHER';
    const endpoint=['/health','/proxy'].includes(request.url)?request.url:'unknown';
    const isPreflight=method==='OPTIONS' && Boolean(request.headers['access-control-request-method']);
    const context={requestId,method,endpoint,clientOrigin:clientOrigin(request.headers.origin),preflight:isPreflight,
      privateNetworkPreflight:isPreflight && request.headers['access-control-request-private-network']==='true'};
    const metrics={uploadBytes:0,downloadBytes:0,redirects:0};
    const trace=(event,details={})=>options.logger?.({event,...context,durationMs:Date.now()-started,...details});
    let errorCode;
    stats.requests++;stats.active++;
    if(isPreflight) stats.preflights++;
    else if(endpoint==='/health') stats.health++;
    else if(endpoint==='/proxy') stats.relay++;
    trace('request-start',{activeRequests:stats.active});
    response.once('close', () => {
      stats.active--;
      const completed=response.writableFinished;
      const status=response.headersSent?response.statusCode:null;
      if(completed) stats.completed++; else stats.aborted++;
      if(errorCode || status>=400 || !completed) stats.failed++;
      stats.uploadBytes+=metrics.uploadBytes;
      stats.downloadBytes+=metrics.downloadBytes;
      trace('request',{level:!completed||status>=500?'error':status>=400?'warn':'info',
        status,completed,...metrics,activeRequests:stats.active,...(errorCode?{errorCode}:{}),
        ...(!completed&&!errorCode?{errorCode:'PROXY_CLIENT_DISCONNECTED'}:{})});
    });
    response.setHeader('X-Proxy-Request-ID',requestId);
    response.setHeader('X-Content-Type-Options','nosniff');
    // No origin allowlist: any browser or non-browser client may use the
    // loopback proxy without credentials/cookies being implicit.
    response.setHeader('Access-Control-Allow-Origin','*');
    response.setHeader('Access-Control-Expose-Headers','*');
    try {
      const localPort=server.address()?.port || config.port;
      if(!safeHost(request.headers.host,localPort)) throw new ProxyError(403,'PROXY_HOST_FORBIDDEN','Invalid Host header.');
      if(request.url==='/health') {
        if(isPreflight) { preflight(request,response,['GET']); return; }
        if(request.method!=='GET') throw new ProxyError(405,'PROXY_METHOD_NOT_ALLOWED','Unsupported health method.');
        const result=Buffer.from(JSON.stringify({status:'ok',service:'universal-http-proxy',version:PROXY_VERSION}));
        response.writeHead(200,{'Content-Type':'application/json; charset=utf-8','Content-Length':result.length,'Cache-Control':'no-store'});response.end(result);return;
      }
      if(request.url!=='/proxy') throw new ProxyError(404,'PROXY_NOT_FOUND','Unknown proxy endpoint.');
      if(isPreflight) { preflight(request,response,methods); return; }
      if(!methods.includes(request.method)) throw new ProxyError(405,'PROXY_METHOD_NOT_ALLOWED','Unsupported HTTP method.');
      await forward(request,response,{...config,metrics,trace});
    } catch(error) {
      errorCode=error instanceof ProxyError?error.code:'PROXY_TARGET_CONNECTION_ERROR';
      trace('request-error',{level:'error',errorCode,...metrics});
      reportError(response,error,requestId);
    }
  });
  server.maxHeadersCount=100;
  server.headersTimeout=15000;
  server.requestTimeout=120000;
  server.getProxyStats=()=>({...stats});
  return server;
}

export async function listen(server,port=8080,host='127.0.0.1',logger) {
  for(let candidate=port;candidate<=port+10;candidate++) {
    logger?.({event:'listen-attempt',host,port:candidate});
    try {
      await new Promise((resolve,reject)=>{
        const fail=error=>{server.off('listening',onListening);reject(error);};
        const onListening=()=>{server.off('error',fail);resolve();};
        server.once('error',fail);
        server.once('listening',onListening);
        server.listen(candidate,host);
      });
      return server.address().port;
    } catch(error) {
      if(error.code!=='EADDRINUSE'||candidate===port+10)throw error;
      logger?.({event:'listen-fallback',level:'warn',host,port:candidate,nextPort:candidate+1,errorCode:'EADDRINUSE'});
    }
  }
}
