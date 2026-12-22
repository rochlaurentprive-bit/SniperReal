"""Package the engine captures in a self-contained comparison. Requires ImageMagick."""
from base64 import b64encode
import csv
import json
from pathlib import Path
import subprocess
import sys

PAGE = """<!doctype html>
<html lang="fr"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Ligne de brume • Les cinq vallées</title>
<style>
*{box-sizing:border-box}
body{background:#101819;color:#eae8dd;font:16px/1.5 system-ui;margin:auto;padding:clamp(12px,3vw,38px);max-width:1390px}
header,nav,footer,section{display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px}
h1{font:normal clamp(28px,4vw,50px)/1.1 Georgia,serif;margin:3px 0 12px}
small{color:#eab876;text-transform:uppercase;letter-spacing:.16em;font-size:12px}
nav{justify-content:start;margin-bottom:14px}
button,select{background:#202c2d;color:inherit;min-height:44px;padding:9px 14px;border:1px solid #405254;border-radius:5px;font:inherit;cursor:pointer}
button[aria-pressed=true]{color:#1e2320;background:#edc084;border-color:#edc084}
:focus-visible{outline:3px solid #8ccfc4;outline-offset:2px}
figure{position:relative;aspect-ratio:16/9;margin:0;overflow:hidden;touch-action:pan-y;cursor:ew-resize;background:#1a2424;--split:50%}
img{position:absolute;inset:0;width:100%;pointer-events:none}
#old{clip-path:inset(0 calc(100% - var(--split)) 0 0)}
i{position:absolute;inset:0 auto 0 var(--split);background:#fff;width:2px;box-shadow:0 0 4px #111;pointer-events:none}
i:before{content:"‹ ›";position:absolute;top:50%;left:1px;transform:translate(-50%,-50%);background:#101819cc;color:white;border:2px solid white;border-radius:50%;width:42px;height:42px;text-align:center;font:24px/36px Georgia}
section{padding-top:10px;color:#eec48c;font-weight:600}
input{flex:1;min-width:62px;accent-color:#ebbf82;cursor:ew-resize;min-height:38px}
p{color:#c1cdca;margin:6px 0 15px;max-width:86ch}
footer{border-top:1px solid #3a4645;padding-top:12px;color:#a8bab6;font-size:14px}
@media(max-width:640px){nav{gap:5px}button,select,section{font-size:14px}button{padding:6px 9px}select{width:100%;margin-bottom:8px}}
</style>
<header><div><small>Ligne de brume &nbsp; / &nbsp; 1944–1945</small><h1>Les cinq vallées</h1></div>
<select aria-label="Point de vue" id="view">
<option value="0">Départ de mission</option><option value="1" selected>Vue haute du village</option>
<option value="2">Bordure nord-est</option><option value="3">Vue haute en mode Éco</option>
</select></header>
<nav aria-label="Front"></nav>
<figure aria-label="Comparaison des deux versions"><img id="now" alt=""><img id="old" alt=""><i></i></figure>
<section><span>0.22.0</span><input type="range" min="0" max="100" value="50" aria-label="Part visible de la version précédente"><span>0.23.0</span></section>
<strong id="caption" aria-live="polite"></strong>
<p>Faites glisser le curseur vers la gauche pour découvrir le nouveau paysage. Les captures proviennent du moteur sur ordinateur avec les ressources des deux APK. Seul le départ de mission montre la caméra du joueur. Les autres vues servent à contrôler les décors.</p>
<footer><span id="cost"></span><span>Ces compteurs ne mesurent pas les images par seconde sur téléphone.</span></footer>
<script>
const rows=__DATA__;
const el=selector=>document.querySelector(selector);
const view=el('#view'),scene=el('figure'),slider=el('input'),nav=el('nav');
let region=3;
function change(){
 const item=rows[region*4+Number(view.value)];
 const {zone,old,now,draw,primitives}=item;
 [...nav.children].forEach((b,n)=>b.setAttribute('aria-pressed',String(n===region)));
 el('#old').src=old;
 el('#now').src=now;
 el('#old').alt=zone+' en version 0.22.0';
 el('#now').alt=zone+' en version 0.23.0';
 el('#caption').textContent=zone+' · '+view.selectedOptions[0].textContent;
 el('#cost').textContent='Appels de dessin '+draw.join(' → ')+'  ·  Primitives '+primitives.map(n=>Number(n).toLocaleString('fr-FR')).join(' → ');
}
for(let i=0;i<5;i++){
 const button=document.createElement('button');
 button.textContent=rows[4*i].zone;
 button.onclick=()=>{region=i;change()};
 nav.append(button);
}
function split(){scene.style.setProperty('--split',slider.value+'%')}
function drag(event){
 const r=scene.getBoundingClientRect();
 slider.value=Math.round(Math.max(0,Math.min(1,(event.clientX-r.left)/r.width))*100);
 split();
}
scene.onpointerdown=e=>{scene.setPointerCapture(e.pointerId);drag(e)};
scene.onpointermove=e=>{if(scene.hasPointerCapture(e.pointerId))drag(e)};
slider.oninput=split;
view.onchange=change;
change();
</script></html>"""


def jpg(path):
    data = subprocess.check_output(["convert", path, "-strip", "-quality", "88", "jpg:-"])
    return "data:image/jpeg;base64," + b64encode(data).decode("ascii")


def build(before, after, report, destination):
    payload = []
    with report.open(encoding="utf-8") as stream:
        rows = csv.reader(stream)
        next(rows)
        for i, row in enumerate(rows):
            name = f"{i//4}-{i%4}.png"
            payload.append(dict(zone=row[0], draw=row[3:5], primitives=row[5:7],
                                old=jpg(before / name), now=jpg(after / name)))
    if len(payload) != 20:
        raise ValueError("Il faut vingt paires de captures")
    destination.write_text(PAGE.replace("__DATA__", json.dumps(payload, ensure_ascii=False)), encoding="utf-8")


if __name__ == "__main__":
    build(*map(Path, sys.argv[1:]))
