// Validate all paired frames against the two original simulation traces.
const fs = require("node:fs"), vm = require("node:vm"), assert = require("node:assert/strict")
const html = fs.readFileSync(process.argv[2], "utf8")
assert(!/https?:\/\//.test(html))
const elements = {}
for(const [,id] of html.matchAll(/ id="(\w+)"/g))
  elements[id] = {setAttribute(k,v){this[k]=v}}
const context = {document:{getElementById:id=>elements[id]}}
vm.runInNewContext(html.split("<script>")[1].split("</script>")[0],context,{timeout:4000})
const table = process.argv.slice(3).map(p=>fs.readFileSync(p,"utf8").trim().split("\n").slice(1))
assert.equal(table.length,2)
let prev = -1
for(let i=0;i<39;i++){
  elements.slider.value=i
  elements.slider.oninput()
  const frame=Number(elements.stamp.textContent.match(/image (\d+)/)[1])
  assert(frame>prev)
  prev=frame
  for(let k=0;k<2;k++){
    const jpeg=Buffer.from(elements["scene"+k].src.split(",")[1],"base64")
    assert.equal(jpeg.readUInt16BE(0),0xffd8)
    assert.equal(jpeg.readUInt16BE(jpeg.length-2),0xffd9)
    const [n,,,low,hidden,level,,,health]=table[k][frame].split(",").map(Number)
    assert.equal(frame,n)
    assert.equal(elements["pose"+k].textContent,hidden?"Dissimulé":low?"Accroupi":"Debout")
    assert.equal(elements["alert"+k].textContent,"Détection "+Math.round(100*level)+" %")
    assert.equal(elements["hp"+k].textContent,"Santé "+health+" %")
  }
}
for(const [k,n] of Object.entries({start:0,hide:118,scope:207,bolt:248})){
  elements[k].onclick()
  assert(elements.stamp.textContent.endsWith("image "+n))
  assert.equal(elements[k]["aria-pressed"],"true")
}
console.log("39 paires, 78 images, santé, détection, dissimulation et 4 repères vérifiés")
