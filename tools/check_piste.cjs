// Offline navigation, audio routing and cue timeline with a simulated media clock.
const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict')
const html=fs.readFileSync(process.argv[2],'utf8')
assert(!html.includes('VIDEO_BASE64'))
const bytes=Buffer.from(html.split('data:video/mp4;base64,')[1].split('"')[0],'base64')
assert(bytes.equals(fs.readFileSync(process.argv[3])))
function element(){return {style:{},children:[],append(el){this.children.push(el)},setAttribute(k,v){this[k]=v}}}
const nodes={},buttons=Array.from({length:4},element)
const nav=[...html.matchAll(/data-t="([0-9.]+)"/g)].map(m=>({dataset:{t:m[1]}}))
const document={
 createElement:element,querySelectorAll:s=>s==='nav button'?nav:buttons,
 querySelector(s){if(!nodes[s]&&s[0]==='#')assert(html.includes('id="'+s.slice(1)+'"'));return nodes[s]??=element()}
}
const v=document.querySelector('video')
Object.assign(v,{paused:true,playbackRate:1,currentTime:0,async play(){this.paused=false;this.onplaying()}})
let active=0,decoded=0
class AudioContext {
 constructor(){this.currentTime=0}
 async resume(){}
 async decodeAudioData(buffer){
  const wav=Buffer.from(buffer)
  assert.equal(wav.toString('ascii',0,4),'RIFF')
  assert.equal(wav.readUInt32LE(24),32000)
  assert.equal(wav.length,3200044)
  decoded++
  return {duration:25}
 }
 createBufferSource(){
  return {playbackRate:{},connect(){},disconnect(){},stop(){active--},
   start(t,offset){assert.equal(offset,v.currentTime);assert.equal(t,0);active++}}
 }
}
const page=vm.createContext({document,AudioContext,atob,requestAnimationFrame(){},cancelAnimationFrame(){}})
const run=code=>vm.runInContext(code,page,{timeout:12000})
run(html.split('<script>')[1].split('</script>')[0])
const wait=()=>new Promise(done=>setImmediate(done))
async function check(){
 assert.equal(run('data.db.length'),600)
 assert.equal(nav.length,5)
 const count=run('data.steps.length')
 assert.equal(nodes['#rose'].children.length,count)
 assert.equal(nodes['#seek'].children.length,count)
 const labels=new Set()
 for(let n=0;n<600;n++){
  v.currentTime=n/24
  v.onseeked()
  labels.add(nodes['#hit'].textContent)
  assert.equal(nodes['#where'].textContent.includes('Vosges'),n>=360)
  const gain=parseFloat(nodes['#gain'].style.width)
  assert(gain>=0&&gain<=100)
  if(n<360)assert.equal(gain,0)
 }
 for(const type of ['Neige','Boue','Feuilles','Cailloux'])assert(labels.has(type))
 for(const btn of nav){btn.onclick();assert.equal(v.currentTime,+btn.dataset.t)}
 nav[0].onclick()
 for(const i of [2,1,2,3,0,1,0]){
  buttons[i].onclick()
  await wait()
  assert.equal(active,i===0?0:1)
  assert.equal(v.muted,i!==0)
  assert.equal(buttons[i]['aria-pressed'],'true')
  assert.equal(v.currentTime,15)
 }
 buttons[1].onclick()
 v.paused=true
 v.onpause()
 await wait()
 assert.equal(active,0)
 assert.equal(decoded,3)
 console.log('Lecteur • 600 positions, '+count+' contacts, 5 repères, 4 modes, 3 pistes PCM, pause et reprise')
}
check().catch(error=>{console.error(error);process.exitCode=1})
