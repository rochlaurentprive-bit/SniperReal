// Run the embedded offline handlers across all 25 selections.
const assert = require('node:assert/strict')
const fs = require('node:fs')
const vm = require('node:vm')
const html = fs.readFileSync(process.argv[2], 'utf8')
const elements = {}
function createElement() {
  return {
    style: {setProperty(k,v) { this[k]=v }},
    children: [],
    append(...items) { this.children.push(...items) },
    replaceChildren(...items) { this.children=items },
    get firstChild() { return this.children[0] },
    get lastChild() { return this.children.at(-1) },
    setAttribute(k,v) { this[k]=v }
  }
}
function querySelector(q) {
  if (q.startsWith('#')) assert.ok(html.includes('id="'+q.slice(1)+'"'), q)
  return elements[q] ??= createElement()
}
const document = {
  createElement, querySelector,
  querySelectorAll(q) { return querySelector(q.split(' ')[0]).children }
}
vm.runInNewContext(html.split('<script>')[1].split('</script>')[0], {document}, {timeout:5000})
const tabs = elements.nav.children
assert.equal(tabs.length,5)
assert.equal(elements.aside.children.length,5)
const headings = new Set()
const views = new Set()
for (const [z, tab] of tabs.entries()) {
  tab.onclick()
  for (const [i, mission] of elements.aside.children.entries()) {
    mission.onclick()
    const number = String(z*5+i+1).padStart(2,'0')
    assert.ok(elements.h2.textContent.startsWith(number))
    const normal = elements['#trail'].d
    for (const mode of ['#flank','#regular']) {
      elements[mode].onclick()
      assert.equal(elements[mode]['aria-pressed'],'true')
      for(const strategy of [0,1]){
        assert.match(elements['#time'+strategy].textContent,/^[0-9]+,[0-9] s$/)
        assert.ok(['Oui','Non'].includes(elements['#risk'+strategy].textContent))
        assert.ok(['Réussi','Échec'].includes(elements['#sent'+strategy].textContent))
      }
      const path = elements['#trail'].d
      const [x,y,w,h] = elements['#sheet'].viewBox.split(' ').map(Number)
      assert.ok(w===h && x>=-195 && y>=-195 && x+w<=195 && y+h<=195)
      for (const xy of path.slice(1).split(' L')) {
        const [a,b] = xy.split(' ').map(Number)
        assert.ok(a>=x && a<=x+w && b>=y && b<=y+h)
      }
      assert.equal(path===normal,mode==='#regular')
      assert.equal(path.split(' L').at(-1),normal.split(' L').at(-1))
      assert.equal(elements['#border'].d,path)
      assert.ok(elements['#award'].textContent.includes('mission '+String(z*5+(i+1)%5+1).padStart(2,'0')))
      assert.ok(elements['#mapnote'].textContent.includes(' m '))
    }
    headings.add(elements.h2.textContent)
    assert.equal(mission['aria-pressed'],'true')
    assert.equal(tab['aria-pressed'],'true')
    assert.equal(elements['#escort'].hidden, i!==1)
    assert.ok(elements.ol.children.length >= 2)
    assert.ok(elements['#brief'].textContent.length)
    if (elements['#sector']) {
      const uri = elements['#sector'].src
      const file = Buffer.from(uri.split(',')[1],'base64')
      assert.equal(file.readUInt16BE(),0xffd8)
      assert.equal(file.readUInt16BE(file.length-2),0xffd9)
      assert.ok(elements.header.style['--cover'].includes(uri))
      assert.ok(elements['#place'].textContent.includes(tab.textContent))
      views.add(uri)
    }
  }
}
assert.equal(headings.size,25)
assert.equal(views.size, process.argv.includes('--fronts') ? 5 : 0)
console.log('Carnet vérifié · 25 missions · 5 régions · '+views.size+' vues embarquées')
if (process.argv.includes('--post')) {
  const letters = new Set()
  for (const [z,tab] of tabs.entries()) {
    tab.onclick()
    for (const [i,mission] of elements.aside.children.entries()) {
      mission.onclick()
      assert.equal(elements['#mailbag'].hidden,false)
      const url=elements['#letter'].src
      const buf=Buffer.from(url.split(',')[1],'base64')
      assert.equal(buf.readUInt16BE(),0xffd8)
      assert.equal(buf.readUInt16BE(buf.length-2),0xffd9)
      letters.add(url)
      elements['#follow'].onclick()
      assert.equal(tab['aria-pressed'],'true')
      assert.equal(elements.aside.children[(i+1)%5]['aria-pressed'],'true')
      assert.equal(elements['#postal'].open,true)
      assert.equal(elements['#flank']['aria-pressed'],'true')
    }
  }
  assert.equal(letters.size,25)
  console.log('25 dépêches distinctes et liens vers les départs bis vérifiés')
}
