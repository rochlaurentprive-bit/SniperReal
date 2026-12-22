"""Pack six synchronized samples of each regional signal into a standalone viewer."""
import json
import sys
from pathlib import Path

from landscape_report import image

FRAMES = (10, 19, 26, 35, 45, 58)
ROOT = Path(__file__).resolve().parents[1]


def array(script, name):
    source = (ROOT / script).read_text(encoding="utf8")
    return json.JSONDecoder().raw_decode(source.split("const " + name + " = ", 1)[1])[0]


def build(takes, es, out):
    regions = array("campaign.gd", "REGIONS")
    agents = array("courier.gd", "NAMES")
    dates = array("campaign.gd", "DATES")
    names = array("campaign.gd", "NAMES")
    scenes = []
    for k in range(5):
        strips = []
        for n in FRAMES:
            a = image(takes, f"signal-{65*k+n:03d}")
            b = image(es, f"front-{k}-{n:03d}")
            assert a != b
            strips.append([n, a, b])
        scenes.append([regions[k], agents[k], dates[k], names[k*5+1], strips])
    out.write_text(PAGE.replace("SCENES", json.dumps(scenes, ensure_ascii=False)), encoding="utf8")


PAGE = """<!doctype html><html lang="fr"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1"><title>Les feux du repli · Ligne de brume</title>
<style>
*{box-sizing:border-box}body{margin:0 auto;padding:24px 0;width:min(94%,1070px);background:#111918;color:#ebe6d9;font:16px/1.45 system-ui}
header,nav,section{display:flex;align-items:center;justify-content:space-between;gap:8px;flex-wrap:wrap}
header{border-bottom:1px solid #5a625c;padding:0 0 12px;letter-spacing:.18em;font-weight:700;text-transform:uppercase;font-size:12px;color:#e8bf7b}
h1{font:normal clamp(32px,5vw,59px) Georgia;margin:20px 0 12px}
nav{justify-content:flex-start;gap:5px;margin:0 0 20px}
button{font:inherit;background:#21302e;border:1px solid #475953;color:inherit;border-radius:4px;cursor:pointer;padding:11px 17px}
button:hover,button[aria-pressed=true]{background:#e8bf7b;border-color:#e8bf7b;color:#141d1b}
#stage{position:relative;aspect-ratio:16/9;background:#000;overflow:hidden}
img{display:block;width:100%;height:auto}
#eco,#divider,#split{position:absolute;top:0;left:0}
#divider{height:100%;width:2px;background:#f9d496;pointer-events:none}
#divider::after{position:absolute;content:'‹ ›';font:bold 21px system-ui;white-space:nowrap;text-align:center;
 left:-20px;top:calc(50% - 21px);border-radius:50%;width:42px;line-height:42px;background:#f9d496;color:#1a2624}
#split{appearance:none;cursor:ew-resize;width:100%;height:100%;margin:0;opacity:0;touch-action:pan-y}
#stage:focus-within{outline:2px solid #f9d496}
#split::-webkit-slider-thumb{appearance:none;width:1px;height:90vh}
#split::-moz-range-thumb{width:1px;height:90vh}
section{margin:10px 0}b{color:#99dfbe}small{color:#c1c4b8}
#controls{justify-content:flex-start}#controls input{accent-color:#e8bf7b;min-width:86px;flex:1}
#action{font-variant-numeric:tabular-nums}p{margin:14px 0}footer{font-size:14px;color:#c1c4b8;margin-top:22px;border-top:1px solid #5a625c;padding-top:12px}
@media(max-width:650px){body{font-size:14px;padding:14px 0}header{letter-spacing:.08em}button{padding:9px}#action{width:100%}h1{margin:12px 0}}
</style>
<header><span>Ligne de brume　/　0.46.0</span><span>Les feux du repli</span></header>
<h1 id="title"></h1>
<nav id="regions" aria-label="Choisir le front"></nav>
<section><b id="name"></b><small id="date"></small></section>
<div id="stage"><img id="normal" alt=""><img id="eco" alt=""><div id="divider"></div>
<input type="range" id="split" min="0" max="100" value="50" aria-label="Part de la vue en qualité normale"></div>
<section><button id="left">Normal</button><button id="both">Comparer</button><button id="right">Économie</button></section>
<section id="controls"><button id="prev" aria-label="Pose précédente">‹</button>
<input id="phase" type="range" min="0" max="5" value="4" aria-label="Choisir le moment du signal">
<button id="next" aria-label="Pose suivante">›</button><output id="action"></output></section>
<p>Faites glisser la séparation sur l’image. Le rendu normal est à gauche et le mode économie à droite. Le curseur du bas suit le geste de l’agent.</p>
<footer>60 captures du moteur tirées des ressources Android. Le test place le joueur et l’agent à la sortie pour isoler le dernier objectif. Rendu logiciel sous Linux, OpenGL en mode normal et OpenGL ES 3 en économie. Les particules et la végétation peuvent aussi varier selon la prise. Ces images ne mesurent pas la fluidité du téléphone.</footer>
<script>
const data=SCENES,el=id=>document.getElementById(id);
let zone=0;
const stages=['Préparation','Allumage','Montée','Bras levé','Signal','Fumée'];
const fronts=data.map(([region],i)=>{
 const btn=document.createElement('button');btn.textContent=region;
 btn.onclick=()=>{zone=i;render()};el('regions').append(btn);return btn
});
function split(value){
 el('split').value=value;
 el('eco').style.clipPath='inset(0 0 0 '+value+'%)';
 el('divider').style.left=value+'%';
 el('divider').hidden=value===0||value===100;
 for(const [id,on] of [['left',value===100],['both',value>0&&value<100],['right',value===0]])
  el(id).setAttribute('aria-pressed',String(on))
}
function render(){
 const [region,name,date,title,poses]=data[zone],i=+el('phase').value;
 const [n,normal,eco]=poses[i];
 el('title').textContent=title;
 el('name').textContent=String(zone*5+2).padStart(2,'0')+'　/　'+name+'　·　'+region;
 el('date').textContent=date;
 el('action').textContent=stages[i]+'　·　'+((n+1)/24).toFixed(2).replace('.',',')+' s';
 el('normal').src=normal;el('eco').src=eco;
 el('normal').alt=name+' · '+stages[i]+' en qualité normale';
 el('eco').alt=name+' · '+stages[i]+' en mode économie';
 fronts.forEach((b,j)=>b.setAttribute('aria-pressed',String(j===zone)))
}
el('left').onclick=()=>split(100);el('right').onclick=()=>split(0);el('both').onclick=()=>split(50);
el('split').oninput=()=>split(+el('split').value);
el('phase').oninput=render;
el('prev').onclick=()=>{el('phase').value=Math.max(0,+el('phase').value-1);render()};
el('next').onclick=()=>{el('phase').value=Math.min(5,+el('phase').value+1);render()};
split(50);render();
</script></html>"""


if __name__ == "__main__":
    build(*map(Path, sys.argv[1:]))
