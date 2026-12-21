"""Build an offline report from two sets of profile_fronts.gd captures."""
import argparse
import base64
import json
import subprocess
from pathlib import Path

MODES = ["play", "zoom", "eco", "intro"]
KEYS = [f"{zone}-{mode}" for zone in range(5) for mode in MODES]


def read(directory):
    rows = json.loads((directory / "profile.json").read_text())
    result = {name: counts for name, *counts in rows}
    if len(rows) != 20 or sorted(result) != sorted(KEYS):
        raise ValueError("Jeu de mesures incomplet")
    for name, counts in result.items():
        if len(counts) != 4 or not all(type(x) is int and x > 0 for x in counts):
            raise ValueError(name)
        counts.append(encode(directory / (name + ".png")))
    return result


def encode(path):
    with path.open("rb") as image:
        if image.read(24)[16:24] != bytes.fromhex("00000500000002d0"):
            raise ValueError("Format attendu de 1280 × 720")
    compressed = subprocess.check_output([
        "ffmpeg", "-v", "error", "-i", path, "-frames:v", "1",
        "-c:v", "mjpeg", "-q:v", "2", "-f", "image2pipe", "-"
    ])
    return "data:image/jpeg;base64," + base64.b64encode(compressed).decode()


def portraits(folders):
    if not folders:
        return []
    return [[encode(directory / f"{actor}-{pose}.png") for directory in folders]
            for actor in range(2) for pose in range(3)]


def details(folders, prefix):
    if not folders:
        return []
    return [[[encode(folder / f"{prefix}-{zone}-{shot}.png") for folder in folders]
             for shot in range(3)] for zone in range(5)]


def bolt(folders):
    if not folders:
        return []
    names = [sorted(p.name for p in folder.glob("bolt-[0-9][0-9][0-9].png"))
             for folder in folders]
    if names[0] != names[1] or len(names[0]) != 30:
        raise ValueError("Les 30 poses de chaque fusil doivent correspondre.")
    return [[int(name[5:8]), *(encode(folder / name) for folder in folders)]
            for name in names[0]]


def steps(folders):
    if not folders:
        return []
    marks = [5, 12, 18, 23, 30, 40, 52, 63, 72, 78, 84, 89, 95, 102, 111]
    return [[mark, *(encode(folder / f"step-{mark:03d}.png") for folder in folders)]
            for mark in marks]



HTML = """<!doctype html><html lang="fr"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Ligne de brume • Comparaison des cinq fronts</title>
<style>
*{box-sizing:border-box}body{margin:0 auto;max-width:1080px;background:#10191c;color:#f2f0df;
font:16px/1.4 system-ui,sans-serif;padding:clamp(12px,3vw,40px)}
h1{margin:0;font-size:clamp(28px,4vw,44px);letter-spacing:-.03em}
header,nav,.legend{display:flex;align-items:center;justify-content:space-between;gap:8px;flex-wrap:wrap}
b,small{color:#f6bf63;letter-spacing:.08em;font:600 13px monospace}
button,select{font:inherit;flex:1;color:inherit;padding:12px;background:#1d2d31;border:1px solid #476064;border-radius:4px}
button{flex:0 0 auto;cursor:pointer}button:hover{border-color:#f6bf63}
#motion:not([hidden]){display:flex;align-items:center;gap:12px;margin-top:12px}
#motion input{min-width:48px}#motion output{white-space:nowrap}
nav{margin:18px 0 12px}figure{position:relative;margin:0;aspect-ratio:16/9;background:#172326}
img{position:absolute;width:100%;inset:0}#old{clip-path:inset(0 calc(100% - var(--cut)) 0 0)}
i{position:absolute;top:0;bottom:0;left:var(--cut);width:2px;background:#ffcc75}
input{margin:8px 0;width:100%;accent-color:#f6bf63;cursor:ew-resize}
.legend{color:#c3ceca;font-size:14px}.cards{display:grid;grid-template-columns:repeat(3,1fr);gap:10px;margin:20px 0}
article{padding:14px;background:#1b292d;border-left:2px solid #c8a266}
strong{font-size:clamp(20px,3vw,32px);display:block}p{color:#b5c3c2}#total{color:#ffcf84}
@media(max-width:620px){.cards{grid-template-columns:1fr}article{display:grid;grid-template-columns:1fr auto}article span{grid-column:1/3}strong{font-size:18px}}
</style>
<header><h1>Ligne de brume</h1><b>RAPPORT DE RENDU • ANDROID</b></header>
<nav><select id="portrait" aria-label="Scène">
<option value="">Mesures des cinq fronts</option>
<option id="bolt" value="bolt">Fusil • Normandie</option>
<option id="street" value="street">Villages • Cinq fronts</option>
<option id="truck" value="truck">Camions • Cinq fronts</option>
<option id="walk" value="walk">Patrouille • Ardennes</option>
<optgroup id="poses" label="Provence"><option value="0">Officier • Portrait</option>
<option value="1">Officier • Marche</option>
<option value="2">Officier • Alerte</option>
<option value="3">Garde • Portrait</option>
<option value="4">Garde • Marche</option>
<option value="5">Garde • Alerte</option></optgroup></select>
<select id="region" aria-label="Front"><option>Normandie</option><option>Provence</option>
<option>Vosges</option><option>Ardennes</option><option>Rhénanie</option></select>
<select id="angle" aria-label="Point de vue" hidden>
<option>Vue générale</option><option>Cabine</option><option>Chargement</option></select>
<select id="mode" aria-label="Cadrage"><option value="play">Vue libre</option><option value="zoom">Lunette ×10</option>
<option value="eco">Mode Éco</option><option value="intro">Cinématique</option></select></nav>
<figure style="--cut:50%"><img id="new" alt="Version AFTER_VERSION"><img id="old" alt="Version BEFORE_VERSION"><i></i></figure>
<input type="range" value="50" aria-label="Part visible de la version précédente">
<div class="legend"><span>← BEFORE_VERSION</span><span>Déplacez le curseur</span><span>AFTER_VERSION →</span></div>
<section id="motion" hidden>
<button id="prev" aria-label="Image précédente">←</button>
<input id="time" type="range" aria-label="Étape du mouvement" min="0" max="14" value="3">
<output id="counter" for="time"></output>
<button id="next" aria-label="Image suivante">→</button></section>
<div class="cards"></div><p id="total"></p>
<p>Les compteurs de Godot incluent le décor, les ombres, l’arme et l’interface visibles dans le cadre.
Les nœuds décrivent la scène chargée. Les mesures comparent les ressources de deux APK rendues sur ordinateur
avec Godot 4.7.2 et Mesa llvmpipe en 1 280 × 720. Les images sont compressées en JPEG pour ce rapport.</p>
<p>Ces valeurs ne mesurent ni la cadence d’un téléphone ni la consommation de sa batterie.</p>
<script>
const runs=DATA;
const gallery=PORTRAITS;
const trucks=CONVOY;
const streets=VILLAGE;
const frames=STEPS;
const sequence=BOLT;
const el = q=>document.querySelector(q);
const fmt = n=>n.toLocaleString("fr-FR");
const diff = (a,b)=>((b/a-1)*100).toLocaleString("fr-FR",{maximumFractionDigits:1,signDisplay:"exceptZero"})+" %";
function update(){
 const portrait=el("#portrait").value;
 const rifle=portrait==="bolt";
 const walking=portrait==="walk" || rifle;
 const close=!!portrait;
 el("#motion").hidden=!walking;
 const village=portrait==="street";
 const detail=portrait==="truck" || village;
 el("#angle").hidden=!detail;
 el("#region").hidden=close && !detail;
 el("#mode").hidden=close;
 if(detail){
   const angles=village?["Façade","Fenêtre","Pignon"]:["Vue générale","Cabine","Chargement"];
   Array.from(el("#angle").options).forEach((e,i)=>e.textContent=angles[i]);
   const shot=el("#angle").selectedIndex;
   const [a,b]=(village?streets:trucks)[el("#region").selectedIndex][shot];
   el("#old").src=a; el("#new").src=b;
   el(".cards").innerHTML="";
   el("#total").textContent=village?[
     "Même rue et même lumière. Faites glisser le curseur pour comparer les ouvertures, les gouttières et les portes.",
     "Les six carreaux donnent sur une même pièce simulée. Dans les Ardennes, cherchez la lampe derrière les rideaux.",
     "Les pignons suivent la pente du toit. Sur les côtés, les fenêtres reçoivent elles aussi des volets, des appuis et des ferrures."
   ][shot]:[
     "Même caméra, éclairage du niveau et position du camion. Comparez la cabine, le galbe des ailes et le contact des roues avec le terrain.",
     "Observez les joints, les essuie-glaces, les rétroviseurs et les reflets du ciel. La lunette permet aussi de distinguer les ouïes du capot.",
     "Les arceaux tendent la bâche au-dessus de la caisse en bois. Les sangles cachent une partie de la toile et les attaches maintiennent le hayon."
   ][shot];
   return;
 }
 if(walking){
   const source=rifle?sequence:frames;
   el("#time").max=source.length-1;
   const i=Math.min(source.length-1,Number(el("#time").value));
   const [n,a,b]=source[i];
   el("#old").src=a; el("#new").src=b;
   el("#counter").textContent=(i+1)+" / "+source.length;
   el("#prev").disabled=!i;
   el("#next").disabled=i===source.length-1;
   if(rifle){
     const step=n<32?"Garde":n<36?"Recul et fumée":n<45?"Prise du levier":n<54?"Éjection":n<68?"Fermeture":n<96?"Second tir":n<126?"Première cartouche":n<145?"Deuxième cartouche":n<162?"Verrouillage":n<192?"Visée":"Déplacement";
     el(".cards").innerHTML="";
     el("#total").textContent=step+" • "+(n/24).toFixed(2).replace(".",",")+" s • Le premier curseur compare les deux versions. Le second parcourt les gestes de la mission 01.";
     return;
   }
   const phase=n<72?"Marche":n<84?"Flexion des genoux":n<95?"Chute et lâcher du fusil":"Position au sol";
   el(".cards").innerHTML="";
   el("#total").textContent=phase+" • "+(n/24).toFixed(2).replace(".",",")+" s • Déplacez le premier curseur pour comparer les versions et le second pour suivre le mouvement. La caméra suit le même trajet d’essai dans les Ardennes.";
   return;
 }
 if(close){
   const [a,b]=gallery[Number(portrait)];
   el("#old").src=a; el("#new").src=b;
   el(".cards").innerHTML="";
   el("#total").textContent="Provence • Même caméra et même éclairage. Les poses sont fixées pour comparer les modèles au repos, en marche et en alerte.";
   return;
 }
 const key=el("#region").selectedIndex+"-"+el("#mode").value;
 const [a,b]=runs.map(x=>x[key]);
 el("#old").src=a[4]; el("#new").src=b[4];
 el(".cards").innerHTML=[[0,"Appels de dessin"],[1,"Primitives"],[3,"Nœuds"]].map(([i,title])=>
  `<article>${title}<strong>${diff(a[i],b[i])}</strong><span>${fmt(a[i])} → ${fmt(b[i])}</span></article>`).join("");
 const [x,y]=runs.map(r=>Object.entries(r).filter(([k])=>k.endsWith("-"+el("#mode").value))
  .reduce((n,[k,v])=>n+v[0],0));
 el("#total").textContent=`Sur les cinq fronts dans ce mode, le total passe de ${fmt(x)} à ${fmt(y)} appels de dessin (${diff(x,y)}).`;
}
el("input").oninput=e=>el("figure").style.setProperty("--cut",e.target.value+"%");
el("#prev").onclick=()=>{el("#time").stepDown();update()};
el("#next").onclick=()=>{el("#time").stepUp();update()};
el("#time").oninput=update;
el("#bolt").hidden=!sequence.length;
el("#walk").hidden=!frames.length;
el("#poses").hidden=!gallery.length;
el("#street").hidden=!streets.length;
el("#truck").hidden=!trucks.length;
el("#portrait").hidden=!gallery.length && !frames.length && !trucks.length && !streets.length && !sequence.length;
el("#angle").onchange=update;
el("#portrait").value=sequence.length?"bolt":streets.length?"street":trucks.length?"truck":(gallery.length?"3":"");
el("#portrait").onchange=()=>{el("#time").value=0;update()};
el("#region").onchange=el("#mode").onchange=update;
if(sequence.length)el("#time").value=0;
update();
</script></html>"""

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("before", type=Path)
    parser.add_argument("after", type=Path)
    parser.add_argument("report", type=Path)
    parser.add_argument("--portraits", nargs=2, type=Path, metavar=("OLD", "NEW"))
    parser.add_argument("--villages", nargs=2, type=Path, metavar=("OLD", "NEW"))
    parser.add_argument("--convoy", nargs=2, type=Path, metavar=("OLD", "NEW"))
    parser.add_argument("--bolt", nargs=2, type=Path, metavar=("OLD", "NEW"))
    parser.add_argument("--steps", nargs=2, type=Path, metavar=("OLD", "NEW"))
    parser.add_argument("--versions", nargs=2, default=["0.9.0", "0.10.0"], metavar=("OLD", "NEW"))
    args = parser.parse_args()
    runs = [read(args.before), read(args.after)]
    page = HTML.replace("PORTRAITS", json.dumps(portraits(args.portraits)))
    page = page.replace("const trucks=CONVOY;", "const trucks=" + json.dumps(details(args.convoy, "truck")) + ";")
    page = page.replace("const streets=VILLAGE;", "const streets=" + json.dumps(details(args.villages, "street")) + ";")
    page = page.replace("const frames=STEPS;", "const frames=" + json.dumps(steps(args.steps)) + ";")
    page = page.replace("const sequence=BOLT;", "const sequence=" + json.dumps(bolt(args.bolt)) + ";")
    for key, value in zip(("BEFORE_VERSION", "AFTER_VERSION"), args.versions):
        if not all(part.isdecimal() for part in value.split(".")):
            parser.error("Numéro de version invalide")
        page = page.replace(key, value)
    args.report.write_text(page.replace("const runs=DATA;", "const runs=" + json.dumps(runs) + ";"),
                           encoding="utf-8")
