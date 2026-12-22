// Check offline controls and embedded JPEGs without a browser or a network.
const assert = require('node:assert/strict')
const fs = require('node:fs')
const vm = require('node:vm')
const html = fs.readFileSync(process.argv[2], 'utf8')
const depots=html.includes('Dépôt ×10')
const poses=['intro','route','flanc','x6','x10']
if(html.includes('Sous les branches'))poses.push('bark','crown')
if(depots)poses.push('depot','visee')
const count=10*poses.length
const weather=html.includes('Ciel sur 24 s')
assert.equal(html.split('data:image/jpeg;base64,').length,weather?131:2*count+1)
const elements = {}
let overlays = 0
function createElement() {
  return {
    children: [], style: {}, selectedOptions:[{text:'Route'}],
    append(b) { this.children.push(b) },
    setAttribute(k,v) { this[k]=v },
    setPointerCapture(id) { this.owner=id },
    getBoundingClientRect() { return {left:50,width:500} },
    getContext() { return {clearRect(){overlays++},fillRect(){}} }
  }
}
for(const [,id] of html.matchAll(/ id="(\w+)"/g)) elements[id]=createElement()
const q=id=>elements[id]
q('pose').value='route'
q('mode').value='normal'
q('split').value=50
vm.runInNewContext(html.split('<script>')[1].split('</script>')[0],{
  document:{getElementById:q,createElement}
},{timeout:3000})
const tabs=q('regions').children
assert.equal(tabs.length,5)
const view=q('view')
view.onpointerdown({pointerId:1,button:0,clientX:51})
assert.equal(q('split').value,0)
view.onpointermove({pointerId:1,clientX:550})
assert.equal(q('split').value,100)
view.onpointercancel({pointerId:1})
view.onpointermove({pointerId:1,clientX:300})
assert.equal(q('split').value,100)
const seen=new Set()
for (const tab of tabs) {
  tab.onclick()
  assert.equal(tab['aria-pressed'],'true')
  for (const quality of ['eco','normal']) {
    q('mode').value=quality
    q('mode').onchange()
    for (const name of poses) {
      q('pose').value=name
      q('pose').onchange()
      assert.ok(q('where').textContent.includes(tab.textContent.toUpperCase()))
      assert.ok(parseFloat(q('current').style.width)<=100)
      for(const id of ['before','after']) {
        const src=q(id).src
        const file=Buffer.from(src.split(',')[1],'base64')
        assert.equal(file.readUInt16BE(),0xffd8)
        assert.equal(file.readUInt16BE(file.length-2),0xffd9)
      }
      seen.add(q('after').src)
      q('map').onclick()
      assert.equal(q('heat').hidden,false)
      q('map').onclick()
      assert.equal(q('heat').hidden,true)
    }
  }
}
if(weather){
  for(const tab of tabs){
    tab.onclick()
    for(const pose of ['sun','soil','eco']){
      q('pose').value=pose
      q('pose').onchange()
      assert.equal(q('mode').disabled,true)
      assert.equal(q('metrics').hidden,true)
      assert.equal(q('wind').hidden,false)
      assert.equal(q('right').textContent,'+ 24 s')
      assert.ok(q('motion').textContent.includes(pose==='eco'?'arrêté':'immobile'))
      q('map').onclick()
      q('map').onclick()
    }
  }
  q('pose').value='route'
  q('pose').onchange()
  assert.equal(q('mode').disabled,false)
  assert.equal(q('left').textContent,'0.30.0')
  console.log('15 comparaisons météo vérifiées')
}
assert.equal(overlays,weather?65:count)
assert.equal(seen.size,count)
if(html.includes('Sous les branches')){
  assert.equal(q('left').textContent,'0.38.0')
  assert.equal(q('right').textContent,'0.39.0')
}
if(html.includes('Au ras des herbes')){
  assert.equal(q('left').textContent,'0.45.0')
  assert.equal(q('right').textContent,'0.46.0')
}
if(depots){
  assert.equal(q('left').textContent,'0.37.0')
  assert.equal(q('right').textContent,'0.38.0')
}
console.log('Comparateur vérifié • '+count+' vues, '+(2*count)+' images et '+count+' cartes des écarts')
if(html.includes('La lumière des vallées')){
  assert.equal(q('left').textContent,'0.46.0')
  assert.equal(q('right').textContent,'0.47.0')
}
