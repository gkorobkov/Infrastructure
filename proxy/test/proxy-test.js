import { test, before, after } from 'node:test';
import assert from 'node:assert/strict';
import http from 'node:http';
import { createProxyServer, listen, PROXY_VERSION } from '../src/proxy-server.js';
import { isPublicIP, parseTarget, resolvePublicTarget, filterHeaders } from '../src/proxy-security.js';

let upstream, server, origin, upstreamPort, proxyUrl;
const permitted='http://localhost:5173';

test('health uses the general product identifier', async()=>{
  const response = await fetch(proxyUrl + '/health');
  const health=await response.json();
  assert.equal(health.service, 'universal-http-proxy');assert.equal(health.version,PROXY_VERSION);
});
function bind(server){return new Promise(resolve=>server.listen(0,'127.0.0.1',()=>resolve(server.address().port)));}
function close(server){return new Promise(resolve=>server.close(resolve));}
function incomingBody(request){return new Promise((resolve,reject)=>{let chunks=[];request.on('data',data=>chunks.push(data));request.on('end',()=>resolve(Buffer.concat(chunks)));request.on('error',reject);});}

before(async()=>{
  upstream=http.createServer(async(req,res)=>{
    if(req.url==='/events'){
      res.writeHead(200,{'Content-Type':'text/event-stream'});
      res.write('data: first\n\n');
      setTimeout(()=>res.end('data: second\n\n'),65);return;
    }
    if(req.url==='/redirect') {res.writeHead(302,{Location:'/final'});res.end();return;}
    if(req.url==='/final'){res.writeHead(200);res.end('redirected');return;}
    if(req.url==='/fail'){res.writeHead(429,{'Content-Type':'text/plain','Retry-After':'12'});res.end('slow down');return;}
    const body=await incomingBody(req);
    res.writeHead(200,{'Content-Type':'application/json','X-Upstream-Custom':'yes','X-Proxy-Request-ID':'upstream-id'});
    res.end(JSON.stringify({method:req.method,url:req.url,headers:req.headers,bodyBase64:body.toString('base64')}));
  });
  upstreamPort=await bind(upstream);
  server=createProxyServer({port:0,resolveTarget:async()=> (_host,opts,callback)=>opts?.all ? callback(null,[{address:'127.0.0.1',family:4}]) : callback(null,'127.0.0.1',4)});
  const port=await listen(server,0);proxyUrl=`http://127.0.0.1:${port}`;
  origin=`http://example.test:${upstreamPort}`;
});
after(async()=>{await close(server);await close(upstream);});

function proxyHeaders(url,extra={}){return {Origin:permitted,'X-Proxy-Target-URL':url,...extra};}

test('health and unknown route',async()=>{
  const r=await fetch(proxyUrl+'/health',{headers:{Host:`127.0.0.1:${server.address().port}`}});
  assert.equal(r.status,200);assert.equal((await r.json()).status,'ok');
  const r2=await fetch(proxyUrl+'/missing');assert.equal(r2.status,404);
});
test('preflight includes requested authorization and target header',async()=>{
  const r=await fetch(proxyUrl+'/proxy',{method:'OPTIONS',headers:{Origin:permitted,'Access-Control-Request-Method':'POST','Access-Control-Request-Headers':'authorization, content-type, x-proxy-target-url'}});
  assert.equal(r.status,204);assert.match(r.headers.get('access-control-allow-headers'),/authorization/);
  assert.equal(r.headers.get('access-control-allow-origin'),'*');
});
test('any browser origin and direct clients work without approval',async()=>{
  for(const source of [undefined,'https://client.example','https://another.example:8443','http://localhost:18743','null']){
    const headers={'X-Proxy-Target-URL':origin,...(source!==undefined?{Origin:source}:{})};
    const r=await fetch(proxyUrl+'/proxy',{headers});
    assert.equal(r.status,200);assert.equal(r.headers.get('access-control-allow-origin'),'*');
    assert.equal(r.headers.get('access-control-allow-credentials'),null);
    assert.equal((await r.json()).headers.origin,undefined);
  }
});
test('request method, repeated query, headers, body bytes and response headers',async()=>{
  const body=Buffer.from([0,255,34,3,128,61]);
  const target=origin+'/echo?a=1&a=2&empty=&x=%2F';
  const r=await fetch(proxyUrl+'/proxy',{method:'POST',headers:proxyHeaders(target,{'Content-Type':'application/octet-stream','Authorization':'Bearer secret','X-Custom':'yes'}),body});
  assert.equal(r.status,200);assert.equal(r.headers.get('x-upstream-custom'),'yes');
  const data=await r.json();assert.equal(data.method,'POST');assert.equal(data.url,'/echo?a=1&a=2&empty=&x=%2F');
  assert.equal(data.headers.authorization,'Bearer secret');assert.equal(data.headers['x-custom'],'yes');assert.equal(data.headers['x-proxy-target-url'],undefined);
  assert.equal(data.headers.origin,undefined);assert.equal(data.bodyBase64,body.toString('base64'));
});
test('multipart passes through unchanged',async()=>{
  const data=new FormData();data.set('file',new Blob([Buffer.from([0,1,2,255])]),'test.bin');data.set('name','русский');
  const expected=await new Response(data).arrayBuffer();
  const r=await fetch(proxyUrl+'/proxy',{method:'POST',headers:proxyHeaders(origin+'/upload'),body:data});
  const received=await r.json();assert.match(received.headers['content-type'],/^multipart\/form-data; boundary=/);
  // Multipart boundary is generated anew by fetch, so verify payload structure, not separately-generated bytes.
  const raw=Buffer.from(received.bodyBase64,'base64');assert.ok(raw.includes(Buffer.from('test.bin')));assert.ok(raw.includes(Buffer.from([0,1,2,255])));
  assert.ok(expected.byteLength>0);
});
test('external HTTP failures are returned unchanged',async()=>{
  const r=await fetch(proxyUrl+'/proxy',{headers:proxyHeaders(origin+'/fail')});
  assert.equal(r.status,429);assert.equal(await r.text(),'slow down');assert.equal(r.headers.get('retry-after'),'12');
});
test('SSE streams first event before end',async()=>{
  const r=await fetch(proxyUrl+'/proxy',{headers:proxyHeaders(origin+'/events')});
  assert.equal(r.headers.get('content-type'),'text/event-stream');
  const reader=r.body.getReader(),decoder=new TextDecoder();
  const first=await reader.read();assert.match(decoder.decode(first.value),/first/);
  const second=await reader.read();assert.match(decoder.decode(second.value),/second/);
});
test('redirect follows safely',async()=>{
  const r=await fetch(proxyUrl+'/proxy',{headers:proxyHeaders(origin+'/redirect')});
  assert.equal(r.status,200);assert.equal(await r.text(),'redirected');
});
test('target URL validation and private IPv4/IPv6 blocked',async()=>{
  // Test forbidden targets with production DNS/address policy (no injected resolver).
  const protectedServer=createProxyServer({port:0});
  const protectedPort=await listen(protectedServer,0);
  try {
    for(const url of ['http://127.0.0.1/','http://192.168.1.2/','http://[::1]/','http://169.254.169.254/']) {
      const r=await fetch('http://127.0.0.1:'+protectedPort+'/proxy',{headers:proxyHeaders(url)});
      assert.equal(r.status,403,'Must reject '+url);
    }
  } finally { await close(protectedServer); }
  for(const address of ['127.0.0.1','192.168.3.3','10.0.0.1','169.254.169.254','::1','fe80::1','fc00::1','::ffff:127.0.0.1'])assert.equal(isPublicIP(address),false,address);
  assert.equal(isPublicIP('1.1.1.1'),true);
  assert.throws(()=>parseTarget('file:///etc/passwd'));
  await assert.rejects(()=>resolvePublicTarget(new URL('http://example.test'),async()=>[{address:'127.0.0.1',family:4}]),{code:'PROXY_TARGET_FORBIDDEN'});
});
test('request header filtering removes routing and browser headers',()=>{
  const actual=filterHeaders({host:'x',origin:'https://example.test','x-proxy-target-url':'url',authorization:'x',connection:'x-evil', 'x-evil':'yes', 'content-type':'application/json'},'request');
  assert.deepEqual(actual,{authorization:'x','content-type':'application/json'});
});


test('dynamic loopback port health, preflight and relay', async()=>{
  const browserOrigin='http://localhost:52268';
  for(const endpoint of ['/health','/proxy']) {
    const r=await fetch(proxyUrl+endpoint,{headers:proxyHeaders(origin,{Origin:browserOrigin})});
    assert.equal(r.status,200);
    assert.equal(r.headers.get('access-control-allow-origin'),'*');
    await r.text();
  }
  const r=await fetch(proxyUrl+'/proxy',{method:'OPTIONS',headers:{Origin:browserOrigin,'Access-Control-Request-Method':'GET','Access-Control-Request-Headers':'api-key, x-proxy-target-url'}});
  assert.equal(r.status,204);
});

test('request logs contain rejection and request ID',async()=>{
  const entries=[];
  const logged=createProxyServer({port:0,logger:entry=>entries.push(entry)});
  const port=await listen(logged,0);
  try {
    const r=await fetch(`http://127.0.0.1:${port}/proxy`,{headers:proxyHeaders('http://127.0.0.1/?key=hidden-secret',{Authorization:'Bearer hidden-secret'})});
    await r.text();
    await new Promise(resolve=>setImmediate(resolve));
    const finished=entries.find(x=>x.event==='request');
    assert.equal(finished.requestId,r.headers.get('x-proxy-request-id'));
    assert.equal(finished.errorCode,'PROXY_TARGET_FORBIDDEN');
    assert.equal(finished.status,403);
    assert.ok(entries.some(x=>x.event==='target-resolution-error' && x.errorCode==='PROXY_TARGET_FORBIDDEN'));
    assert.equal(logged.getProxyStats().failed,1);
    assert.ok(!JSON.stringify(entries).includes('hidden-secret'));
  } finally {await close(logged);}
});

test('any origin works for health, browser preflight, and relay without configuration', async()=>{
  for(const source of ['https://client.example','https://another.example:444','http://localhost:18743','null']){
    const preflight={'Access-Control-Request-Method':'GET','Access-Control-Request-Private-Network':'true',Origin:source};
    for (const endpoint of ['/health','/proxy']) {
      const opt=await fetch(proxyUrl+endpoint,{method:'OPTIONS',headers:{...preflight,'Access-Control-Request-Headers':'api-key, x-proxy-target-url, x-custom'}});
      assert.equal(opt.status,204);assert.equal(opt.headers.get('access-control-allow-origin'),'*');
      assert.equal(opt.headers.get('access-control-allow-private-network'),'true');
      assert.match(opt.headers.get('access-control-allow-headers'),/api-key/);
    }
    const health=await fetch(proxyUrl+'/health',{headers:{Origin:source}});
    assert.equal(health.status,200);assert.equal(health.headers.get('access-control-allow-origin'),'*');await health.text();
    const relay=await fetch(proxyUrl+'/proxy',{headers:proxyHeaders(origin+'/readyz',{Origin:source,'api-key':'fixture'})});
    assert.equal(relay.status,200);assert.equal(relay.headers.get('access-control-allow-origin'),'*');
    assert.equal((await relay.json()).headers['api-key'],'fixture');
  }
});
test('request lifecycle logs upstream timing, status, bytes and redirects without secrets',async()=>{
  const entries=[];
  const logged=createProxyServer({port:0,logger:entry=>entries.push(entry),
    resolveTarget:async()=> (_host,opts,callback)=>opts?.all ? callback(null,[{address:'127.0.0.1',family:4}]) : callback(null,'127.0.0.1',4)});
  const port=await listen(logged,0);
  const local='http://127.0.0.1:'+port;
  try {
    const secret='very-private-fixture-secret';
    const body=Buffer.from(secret);
    const r=await fetch(local+'/proxy',{method:'POST',headers:proxyHeaders(origin+'/echo?key='+secret,{Origin:'https://client.example','Authorization':'Bearer '+secret,'api-key':secret}),body});
    const result=await r.text();
    await new Promise(resolve=>setImmediate(resolve));
    const requestId=r.headers.get('x-proxy-request-id');
    assert.notEqual(requestId,'upstream-id');
    const events=entries.filter(x=>x.requestId===requestId);
    for(const event of ['request-start','target-resolution-start','target-resolution-complete','upstream-start','upstream-connected','upstream-response','request'])assert.ok(events.some(x=>x.event===event),event);
    const final=events.find(x=>x.event==='request');
    assert.equal(final.clientOrigin,'https://client.example');
    assert.equal(final.targetHost,'example.test');assert.equal(final.targetPort,upstreamPort);
    assert.equal(final.upstreamStatus,200);assert.equal(final.status,200);
    assert.equal(final.uploadBytes,body.length);assert.equal(final.downloadBytes,Buffer.byteLength(result));
    assert.equal(final.completed,true);assert.equal(final.activeRequests,0);
    const redirect=await fetch(local+'/proxy',{headers:proxyHeaders(origin+'/redirect')});
    await redirect.text();await new Promise(resolve=>setImmediate(resolve));
    assert.ok(entries.some(x=>x.event==='upstream-redirect' && x.upstreamStatus===302));
    assert.equal(entries.find(x=>x.event==='request' && x.requestId===redirect.headers.get('x-proxy-request-id')).redirects,1);
    assert.equal(logged.getProxyStats().requests,2);assert.equal(logged.getProxyStats().active,0);
    assert.ok(!JSON.stringify(entries).includes(secret));assert.ok(!JSON.stringify(entries).includes('/echo?'));
  } finally {await close(logged);}
});
test('origin policy does not bypass Host or destination protections',async()=>{
  const protectedServer=createProxyServer({port:0});
  const p=await listen(protectedServer,0);
  try {
    for(const source of [undefined,'https://any.example','null']){
      const r=await fetch('http://127.0.0.1:'+p+'/proxy',{headers:{'X-Proxy-Target-URL':'http://127.0.0.1/',...(source?{Origin:source}:{})}});
      assert.equal(r.status,403);assert.equal((await r.json()).error.code,'PROXY_TARGET_FORBIDDEN');
    }
    const host=await new Promise((resolve,reject)=>{
      http.get({hostname:'127.0.0.1',port:p,path:'/health',headers:{Host:'untrusted.example:'+p}},res=>{
        let body='';res.setEncoding('utf8');res.on('data',chunk=>body+=chunk);
        res.on('end',()=>resolve({status:res.statusCode,body:JSON.parse(body)}));
      }).on('error',reject);
    });
    assert.equal(host.status,403);assert.equal(host.body.error.code,'PROXY_HOST_FORBIDDEN');
  } finally {await close(protectedServer);}
});
