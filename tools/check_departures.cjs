// Exercise all six mixes with a deterministic transport and actual embedded PCM.
const fs=require("node:fs"), assert=require("node:assert/strict"), vm=require("node:vm")
const html=fs.readFileSync(process.argv[2],"utf8")
assert(!/https?:\/\//.test(html))
const els={}, buttons=[], active=new Set()
function element(){return {setAttribute(k,v){this[k]=v},getContext(){return {fillRect(){},clearRect(){}}}}}
for(const [,id] of html.matchAll(/ id="(\w+)"/g))els[id]=element()
const document={getElementById:k=>els[k],createElement:element,
 querySelector:k=>{assert.equal(k,"nav");return {append:b=>buttons.push(b)}}}
class AudioBuffer{
 constructor({length,numberOfChannels,sampleRate}){
  assert.equal(length/sampleRate,7)
  assert.equal(numberOfChannels,2)
  this.pcm=[new Float32Array(length),new Float32Array(length)]
 }
 getChannelData(i){return this.pcm[i]}
}
let context, expected=0, onframe
class AudioContext{
 constructor(){context=this;this.currentTime=0}
 async resume(){}
 createGain(){return {connect(){},disconnect(){},gain:{setTargetAtTime(x){this.value=x}}}}
 createBufferSource(){return {connect(){},disconnect(){},stop(){assert(active.delete(this))},
  start(when,position){
   assert.equal(position,expected)
   for(const a of this.buffer.pcm)assert(a.some(sample=>Math.abs(sample)>.002))
   active.add(this)
  }}}
}
const env=vm.createContext({document,AudioContext,AudioBuffer,atob(s){
 const data=Buffer.from(s,"base64")
 assert.equal(data.toString("ascii",0,4),"RIFF")
 assert.equal(data.toString("ascii",36,40),"data")
 assert.equal(data.length,44+7*24000*4)
 return data.toString("latin1")
},requestAnimationFrame(cb){onframe=cb;return 1},cancelAnimationFrame(){}})
vm.runInContext(html.split("<script>")[1].split("</script>")[0],env)
;(async()=>{
 assert.equal(buttons.length,6)
 const images=new Set()
 for(let i=0;i<6;i++){
  buttons[i].onclick()
  assert.equal(buttons[i]["aria-pressed"],"true")
  assert(els.scene.src.startsWith("data:image/jpeg;base64,"))
  images.add(els.scene.src)
  assert.equal(els.solo.textContent,i===5?"Ailier":"Carillon")
  expected=0
  await els.play.onclick()
  assert.equal(active.size,2)
  context.currentTime+=1
  onframe()
  for(const key of ["base","solo"]){
   els[key].onclick()
   assert.equal(els[key]["aria-pressed"],"false")
   els[key].onclick()
   assert.equal(els[key]["aria-pressed"],"true")
  }
  expected=3.25
  els.pos.value=String(expected)
  els.pos.oninput()
  assert.equal(active.size,2)
  context.currentTime+=1
  onframe()
  await els.play.onclick()
  assert.equal(active.size,0)
  expected=els.pos.value
  await els.play.onclick()
  assert.equal(active.size,2)
  context.currentTime+=5
  onframe()
  assert.equal(els.play.textContent,"Réécouter")
  assert.equal(active.size,0)
  expected=0
  await els.play.onclick()
  assert.equal(active.size,2)
 }
 buttons[0].onclick()
 assert.equal(active.size,0)
 assert.equal(images.size,6)
 console.log("6 écoutes, 8 pistes PCM, 6 captures, isolation, navigation et reprise vérifiées")
})().catch(e=>{console.error(e);process.exitCode=1})
