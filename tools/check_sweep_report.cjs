// Exercise all pairs and chapters, including the two navigation boundaries.
const fs = require("node:fs");
const vm = require("node:vm");
const assert = require("node:assert/strict");
const html = fs.readFileSync(process.argv[2], "utf8");
const nodes = {};
const document = {
  getElementById: id => nodes[id],
  createElement: () => ({
    children: [],
    setAttribute(key, value) { this[key] = value; },
    appendChild(child) { this.children.push(child); }
  })
};
for (const match of html.matchAll(/ id="(\w+)"/g)) nodes[match[1]] = document.createElement();
vm.runInNewContext(html.split("<script>")[1].split("</script>")[0], {document}, {timeout: 3000});
const {time, steps, prev, next, title, player, guard, plan, clock} = nodes;
assert.equal(title.textContent, "Signal");
const pictures = new Set();
for (let i = 0; i < 21; i++) {
  time.value = String(i);
  time.oninput();
  for (const img of [player, guard]) {
    assert.match(img.src, /^data:image\/jpeg;base64,\/9j/);
    pictures.add(img.src);
  }
  assert.equal((plan.innerHTML.match(/<circle/g) || []).length, 4);
  assert.equal(plan.innerHTML.includes('transform='), i >= 3);
  assert.doesNotMatch(plan.innerHTML, /NaN|undefined/);
  assert.equal(steps.children.filter(b => b["aria-pressed"]).length, 1);
}
assert.equal(pictures.size, 42);
next.onclick();
assert.equal(next.disabled, true);
assert.match(clock.textContent, /273/);
assert.equal(steps.children.length, 7);
for (const b of steps.children) {
  b.onclick();
  assert.equal(title.textContent, b.textContent);
  assert.equal(b["aria-pressed"], true);
}
steps.children[0].onclick();
prev.onclick();
assert.equal(prev.disabled, true);
assert.match(clock.textContent, /012/);
console.log("21 paires, 42 vues, 7 chapitres, 4 trajectoires et deux bornes vérifiés.");
