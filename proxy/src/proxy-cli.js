#!/usr/bin/env node
// Generic loopback HTTP proxy. Browser origins are unrestricted.
import { createProxyServer, listen, DEFAULT_CONFIG, PROXY_VERSION } from './proxy-server.js';
import { appendFileSync, mkdirSync, statSync, renameSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { randomUUID } from 'node:crypto';

const args = process.argv.slice(2);
const help = `Universal HTTP Proxy
Usage: node src/proxy-cli.js [--port 8080] [--help] [--version]

Options:
  --port PORT         Listening port (default: 8080; next 10 ports as fallback)
  --help              Show help
  --version           Show version
  --allow-origin URL  Legacy option, accepted but ignored (all origins allowed)

Environment:
  PROXY_LOG_PATH         Log file (default: logs/proxy.log relative to working directory)
  PROXY_ALLOWED_ORIGINS  Legacy variable, ignored

All browser origins and direct HTTP clients are accepted. Listener is loopback-only.
Public HTTP(S) destinations only; no origin or destination-domain allowlist.`;
if (args.includes('--help') || args.includes('-h')) { console.log(help); process.exit(0); }
if (args.includes('--version')) { console.log(PROXY_VERSION); process.exit(0); }

const logPath = resolve(process.env.PROXY_LOG_PATH || 'logs/proxy.log');
const sessionId=randomUUID();
const startedAt=Date.now();
let log;
try {
  mkdirSync(dirname(logPath), {recursive: true});
  if (statSync(logPath, {throwIfNoEntry: false})?.size > 5 * 1024 * 1024) renameSync(logPath, logPath + '.1');
  appendFileSync(logPath, '', {mode: 0o600});
  log = entry => {
    const line = JSON.stringify({time:new Date().toISOString(),level:'info',sessionId,pid:process.pid,...entry});
    console.log(line);
    try { appendFileSync(logPath, line + '\n'); }
    catch { console.error('[ERROR] Unable to write proxy log file.'); }
  };
} catch {
  console.error('[ERROR] Unable to create proxy log file: ' + logPath);
  process.exit(1);
}
log({event:'startup',version:PROXY_VERSION,nodeVersion:process.version,platform:process.platform,arch:process.arch,logPath});
let port=DEFAULT_CONFIG.port;
let legacyOriginOptions=0;
try {
  for (let i=0;i<args.length;i++) {
    if(args[i]==='--port') {
      if(!args[i+1]) throw Error('Missing --port value.');
      port=Number(args[++i]);
    } else if(args[i]==='--allow-origin') {
      if(!args[i+1]||args[i+1].startsWith('--')) throw Error('Missing legacy --allow-origin value.');
      legacyOriginOptions++;i++;
    } else throw Error('Unknown option. Use --help.');
  }
  if(!Number.isInteger(port)||port<1024||port>65525) throw Error('Invalid port (1024–65525).');
} catch(error) {
  log({event:'configuration-error',level:'error',errorCode:'INVALID_CONFIGURATION'});
  console.error(error.message);process.exit(1);
}
if(legacyOriginOptions||process.env.PROXY_ALLOWED_ORIGINS) {
  log({event:'legacy-origin-config-ignored',level:'warn',legacyOptionCount:legacyOriginOptions,legacyEnvironmentVariable:Boolean(process.env.PROXY_ALLOWED_ORIGINS)});
}
const host='127.0.0.1';
log({event:'configuration',requestedPort:port,bindHost:host,originPolicy:'any',targetPolicy:'public-http-https',...DEFAULT_CONFIG,port});

async function main() {
  const server=createProxyServer({port,logger:log});
  try {
    const actual=await listen(server,port,host,log);
    log({event:'started',host,port:actual,requestedPort:port,proxyUrl:'http://localhost:'+actual,healthUrl:'http://localhost:'+actual+'/health',durationMs:Date.now()-startedAt,originPolicy:'any'});
    console.log(`Universal HTTP Proxy v${PROXY_VERSION}
[OK] Listening on ${host}:${actual}

Proxy URL: http://localhost:${actual}
Health: http://localhost:${actual}/health
Log file: ${logPath}
Browser origins: any (no allowlist, no --allow-origin needed)
Targets: public HTTP(S) APIs; listener: loopback only
[WARNING] Any website permitted by browser local-network access can use this proxy. Stop it when not needed.

Press Ctrl+C to stop.`);
    let closing=false;
    for(const signal of ['SIGINT','SIGTERM']) process.on(signal,()=>{
      if(closing)return;
      closing=true;
      log({event:'stopping',signal,uptimeMs:Date.now()-startedAt,...server.getProxyStats()});
      const forced=setTimeout(()=>{server.closeAllConnections();},5000);
      forced.unref();
      server.close(()=>{
        clearTimeout(forced);
        log({event:'stopped',uptimeMs:Date.now()-startedAt,...server.getProxyStats()});
        process.exit(0);
      });
    });
  } catch(error) {
    log({event:'startup-error',level:'error',errorCode:/^[A-Z0-9_]+$/.test(error.code||'')?error.code:'START_FAILED',durationMs:Date.now()-startedAt});
    console.error('Unable to start proxy:',error.message);process.exitCode=1;
  }
}
main();
