const fs = require("node:fs"), vm = require("node:vm"), assert = require("node:assert/strict")
const page = fs.readFileSync(process.argv[2], "utf8")
assert(!/https?:\/\//.test(page))
assert(Buffer.from(page.split("data:video/mp4;base64,")[1].split('"')[0], "base64").equals(fs.readFileSync(process.argv[3])))
const nodes = {}
for (const [,id] of page.matchAll(/ id="(\w+)"/g)) nodes[id] = {setAttribute(k,v){this[k]=v}}
const {film,slider,mode,watch,duck,run,hide,left,right,swap} = nodes
Object.assign(film,{hidden:true,paused:true,play(){this.paused=false;return Promise.resolve()},pause(){this.paused=true}})
vm.runInNewContext(page.split("<script>")[1].split("</script>")[0],
 {document:{getElementById:id=>nodes[id]}},{timeout:5000})
const before = new Set(), now = new Set(), observer = new Set()
for(let n=0;n<31;++n){
 slider.value=n
 slider.oninput()
 const current=left.src
 now.add(current)
 observer.add(right.src)
 swap.onclick()
 assert.equal(right.src,current)
 assert.equal(nodes.version.textContent,"0.48.0")
 before.add(left.src)
 if(n>=6) assert.notEqual(left.src,current)
 swap.onclick()
}
// Pre-shot views may coincide across builds. Each sequence has its own 31 frames.
for (const group of [before, now, observer]) assert.equal(group.size,31)
const shots = new Set([...before,...now,...observer])
for(const shot of shots){
 const data=Buffer.from(shot.split(",")[1],"base64")
 assert.equal(data.readUInt16BE(0),0xffd8)
 assert.equal(data.readUInt16BE(data.length-2),0xffd9)
}
nodes.next.onclick()
assert.equal(slider.value,30)
nodes.prev.onclick()
assert.equal(slider.value,29)
for(const k of [watch,duck,run,hide,nodes.return]){
 k.onclick()
 assert.equal(k["aria-pressed"],"true")
}
hide.onclick()
assert.match(nodes.measure.textContent,/4,97 m/)
mode.onclick()
assert(!film.hidden&&!film.paused&&nodes.compare.hidden)
mode.onclick()
assert(film.hidden&&film.paused&&!nodes.compare.hidden)
console.log("3 séries de 31 vues · 31 comparaisons · 5 moments · film identique")
