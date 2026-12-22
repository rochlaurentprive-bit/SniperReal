"""Make a standalone before/after viewer from bolt_take.gd -- exercise 0 touch proof study."""
import json
from pathlib import Path
import sys

from relief_gallery import jpg

SEQUENCES = [
    ("Éjection", [36, 39, 42, 44, 45, 46, 47, 49, 54],
     "Le poignet accompagne la rotation du levier. Suivez la douille à droite du gant."),
    ("Chargement", [118, 119, 120, 121, 122, 123, 124, 125],
     "À la première insertion, le fût s’abaisse puis remonte. Le compteur passe de trois à quatre."),
    ("Mise en joue", [162, 163, 164, 165, 166, 167, 168, 180],
     "Le verre rejoint le centre. Le reflet faiblit et l’ombre au bord de la lunette se retire."),
    ("Retour à l’épaule", [192, 193, 194, 195, 196, 197, 198],
     "La bague rétrécit avant que la main et le levier réapparaissent."),
]

PAGE = """<!doctype html>
<html lang="fr"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Ligne de brume • __TITLE__</title>
<style>
*{box-sizing:border-box}body{margin:0 auto;max-width:1280px;background:#0d1417;color:#eeeae0;
font:16px/1.4 system-ui;padding:clamp(10px,2vw,26px)}small{letter-spacing:.16em;color:#f2c182}
h1{font:normal clamp(28px,3vw,42px) Georgia,serif;margin:4px 0 14px}
nav,section,header{display:flex;align-items:center;gap:8px;flex-wrap:wrap}
nav{margin-bottom:10px}header{justify-content:space-between}
button{background:#19262a;color:inherit;border:1px solid #445556;border-radius:4px;min-height:44px;
padding:8px 14px;font:inherit;cursor:pointer}button[aria-pressed=true]{background:#f2c182;color:#11181b}
button:disabled{opacity:.36;cursor:default}button:hover:enabled{border-color:#ffce88}
figure{margin:0;aspect-ratio:16/9;position:relative;overflow:hidden;touch-action:pan-y;cursor:ew-resize;
background:#19262a;--split:50%}img{position:absolute;width:100%;pointer-events:none}
#old{clip-path:inset(0 calc(100% - var(--split)) 0 0)}i{position:absolute;left:var(--split);
height:100%;width:2px;background:#fff;box-shadow:0 0 4px #000;pointer-events:none}
i:before{content:"‹ ›";position:absolute;background:#0d1417de;color:white;border:2px solid white;
width:36px;border-radius:50%;text-align:center;font:22px/36px Georgia;top:50%;transform:translate(-50%,-50%)}
section{margin-top:10px}input{min-width:45px;flex:1;accent-color:#f2c182;cursor:ew-resize;min-height:40px}
output{font-variant-numeric:tabular-nums;color:#f2c182}
p{margin:12px 0 8px}footer{color:#b4c2bc;font-size:14px;border-top:1px solid #3b4948;padding:10px 0}
:focus-visible{outline:3px solid #84cfcc;outline-offset:2px}
@media(max-width:640px){button{font-size:14px;padding:6px 10px}nav{display:grid;grid-template-columns:1fr 1fr}}
</style>
<header><div><small>LIGNE DE BRUME &nbsp; / &nbsp; __LOCATION__</small><h1>__TITLE__</h1></div>
<output id="number" aria-live="polite"></output></header>
<nav aria-label="Séquence"></nav>
<figure><img id="now" alt="Version __NOW__"><img id="old" alt="Version __OLD__"><i></i></figure>
<section><button id="prev" aria-label="Capture précédente">◀</button>
<input aria-label="Capture de la séquence" type="range" min="0" id="frame">
<button id="next" aria-label="Capture suivante">▶</button></section>
<section><button id="before">__OLD__</button><input aria-label="Part visible de la version précédente"
id="share" type="range" min="0" max="100" value="50"><button id="after">__NOW__</button></section>
<p id="note"></p>
<footer>Faites glisser la séparation sur l’image ou touchez un numéro de version.
__NOTE__</footer>
<script>
const groups=__DATA__;
const el=id=>document.querySelector(id);
const scene=el('figure'), frame=el('#frame'), share=el('#share'), nav=el('nav');
let group;
function show(n){
 const pictures=groups[group].images;
 const img=pictures[n];
 frame.value=n;
 el('#number').textContent='Image '+String(img.n).padStart(3,'0')+' · '+(img.n/24).toFixed(2).replace('.',',')+' s';
 el('#prev').disabled=n===0;
 el('#next').disabled=n===pictures.length-1;
 el('#old').src=img.old;
 el('#now').src=img.now;
}
function select(k,n=0){
 group=k;
 [...nav.children].forEach((b,i)=>b.setAttribute('aria-pressed',String(i===k)));
 el('#note').textContent=groups[k].note;
 frame.max=groups[k].images.length-1;
 show(n);
}
groups.forEach((row,i)=>{
 const button=document.createElement('button');
 button.textContent=row.title;
 button.onclick=()=>select(i,row.first||0);
 nav.append(button);
});
function split(p){
 share.value=p;
 scene.style.setProperty('--split',share.value+'%');
}
function drag(e){
 const rect=scene.getBoundingClientRect();
 split(Math.max(0,Math.min(100,Math.round(100*(e.clientX-rect.left)/rect.width))));
}
scene.onpointerdown=e=>{scene.setPointerCapture(e.pointerId);drag(e)};
scene.onpointermove=e=>{if(scene.hasPointerCapture(e.pointerId))drag(e)};
el('#prev').onclick=()=>show(Number(frame.value)-1);
el('#next').onclick=()=>show(Number(frame.value)+1);
el('#before').onclick=()=>split(100);
el('#after').onclick=()=>split(0);
frame.oninput=()=>show(Number(frame.value));
share.oninput=()=>split(share.value);
select(__INDEX__,__FRAME__);
</script></html>"""


def comparison(output, groups, title, location, old, now, note, index, frame):
    html = PAGE
    for key, text in {"TITLE": title, "LOCATION": location, "OLD": old, "NOW": now,
                      "NOTE": note, "INDEX": index, "FRAME": frame}.items():
        html = html.replace(f"__{key}__", str(text))
    payload = json.dumps(groups, ensure_ascii=False)
    output.write_text(html.replace("__DATA__", payload), encoding="utf-8")


def build(before, after, output):
    groups = []
    for title, frames, note in SEQUENCES:
        images = []
        for n in frames:
            path = f"bolt-{n:03d}.png"
            images.append(dict(n=n, old=jpg(before / path), now=jpg(after / path)))
        groups.append(dict(title=title, note=note, images=images))
    comparison(output, groups, "À travers le verre", "NORMANDIE", "0.23.0", "0.24.0",
               """Les flèches parcourent les captures sélectionnées parmi les 240 images du film.
Les deux prises utilisent les mêmes gestes tactiles simulés dans Godot sur ordinateur avec les ressources des APK, sous OpenGL ES 3.0.""", 2, 3)


if __name__ == "__main__":
    build(*map(Path, sys.argv[1:]))
