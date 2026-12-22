// Offline control checks. Decode both JPEGs for each of the 30 recorded poses.
const fs=require('node:fs')
const vm=require('node:vm')
const assert=require('node:assert/strict')
const page=fs.readFileSync(process.argv[2],'utf8')
const els={}
let marks=0
function make(){
 return {style:{},children:[],append(x){this.children.push(x)},
   setAttribute(k,v){this[k]=v},getBoundingClientRect(){return {left:20,width:500}},
   setPointerCapture(){},getContext(){return {clearRect(){marks=0},lineTo(){marks++},stroke(){},beginPath(){},fillRect(){}}}}
}
for(const [,id] of page.matchAll(/ id="([a-z0-9]+)"/g))els[id]=make()
const by=id=>els[id]
by('split').value=42
vm.runInNewContext(page.split('<script>')[1].split('</script>')[0],{
 document:{createElement:make,getElementById:by}
},{timeout:4000})
const tabs=by('stages').children
assert.equal(tabs.length,11)
for(const tab of tabs){
 tab.onclick()
 assert.equal(tab['aria-pressed'],'true')
 assert.equal(by('name').textContent,tab.textContent)
}
const unique=new Set()
for(let i=0;i<30;i++){
 by('step').value=i
 by('step').oninput()
 assert.equal(marks,720)
 for(const id of ['next','old']){
  const src=by(id).src
  const jpeg=Buffer.from(src.split(',')[1],'base64')
  assert.equal(jpeg.readUInt16BE(0),0xffd8)
  assert.equal(jpeg.readUInt16BE(jpeg.length-2),0xffd9)
  if(id==='next')unique.add(src)
 }
 for(let k=0;k<3;k++)assert.ok(by('m'+k).value>=0 && by('m'+k).value<=1)
}
assert.equal(unique.size,30)
by('forward').onclick()
assert.equal(by('step').value,29)
for(const id of ['view','timeline']){
 const el=by(id),field=id==='view'?'split':'step'
 el.onpointerdown({button:0,pointerId:2,clientX:10})
 assert.equal(by(field).value,0)
 el.onpointermove({pointerId:2,clientX:800})
 assert.equal(by(field).value,id==='view'?100:29)
 el.onpointercancel({pointerId:2})
 el.onpointermove({pointerId:2,clientX:20})
 assert.equal(by(field).value,id==='view'?100:29)
}
by('prev').onclick()
assert.equal(by('step').value,28)
for(const [index,channel] of [[2,0],[4,1],[7,2]]){
 tabs[index].onclick()
 assert.ok(by('m'+channel).value>.9)
}
console.log('Comparateur vérifié • 60 images, 11 raccourcis et trois courbes de 240 points')
