// Exercise every embedded still, all chapters, and edge-triggered controls.
const assert=require("node:assert/strict"),fs=require("node:fs"),vm=require("node:vm")
const html=fs.readFileSync(process.argv[2],"utf8")
const clip=fs.readFileSync(process.argv[3])
assert.equal(/https?:\/\//.test(html),false)
assert(Buffer.from(html.split("data:video/mp4;base64,")[1].split('"')[0],"base64").equals(clip))
const elements={}
const el=()=>({children:[],append(...items){this.children.push(...items)},setAttribute(k,v){this[k]=v}})
for(const [,key] of html.matchAll(/ id="(\w+)"/g))elements[key]=el()
const document={getElementById:k=>elements[k],createElement:el}
const {film,strip,rail,mode,chapters,still,info,when}=elements
Object.assign(film,{currentTime:0,paused:true,
 play(){this.paused=false;this.onplay();return Promise.resolve()},
 pause(){this.paused=true;this.onpause()}})
const pad={mapping:"standard",buttons:Array.from({length:16},()=>({pressed:false}))}
let tick
const ctx={document,navigator:{getGamepads:()=>[null,pad]},requestAnimationFrame:f=>{tick=f}}
vm.runInNewContext(html.split("<script>")[1].split("</script>")[0],ctx,{timeout:5000})
assert.equal(chapters.children.length,5)
for(let i=0;i<5;i++){
 const b=chapters.children[i]
 b.onclick()
 assert.equal(film.currentTime,i*5)
 assert.equal(b["aria-pressed"],"true")
 assert(when.textContent.startsWith(b.children[1].textContent))
 film.currentTime+=4.99
 mode.onclick()
 assert.equal(rail.value,15*i+14)
 assert(film.hidden&&!strip.hidden)
 mode.onclick()
 assert(!film.hidden&&strip.hidden)
}
mode.onclick()
const imgs=new Set()
let last=-1
for(let i=0;i<75;i++){
 rail.value=i
 rail.oninput()
 const n=Number(info.textContent.match(/Image (\d+)/)[1])
 assert(n>last);last=n
 assert.equal(chapters.children[Math.floor(i/15)]["aria-pressed"],"true")
 const bytes=Buffer.from(still.src.split(",")[1],"base64")
 assert.equal(bytes.readUInt16BE(0),0xffd8)
 assert.equal(bytes.readUInt16BE(bytes.length-2),0xffd9)
 imgs.add(still.src)
}
assert.equal(imgs.size,75)
const press=k=>{pad.buttons[k].pressed=true;tick();tick();pad.buttons[k].pressed=false;tick()}
press(14);assert.equal(rail.value,73)
press(15);assert.equal(rail.value,74)
press(0);assert(!film.paused&&!film.hidden)
press(0);assert(film.paused)
press(2);assert(film.hidden)
document.onkeydown({key:"ArrowLeft",preventDefault(){}})
assert.equal(rail.value,73)
console.log("Projection vérifiée · 5 chapitres · 75 captures · film identique · clavier et manette simulés")
