'use strict';
const {app, BrowserWindow, session, dialog, protocol} = require('electron');
const fs = require('node:fs');
const path = require('node:path');
const url = 'groundsurf://app/index.html';
protocol.registerSchemesAsPrivileged([{scheme:'groundsurf',privileges:{standard:true,secure:true,supportFetchAPI:true}}]);
app.setName('GroundSurf Slope Stability');
app.enableSandbox();
let window;
async function start(){
  const ses = session.fromPartition('groundsurf-slope-desktop');
  ses.setPermissionRequestHandler((_w,_permission,callback)=>callback(false));
  ses.setPermissionCheckHandler(()=>false);
  ses.webRequest.onBeforeRequest({urls:['http://*/*','https://*/*','ws://*/*','wss://*/*']},(_details,callback)=>callback({cancel:true}));
  const payload = fs.readFileSync(path.join(__dirname,'GroundSurf-Slope-S056.html'));
  ses.protocol.handle('groundsurf',request=>request.url===url
    ?new Response(payload,{headers:{'Content-Type':'text/html; charset=utf-8','Content-Security-Policy':"default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; img-src data:; connect-src 'none'; object-src 'none'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'"}})
    :new Response('Not found',{status:404}));
  window = new BrowserWindow({title:'GroundSurf Slope Stability',width:1440,height:900,minWidth:760,minHeight:540,backgroundColor:'#212121',autoHideMenuBar:true,icon:path.join(__dirname,'groundsurf.svg'),webPreferences:{session:ses,sandbox:true,contextIsolation:true,nodeIntegration:false,webSecurity:true,devTools:false,webviewTag:false,allowRunningInsecureContent:false}});
  window.removeMenu();
  window.webContents.setWindowOpenHandler(()=>({action:'deny'}));
  window.webContents.on('will-navigate',e=>e.preventDefault());
  window.webContents.on('will-redirect',e=>e.preventDefault());
  window.webContents.on('will-attach-webview',e=>e.preventDefault());
  window.webContents.on('before-input-event',(e,input)=>{
    if(input.type==='keyDown'&&input.key==='F11'){window.setFullScreen(!window.isFullScreen());e.preventDefault();}
  });
  ses.on('will-download',(event,item,contents)=>{
    if(contents!==window.webContents||!item.getURL().startsWith('blob:groundsurf://app/')){event.preventDefault();return;}
    const name=path.basename(item.getFilename());
    if(!/^[A-Za-z0-9._-]+\.json$/i.test(name)){event.preventDefault();return;}
    item.setSaveDialogOptions({title:'Save GroundSurf investigation',defaultPath:path.join(app.getPath('downloads'),name),properties:['showOverwriteConfirmation']});
    item.once('done',(_event,state)=>{if(state==='interrupted')dialog.showErrorBox('Save failed','Try another local folder.');});
  });
  await window.loadURL(url);
  return window;
}
const ready=app.whenReady().then(start);
ready.catch(e=>{console.error(e);dialog.showErrorBox('GroundSurf startup failed',e.message);app.exit(1);});
app.on('window-all-closed',()=>app.quit());
module.exports={ready};
