'use strict';
const {_electron}=require('playwright-core');const assert=require('node:assert/strict');const path=require('node:path');const fs=require('node:fs/promises');const os=require('node:os');
(async()=>{let a;const profile=await fs.mkdtemp(path.join(os.tmpdir(),'gs-win-qa-'));try{
 a=await _electron.launch({executablePath:process.env.GS_EXE,chromiumSandbox:true,args:['--user-data-dir='+profile],timeout:45000});
 const p=await a.firstWindow();p.setDefaultTimeout(20000);await p.waitForLoadState('domcontentloaded');
 const errors=[];p.on('pageerror',e=>errors.push(e.message));const info=await a.evaluate(({BrowserWindow,app})=>{const w=BrowserWindow.getAllWindows()[0];const v=w.webContents.getLastWebPreferences();return {sandbox:v.sandbox,contextIsolation:v.contextIsolation,nodeIntegration:v.nodeIntegration,noSandbox:app.commandLine.hasSwitch('no-sandbox'),title:w.getTitle()}});
 assert.equal(info.sandbox,true);assert.equal(info.contextIsolation,true);assert.equal(info.nodeIntegration,false);assert.equal(info.noSandbox,false);console.log('PASS Windows installed renderer security settings',info);
 await p.waitForFunction(()=>document.body.innerText.trim().length>100);assert.match(await p.title(),/GroundSurf/i);
 if(process.env.GS_APP==='thermal'){await p.locator('#metrics').waitFor({state:'visible'});assert.match(await p.locator('#metrics').innerText(),/3\.75 kW/);await p.locator('#d1-open').click();await p.locator('#deep').waitFor({state:'visible'});await p.locator('#d1-closed').click();await p.locator('#metrics').waitFor({state:'visible'});console.log('PASS Thermal closed/open workflow and default screening metric');}
 assert.deepEqual(errors,[]);await p.screenshot({path:process.env.GS_SCREENSHOT});console.log('PASS Windows installed startup and rendered interface');
 }finally{if(a){await a.evaluate(({BrowserWindow})=>BrowserWindow.getAllWindows().forEach(w=>w.destroy())).catch(()=>{});await a.close().catch(()=>{});}await fs.rm(profile,{recursive:true,force:true});}})().catch(e=>{console.error(e);process.exitCode=1});
