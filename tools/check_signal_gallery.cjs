const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict')
const html=fs.readFileSync(process.argv[2],'utf8')
const views=new Set(), els={}, buttons=[]
const node=()=>({style:{},setAttribute(k,v){this[k]=v},append(b){buttons.push(b)}})
for(const [,id] of html.matchAll(/ id="(\w+)"/g))els[id]=node()
els.phase.value=4
const document={getElementById:id=>els[id],createElement:node}
vm.runInNewContext(html.split('<script>')[1].split('</script>')[0],{document})
assert.equal(buttons.length,5)
for(const [j,b] of buttons.entries()){
 b.onclick()
 assert.equal(b['aria-pressed'],'true')
 assert(els.name.textContent.startsWith(String(j*5+2).padStart(2,'0')))
 els.phase.value=0;els.phase.oninput();els.prev.onclick()
 assert.equal(els.phase.value,0)
 for(let n=0;n<6;n++){
  for(const id of ['normal','eco']){
   assert(els[id].src.startsWith('data:image/jpeg;base64,'))
   views.add(els[id].src)
  }
  els.left.onclick();assert.equal(els.split.value,100)
  els.right.onclick();assert.equal(els.split.value,0)
  els.both.onclick();assert.equal(els.split.value,50)
  els.split.value=32;els.split.oninput()
  assert.equal(els.divider.style.left,'32%')
  assert.equal(els.eco.style.clipPath,'inset(0 0 0 32%)')
  els.next.onclick()
 }
 assert.equal(els.phase.value,5)
}
assert.equal(views.size,60)
console.log('Galerie · 5 régions, 30 comparaisons, 60 vues distinctes')
