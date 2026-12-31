const {app,BrowserWindow,shell,session}=require('electron')
const path=require('node:path')
let win
function launch(){
 win=new BrowserWindow({title:'Ascent',backgroundColor:'#0a101a',width:1250,height:850,minWidth:360,minHeight:560,autoHideMenuBar:true,icon:path.join(__dirname,'icon.png'),webPreferences:{nodeIntegration:false,sandbox:true,contextIsolation:true,webSecurity:true,webviewTag:false}})
 const open=url=>{try{const u=new URL(url);if(['https:','http:'].includes(u.protocol)||(u.protocol==='obsidian:'&&u.hostname==='open'))shell.openExternal(url)}catch{}}
 win.webContents.setWindowOpenHandler(({url})=>{open(url);return {action:'deny'}})
 win.webContents.on('will-navigate',(event,url)=>{event.preventDefault();open(url)})
 session.defaultSession.setPermissionRequestHandler((wc,permission,reply)=>reply(false))
 win.loadFile(path.join(__dirname,'index.html'))
}
if(!app.requestSingleInstanceLock()){app.quit()}else{
 app.on('second-instance',()=>{if(win){win.restore();win.focus()}})
 app.whenReady().then(launch)
 app.on('window-all-closed',()=>app.quit())
}
