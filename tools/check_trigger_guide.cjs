// Exercise the offline guide without a window or a controller.
const fs = require('node:fs')
const vm = require('node:vm')
const assert = require('node:assert/strict')
const html = fs.readFileSync(process.argv[2], 'utf8')
const parts = html.split('<script>')
assert.equal(parts.length, 2)
const elements = {}
function make() {
  return {
    children: [], style: {},
    append(...items) { this.children.push(...items) },
    replaceChildren() { this.children = [] },
    setAttribute(k, v) { this[k] = v },
    getAttribute(k) { return this[k] },
    setPointerCapture(id) { this.pointer = id }
  }
}
for (const [_, key] of html.matchAll(/ id="(\w+)"/g)) elements[key] = make()
const q = id => elements[id]
const image = make()
const document = { getElementById: q, createElement: make, querySelector: s => s === 'img' && image }
q('zoom').value = '10'
q('dead').value = '16'
const window = {}
vm.runInNewContext(parts[1].split('</script>')[0], { document, window }, { timeout: 1500 })
const seen = new Set()
function state(label) {
  assert.equal(q('message').textContent, label)
  assert.ok(image.src.startsWith('data:image/jpeg;base64,'))
  seen.add(image.src)
}
const pressure = value => q('rt').oninput({ target: { value } })
const bars = () => q('bars').children.map(row => row.children[1].textContent)
assert.deepEqual(bars(), ['3,31°', '1,65°', '0,83°'])
pressure(22)
state('En attente')
pressure(23)
state('Visée fine')
pressure(81)
state('Visée fine')
pressure(82)
state('Coup parti')
pressure(14)
state('Coup parti')
pressure(13)
state('En attente')
pressure(45)
q('release').onclick()
state('En attente')
q('screen').onclick()
state('En attente')
assert.deepEqual(bars(), ['0,89°', '0,45°', '0,22°'])
const b = q('press')
const e = (y, id = 2) => ({ pointerId: id, clientY: y, button: 0 })
b.onpointerdown(e(0))
b.onpointermove(e(93))
b.onpointerup(e(200, 3))
state('Visée fine')
b.onpointermove(e(94))
b.onpointerup(e(0))
state('Tir annulé')
b.onpointerdown(e(50))
b.onpointerup(e(60))
state('Coup parti')
b.onpointerdown(e(50))
window.onblur()
b.onpointerup(e(60))
state('Tir annulé')
const key = { key: ' ', preventDefault() {} }
b.onkeydown(key)
b.onkeydown({ key: 'Escape' })
b.onkeyup(key)
state('Tir annulé')
b.onkeydown(key)
b.onkeyup(key)
state('Coup parti')
q('menu').onclick()
state('')
assert.equal(seen.size, 8)
for (const tab of ['pad', 'screen']) {
  q(tab).onclick()
  for (const zoom of [6, 10]) for (const dead of [8, 12, 16, 20, 25]) {
    q('zoom').value = String(zoom)
    q('dead').value = String(dead)
    q('zoom').onchange()
    const values = bars().map(v => parseFloat(v.replace(',', '.')))
    assert.ok(values[0] > values[1] && values[1] > values[2] && values[2] > 0)
  }
}
console.log('Guide vérifié • 8 captures, 60 réglages, gâchette, pointeur, interruption et clavier')
