// Exercise the offline viewer with its real encoded pictures and camera data.
const fs=require("node:fs"),assert=require("node:assert/strict"),vm=require("node:vm")
const html=fs.readFileSync(process.argv[2],"utf8"),els={},choices=[]
assert(!/https?:\/\//.test(html))
function element(){return {style:{},setAttribute(k,v){this[k]=v}}}
for(const [,id] of html.matchAll(/ id="(\w+)"/g))els[id]=element()
const document={getElementById:id=>els[id],createElement:element,
 querySelector:key=>{assert.equal(key,"nav");return{append:b=>choices.push(b)}}}
vm.runInNewContext(html.split("<script>")[1].split("</script>")[0],{document})
assert.equal(choices.length,6)
const images=new Set()
for(let i=0;i<choices.length;i++){
 choices[i].onclick()
 assert.equal(choices[i]["aria-pressed"],"true")
 assert(els.note.textContent.length>55)
 if(i===0||i===3){
  for(let j=0;j<2;j++){
   assert(els["state"+j].textContent.startsWith(i===0?"Vue bloquée":"Vue libre"))
   assert.equal(els["move"+j].textContent,"0 m")
   assert.equal(els["shift"+j].textContent,(i===0?"0":j===0?"-43":"43")+" cm")
  }
 }
}
els.bar.value=0
els.bar.oninput()
els.prev.onclick()
assert.equal(els.bar.value,0)
for(let n=0;n<21;n++){
 assert.equal(els.bar.value,n)
 assert.equal(choices.filter(b=>b["aria-pressed"]==="true").length,1)
 assert.equal(els.img0.alt.split("image ")[1],els.img1.alt.split("image ")[1])
 for(let k=0;k<2;k++){
  const src=els["img"+k].src
  assert(src.startsWith("data:image/jpeg;base64,"))
  images.add(src)
  const x=parseFloat(els["dot"+k].style.left)
  assert(x>=0&&x<=100)
 }
 els.next.onclick()
}
assert.equal(els.bar.value,20)
assert(els.next.disabled)
assert.equal(images.size,42)
console.log("Angles · 42 images, 6 chapitres et 21 positions synchronisées")
