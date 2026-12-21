"""Build a self-contained French operations index from the shipped campaign data."""
import base64
import json
from pathlib import Path
import sys

root = Path(__file__).resolve().parents[1]
source = (root / "campaign.gd").read_text() + (root / "service_record.gd").read_text()
data = {}
for name in ["REGIONS", "DATES", "NAMES", "ORDERS", "ROUTES", "BRIEF", "TASKS"]:
    value = source.split("const " + name + " = ", 1)[1]
    data[name] = json.JSONDecoder().raw_decode(value)[0]
art = base64.b64encode((root / "docs/largage.jpg").read_bytes()).decode()
html = """<!doctype html><html lang="fr">
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Ligne de brume · Carnet des opérations</title>
<style>
*{box-sizing:border-box}body{margin:auto;background:#101819;color:#faf5e8;max-width:1100px;font:16px/1.5 system-ui;padding:3vw}
header{background:linear-gradient(90deg,#101819fa 0%,#101819c7 30%,#10181933 65%),url(data:image/jpeg;base64,ARTWORK) 40% 39%/cover;padding:42px 22px;min-height:210px;display:grid;align-content:center}
small,b{font:600 14px monospace;color:#edc381;letter-spacing:1.2px}
h1,h2{margin:7px 0 0;line-height:1.1;letter-spacing:-.04em}h1{font-size:clamp(28px,4vw,46px);max-width:330px}h2{font-size:32px}
nav{display:flex;gap:6px;margin:12px 0;flex-wrap:wrap}button{color:inherit;font:600 16px system-ui;background:#1d2a2c;border:1px solid #445352;min-height:48px;padding:10px 14px;cursor:pointer}
nav button{flex:1}button[aria-pressed=true]{background:#efc889;color:#131d20;border-color:#efc889}button:hover,button:focus-visible{outline:2px solid #e4bb76;outline-offset:-3px}
main{display:grid;grid-template-columns: minmax(275px,34%) 1fr;gap:18px}aside{display:flex;gap:6px;flex-direction:column}
aside button{text-align:left;min-height:66px}aside span{font:16px monospace;margin-right:14px;opacity:.75}
article{padding:22px;background:#192326;border-top:3px solid #eac487}p{color:#cfdbd9;margin:14px 0}
ol{padding:0;list-style:none;counter-reset:step}li{padding:9px 0;border-top:1px solid #ffffff26;counter-increment:step}
li:before{content:counter(step,decimal-leading-zero);margin-right:12px;color:#efc889;font:14px monospace}
em{font-style:normal;display:block;margin-left:28px;color:#afc8ca;font-size:14px}
footer{font-size:14px;color:#bbc8c2;margin-top:24px}
@media(max-width:700px){main{display:block}header{padding:20px 8px;min-height:165px}aside{display:grid;grid-template-columns:repeat(5,1fr);margin-bottom:12px}aside button{min-height:46px;text-align:center}aside span{margin:0}aside strong{display:none}button{padding:8px 10px;font-size:14px}article{padding:16px}}
</style>
<header><small>LIGNE DE BRUME　/　1944–45</small><h1>Carnet des opérations</h1></header>
<nav aria-label="Régions"></nav>
<main><aside aria-label="Missions"></aside>
<article aria-live="polite"><small id="date"></small><h2></h2><p id="brief"></p><ol></ol><b>DISTINCTIONS FACULTATIVES</b><p id="bonus"></p></article></main>
<footer>25 missions · 50 distinctions · Version 0.12.0<br>Ce carnet hors ligne présente les objectifs du jeu. Les records et distinctions de chaque joueur restent sur son appareil.</footer>
<script>
const {REGIONS,DATES,NAMES,ORDERS,ROUTES,BRIEF,TASKS}=DATASET;
const one=q=>document.querySelector(q),pad=n=>String(n).padStart(2,'0');
const hint={A:"Attendre l’atterrissage puis s’approcher de la caisse pour porter la réserve à 35.",H:"Rester 3,4 secondes près du récepteur à bande jaune, sans obstacle entre lui et vous.",X:"Rester 4 secondes au point de repli sans soupçon ni contact visuel.",V:"Maintenir le poste dans la lunette pendant 1,3 seconde."};
let selected=5;
function render(i){
 const z=Math.floor(i/5);selected=i;
 one('#date').textContent=REGIONS[z].toUpperCase()+'　/　'+DATES[z];
 one('h2').textContent=pad(i+1)+'　'+NAMES[i];one('#brief').textContent=BRIEF[i];
 one('ol').replaceChildren(...ROUTES[i].split(' ').map(code=>{
 const li=document.createElement('li');li.textContent=ORDERS[code[0]];
 if(hint[code[0]]){let e=document.createElement('em');e.textContent=hint[code[0]];li.append(e)}return li}));
 const [task,value]=TASKS[i];
 one('#bonus').textContent='Aucune blessure　·　'+({shots:value===1?'Un seul tir maximum':value+' tirs maximum',quiet:'Aucune détection',hits:'Aucun tir manqué',time:'Finir en '+pad(Math.floor(value/60))+':'+pad(value%60)+' ou moins'})[task];
 document.querySelectorAll('nav button').forEach((el,j)=>el.setAttribute('aria-pressed',String(j===z)));
 document.querySelectorAll('aside button').forEach((el,j)=>{let id=z*5+j;
 el.setAttribute('aria-pressed',String(i===id));el.setAttribute('aria-label',pad(id+1)+' '+NAMES[id]);
 el.firstChild.textContent=pad(id+1);el.lastChild.textContent=NAMES[id]});
}
REGIONS.forEach((r,z)=>{
 const front=document.createElement('button');front.textContent=r;front.onclick=()=>render(z*5);one('nav').append(front);
 const mission=document.createElement('button');mission.append(document.createElement('span'),document.createElement('strong'));
 mission.onclick=()=>render(Math.floor(selected/5)*5+z);one('aside').append(mission)
});render(selected);
</script></html>"""
out = Path(sys.argv[1] if len(sys.argv) > 1 else "build/Carnet.html")
out.parent.mkdir(parents=True, exist_ok=True)
out.write_text(html.replace("ARTWORK", art).replace("DATASET", json.dumps(data, ensure_ascii=False)))
