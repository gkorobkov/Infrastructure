import { test } from 'node:test';
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { mkdtempSync, rmSync, readFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { once } from 'node:events';
import net from 'node:net';

const cli=fileURLToPath(new URL('../src/proxy-cli.js',import.meta.url));
for(const legacy of [false,true]) {
  test(`CLI accepts all origins and writes lifecycle logs (legacy options: ${legacy})`,{timeout:15000},async()=>{
    const dir=mkdtempSync(join(tmpdir(),'proxy-cli-'));
    const logPath=join(dir,'proxy.log');
    const occupied=net.createServer();
    await new Promise(resolve=>occupied.listen(0,'127.0.0.1',resolve));
    const port=occupied.address().port;
    if(port>65525){await new Promise(resolve=>occupied.close(resolve));throw Error('Unexpected ephemeral port');}
    const child=spawn(process.execPath,[cli,'--port',String(port),...(legacy?['--allow-origin','https://not-current.example']:[])],{
      cwd:dir,env:{...process.env,PROXY_ALLOWED_ORIGINS:legacy?'obsolete-value':'',PROXY_LOG_PATH:logPath},stdio:['ignore','pipe','pipe']
    });
    const closed=once(child,'close');
    let output='';
    try {
      await new Promise((resolve,reject)=>{
        const timer=setTimeout(()=>reject(Error('Startup timed out: '+output)),10000);
        child.stdout.on('data',data=>{
          output+=data;
          if(output.includes('Press Ctrl+C to stop.')){clearTimeout(timer);resolve();}
        });
        child.once('error',error=>{clearTimeout(timer);reject(error);});
        child.once('exit',()=>{clearTimeout(timer);reject(Error('Exited before startup: '+output));});
      });
      assert.match(output,/Browser origins: any/);
      const startup=output.split('\n').filter(line=>line.startsWith('{')).map(line=>JSON.parse(line));
      const started=startup.find(x=>x.event==='started');
      assert.ok(started.port>port);assert.equal(started.originPolicy,'any');
      assert.ok(startup.some(x=>x.event==='listen-fallback'&&x.port===port));
      assert.ok(startup.some(x=>x.event==='startup'&&x.nodeVersion&&x.platform&&x.arch));
      assert.equal(startup.some(x=>x.event==='legacy-origin-config-ignored'),legacy);
      for(const origin of ['https://client.example','https://other.example','http://localhost:18743','null']){
        const r=await fetch('http://127.0.0.1:'+started.port+'/health',{headers:{Origin:origin}});
        assert.equal(r.status,200);assert.equal(r.headers.get('access-control-allow-origin'),'*');await r.text();
      }
      child.kill('SIGTERM');await closed;
      const events=readFileSync(logPath,'utf8').trim().split('\n').map(line=>JSON.parse(line));
      assert.equal(new Set(events.map(x=>x.sessionId)).size,1);
      assert.ok(events.some(x=>x.event==='request-start'&&x.clientOrigin==='https://client.example'));
      assert.ok(events.some(x=>x.event==='request'&&x.status===200));
      if(process.platform!=='win32') {
        const stopped=events.find(x=>x.event==='stopped');
        assert.equal(stopped.requests,4);assert.equal(stopped.active,0);assert.equal(stopped.failed,0);
      }
    } finally {
      if(child.exitCode===null&&child.signalCode===null)child.kill();
      await closed;
      await new Promise(resolve=>occupied.close(resolve));
      rmSync(dir,{recursive:true,force:true});
    }
  });
}
