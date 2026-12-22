// Exercise offline navigation and compare controls using the generated data.
const assert = require('node:assert/strict')
const vm = require('node:vm')
const html = require('node:fs').readFileSync(process.argv[2], 'utf8')
const elements = {}
function createElement() {
  return {children: [],style:{},classList:{toggle(key,value){this[key]=value}},
    setAttribute(k,v){this[k]=v},append(child){this.children.push(child)},
    getBoundingClientRect(){return {left:20,width:500}},
    setPointerCapture(id){this.id=id},hasPointerCapture(id){return this.id===id}}
}
for (const [,id] of html.matchAll(/ id="(\w+)"/g)) elements[id]=createElement()
const {quality,split,view,divider,mask,regions,steps,zoom}=elements
quality.value='normal'
split.value='45'
vm.runInNewContext(html.split('<script>')[1].split('</script>')[0],{
  document:{getElementById:id=>elements[id],createElement}
},{timeout:6000})
assert.equal(regions.children.length,5)
assert.equal(steps.children.length,6)
assert.equal(divider.style.left,'45%')
view.onpointerdown({button:0,pointerId:3,clientX:1})
assert.equal(divider.style.left,'0%')
view.onpointermove({pointerId:4,clientX:700})
assert.equal(divider.style.left,'0%')
view.onpointermove({pointerId:3,clientX:600})
assert.equal(mask.style.clipPath,'inset(0 0% 0 0)')
split.value='64'
split.oninput()
assert.equal(divider.style.left,'64%')
const old=new Set(),next=new Set()
for(const tab of regions.children){
 tab.onclick()
 for(const mode of ['normal','eco']){
  quality.value=mode
  quality.onchange()
  for(const step of steps.children){
   step.onclick()
   assert.equal(tab['aria-pressed'],'true')
   assert.equal(step['aria-pressed'],'true')
   assert.ok(elements.status.textContent.includes(tab.textContent))
   assert.ok(elements.status.textContent.includes(step.textContent))
   for(const [key,set] of [['before',old],['after',next]]){
    const url=elements[key].src
    const file=Buffer.from(url.split(',')[1],'base64')
    assert.equal(file.readUInt16BE(),0xffd8)
    assert.equal(file.readUInt16BE(file.length-2),0xffd9)
    set.add(url)
   }
   zoom.onclick()
   assert.equal(view.classList.zoom,true)
   zoom.onclick()
   assert.equal(view.classList.zoom,false)
  }
 }
}
assert.equal(old.size,60)
assert.equal(next.size,60)
console.log('Comparateur vérifié · 60 paires · 120 images · curseur et agrandissement')
