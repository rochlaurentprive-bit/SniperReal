// Run the offline controls against the delivered document with no network or browser.
const fs = require('node:fs'), vm = require('node:vm'), assert = require('node:assert/strict')
const html = fs.readFileSync(process.argv[2], 'utf8'), els = {}, chapters = []
assert(!/<(?:script|link|img|image)[^>]+(?:href|src)="https?:/i.test(html))
function node() {return {setAttribute(k,v){this[k]=v}}}
for (const [,id] of html.matchAll(/ id="(\w+)"/g)) els[id]=node()
const clip=html.includes('src="data:video/mp4;base64,')
Object.assign(els.movie,{hasAttribute:()=>clip,play:()=>Promise.resolve(),pause:()=>{}})
const document={
 getElementById:id=>els[id],createElement:node,
 querySelector:k=>{assert.equal(k,'nav');return {append:b=>chapters.push(b)}}
}
vm.runInNewContext(html.split('<script>')[1].split('</script>')[0],{document})
const handoff=html.includes("Manette et gestes tactiles simulés")
assert.equal(chapters.length,handoff?12:10)
if(handoff){
 for(const [index,n] of [[5,468],[6,502]]){
  chapters[index].onclick()
  assert(els.still.alt.endsWith("image "+n))
 }
 chapters[0].onclick()
}
els.prev.onclick()
const views=new Set()
for (let i=0;i<48;i++){
 assert.equal(els.bar.value,i)
 assert(els.still.src.startsWith("data:image/jpeg;base64,"))
 // The report stays still between the last two captures (758 and 777).
 assert.equal(views.has(els.still.src),i===47)
 if(i===46)assert(els.still.alt.endsWith("image 758"))
 if(i===47)assert(els.still.alt.endsWith("image 777"))
 views.add(els.still.src)
 for(const [line,dot] of [['hero','me'],['agent','him']]){
   let points=els[line].points.split(' ')
   assert.equal(points.length,1+Number(els.still.alt.split(' ').pop()))
   assert.equal(points.at(-1),els[dot].cx+','+els[dot].cy)
 }
 assert.equal(chapters.filter(b=>b['aria-pressed']==='true').length,1)
 els.next.onclick()
}
assert.equal(views.size,47)
assert.equal(els.bar.value,47)
assert(els.stats.textContent.includes('3 tirs'))
assert.equal(els.him.cx,-89.95)
for(const b of chapters){
 b.onclick()
 assert.equal(b['aria-pressed'],'true')
 assert(els.still.alt.startsWith(b.textContent+' ·'))
}
els.bar.value='0'
els.bar.oninput()
assert.equal(els.me.cx,-166)
assert.equal(els.him.cx,-160.49)
console.log('Bayeux · '+chapters.length+' chapitres, 48 vues et 96 positions vérifiées')

assert.equal(els.toggle.hidden,!clip)
if(clip){
 const buf=Buffer.from(html.split('src="data:video/mp4;base64,')[1].split('"')[0],'base64')
 assert.equal(buf.subarray(4,8).toString(),'ftyp')
 if(process.argv[3])assert(buf.equals(fs.readFileSync(process.argv[3])))
 els.toggle.onclick()
 assert(!els.movie.hidden && els.still.hidden)
 for(let n=0;n<=792;n++){
   els.movie.currentTime=n/24;els.movie.ontimeupdate()
   assert.equal(els.agent.points.split(' ').length,Math.min(792,n+1))
   assert(els.stats.textContent.includes([58,111,185].filter(i=>i<=n).length+' tir'))
 }
 chapters[2].onclick()
 assert.equal(els.movie.currentTime,68/24)
 els.toggle.onclick()
 assert(els.movie.hidden && !els.still.hidden)
 assert(els.still.alt.endsWith('image 68'))
 console.log('Film intégré · synchronisation des 792 positions et des 3 tirs vérifiée')
}
