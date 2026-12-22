// Exercise each control of the generated, offline file without loading a network page.
const assert = require('node:assert/strict')
const html = require('node:fs').readFileSync(process.argv[2], 'utf8')
const elements = {}
function createElement(){
  return {children:[],style:{},append(child){this.children.push(child)},setAttribute(k,v){this[k]=v}}
}
for (const [,id] of html.matchAll(/ id="(\w+)"/g)) elements[id] = createElement()
const {modes,zones,views,quality,land,take,slider,event,after,then,now,stamp} = elements
quality.value='0'
slider.value='4'
require('node:vm').runInNewContext(html.split('<script>')[1].split('</script>')[0],
  {document:{getElementById:id=>elements[id],createElement}},{timeout:10000})
function jpeg(url){
  assert.ok(url.startsWith('data:image/jpeg;base64,'))
  const img=Buffer.from(url.split(',')[1], 'base64')
  assert.equal(img.readUInt16BE(),0xffd8)
  assert.equal(img.readUInt16BE(img.length-2),0xffd9)
}
const charts=new Set()
for (const zone of zones.children){
  zone.onclick()
  for (const view of views.children){
    view.onclick()
    for(const eco of ['0','1']){
      quality.value=eco
      quality.onchange()
      assert.equal(quality.disabled,view.textContent==='Carte ×4')
      assert.equal(view['aria-pressed'],'true')
      assert.ok(land.alt.startsWith(zone.textContent))
      jpeg(land.src)
      charts.add(land.src)
    }
  }
}
assert.equal(charts.size,25)
const stills=new Set()
for (const [i,button] of modes.children.entries()){
  button.onclick()
  assert.ok(after.textContent.includes(i?'8,67 s':'8,42 s'))
  let n=-1
  for (let j=0;j<12;j++){
    slider.value=String(j)
    slider.oninput()
    const frame=+stamp.textContent.split('Image ')[1]
    assert.ok(frame>n)
    n=frame
    if (n===149) {
      assert.equal(then.textContent,'Repéré')
      assert.equal(now.textContent,i?'Patrouille':'Recherche')
      assert.ok(event.textContent.startsWith('Dissimulé'))
    }
    if (n===212) assert.equal(now.textContent,'Repéré')
    jpeg(take.src)
    stills.add(take.src)
  }
}
assert.equal(stills.size,24)
console.log('Atlas vérifié • 25 vues régionales • 24 instants de jeu • navigation et chronologie')
