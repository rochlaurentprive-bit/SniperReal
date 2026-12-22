// Exercise the offline version with its captured pictures and simulated inputs.
const fs = require("node:fs"), assert = require("node:assert/strict"), vm = require("node:vm")
const html = fs.readFileSync(process.argv[2], "utf8")
assert(!/https?:\/\//.test(html))
const els = {}
for (const [,id] of html.matchAll(/ id="(\w+)"/g))
  els[id] = {clientHeight:720, setPointerCapture(){}, setAttribute(k,v){this[k]=v}}
let poll, pad = {mapping:"standard", buttons:Array(12).fill(null), axes:[0,0,0,-1]}
const context = {document:{getElementById:id=>els[id]}, navigator:{getGamepads:()=>[null,pad]},
                 requestAnimationFrame:fn=>{poll=fn}}
vm.runInNewContext(html.split("<script>")[1].split("</script>")[0],context,{timeout:4000})
const img = els.scene
const heights = y=>({pointerId:7,clientY:y})
const counts = []
for(const key of ["snow","forest"]){
  els[key].onclick()
  assert.equal(els[key]["aria-pressed"],"true")
  const frames = new Set()
  let previous = 0
  for(let i=600;i<=1000;i++){
    els.rail.value=i/100
    els.rail.oninput()
    const n = Number(els.meta.textContent.match(/Image (\d+)/)[1])
    assert(n>=previous)
    previous=n
    if(!frames.has(n)){
      const jpeg = Buffer.from(img.src.split(",")[1],"base64")
      assert.equal(jpeg.readUInt16BE(0),0xffd8)
      assert.equal(jpeg.readUInt16BE(jpeg.length-2),0xffd9)
      frames.add(n)
    }
  }
  assert(frames.size>20)
  counts.push(frames.size)
  img.onpointerdown(heights(410))
  img.onpointerup(heights(410))
  assert.equal(els.read.textContent,"×6,0")
  img.onpointerdown(heights(410))
  img.onpointermove(heights(321))
  assert.equal(els.rail.value,8)
  img.onpointerup({pointerId:8,clientY:500})
  assert.equal(els.rail.value,8)
  img.onpointercancel(heights(280))
  assert.equal(els.rail.value,6)
  img.onpointerdown(heights(410))
  img.onpointerup(heights(200))
  assert.equal(els.rail.value,10)
  els.min.onclick()
  pad.buttons[11]={pressed:true}
  for(let n=1;n<=90;n++)poll(n*1000/60)
  assert.equal(els.rail.value,10)
  pad.buttons[11].pressed=false
  poll(1600)
}
console.log("Vues",counts.join(" + "),"• tactile, manette simulée et curseur validés")
