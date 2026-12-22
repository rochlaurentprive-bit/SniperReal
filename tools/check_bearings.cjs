// Offline exercise. Infer turns from the displayed heading and desired bearing.
const fs=require("node:fs"),vm=require("node:vm"),assert=require("node:assert/strict")
const page=fs.readFileSync(process.argv[2],"utf8")
const movie=fs.readFileSync(process.argv[3])
assert(!/https?:\/\//.test(page))
assert(Buffer.from(page.split("data:video/mp4;base64,")[1].split('"')[0],"base64").equals(movie))
const nodes={}
for(const [,id] of page.matchAll(/ id="(\w+)"/g))nodes[id]={setAttribute(k,v){this[k]=v}}
const {film,screen,training,heading,target,next,still,result}=nodes
Object.assign(film,{paused:true,play(){this.paused=false;return Promise.resolve()},pause(){this.paused=true}})
const document={getElementById:id=>nodes[id]}
const pad={mapping:"standard",buttons:Array.from({length:16},()=>({pressed:false}))}
let tick
vm.runInNewContext(page.split("<script>")[1].split("</script>")[0],{
 document,navigator:{getGamepads:()=>[pad]},requestAnimationFrame:fn=>{tick=fn}
},{timeout:5000})
const press=n=>{pad.buttons[n].pressed=true;tick();tick();pad.buttons[n].pressed=false;tick()}
const pictures=new Set()
for(let i=0;i<10;i++){
 assert(next.hidden)
 const jpg=Buffer.from(still.src.split(",")[1],"base64")
 assert.equal(jpg.readUInt16BE(0),0xffd8)
 assert.equal(jpg.readUInt16BE(jpg.length-2),0xffd9)
 pictures.add(still.src)
 const to=parseInt(target.textContent),from=parseInt(heading.textContent)
 assert(to>=0&&to<360&&from>=0&&from<360)
 const k=Math.sign((to-from+540)%360-180)+1
 if(i%3===0)press([14,12,15][k])
 if(i%3===1)document.onkeydown({key:["ArrowLeft","ArrowUp","ArrowRight"][k],preventDefault(){}})
 if(i%3===2)nodes[["left","straight","right"][k]].onclick()
 assert(!next.hidden)
 assert(result.textContent.startsWith("Juste."))
 nodes.left.onclick()
 assert(result.textContent.endsWith((i+1)+" / "+(i+1)))
 if(i===2){
  press(2);assert(training.hidden&&!screen.hidden&&!film.paused)
  press(0);assert(film.paused)
  press(2);assert(!training.hidden&&screen.hidden&&film.paused)
 }
 press(0)
}
assert.equal(pictures.size,10)
nodes.left.onclick()
assert(result.textContent.endsWith("0 / 1"))
console.log("10 vues distinctes · 10 corrections · reprise, boutons, clavier et manette simulés · film identique")
