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




HTML = """<!doctype html><html lang="fr"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Ligne de brume • Comparaison des cinq fronts</title>
<style>
*{box-sizing:border-box}body{margin:0 auto;max-width:1080px;background:#10191c;color:#f2f0df;
font:16px/1.4 system-ui,sans-serif;padding:clamp(12px,3vw,40px)}
h1{margin:0;font-size:clamp(28px,4vw,44px);letter-spacing:-.03em}
header,nav,.legend{display:flex;align-items:center;justify-content:space-between;gap:8px;flex-wrap:wrap}
b,small{color:#f6bf63;letter-spacing:.08em;font:600 13px monospace}
select{font:inherit;flex:1;color:inherit;padding:12px;background:#1d2d31;border:1px solid #476064;border-radius:4px}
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
<option value="0">Officier • Portrait</option>
<option value="1">Officier • Marche</option>
<option value="2">Officier • Alerte</option>
<option value="3">Garde • Portrait</option>
<option value="4">Garde • Marche</option>
<option value="5">Garde • Alerte</option></select>
<select id="region" aria-label="Front"><option>Normandie</option><option>Provence</option>
<option>Vosges</option><option>Ardennes</option><option>Rhénanie</option></select>
<select id="mode" aria-label="Cadrage"><option value="play">Vue libre</option><option value="zoom">Lunette ×10</option>
<option value="eco">Mode Éco</option><option value="intro">Cinématique</option></select></nav>
<figure style="--cut:50%"><img id="new" alt="Version AFTER_VERSION"><img id="old" alt="Version BEFORE_VERSION"><i></i></figure>
<input type="range" value="50" aria-label="Part visible de la version précédente">
<div class="legend"><span>← BEFORE_VERSION</span><span>Déplacez le curseur</span><span>AFTER_VERSION →</span></div>
<div class="cards"></div><p id="total"></p>
<p>Les compteurs de Godot incluent le décor, les ombres, l’arme et l’interface visibles dans le cadre.
Les nœuds décrivent la scène chargée. Les mesures comparent les ressources de deux APK rendues sur ordinateur
avec Godot 4.7.2 et Mesa llvmpipe en 1 280 × 720. Les images sont compressées en JPEG pour ce rapport.</p>
<p>Ces valeurs ne mesurent ni la cadence d’un téléphone ni la consommation de sa batterie.</p>
<script>
const runs=DATA;
const gallery=PORTRAITS;
const el = q=>document.querySelector(q);
const fmt = n=>n.toLocaleString("fr-FR");
const diff = (a,b)=>((b/a-1)*100).toLocaleString("fr-FR",{maximumFractionDigits:1,signDisplay:"exceptZero"})+" %";
function update(){
 const portrait=el("#portrait").value;
 const close=gallery.length>0 && !!portrait;
 el("#mode").hidden=el("#region").hidden=close;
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
el("#portrait").hidden=!gallery.length;
el("#portrait").value=gallery.length?"3":"";
el("#portrait").onchange=el("#region").onchange=el("#mode").onchange=update;
update();
</script></html>"""

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("before", type=Path)
    parser.add_argument("after", type=Path)
    parser.add_argument("report", type=Path)
    parser.add_argument("--portraits", nargs=2, type=Path, metavar=("OLD", "NEW"))
    parser.add_argument("--versions", nargs=2, default=["0.9.0", "0.10.0"], metavar=("OLD", "NEW"))
    args = parser.parse_args()
    runs = [read(args.before), read(args.after)]
    page = HTML.replace("PORTRAITS", json.dumps(portraits(args.portraits)))
    for key, value in zip(("BEFORE_VERSION", "AFTER_VERSION"), args.versions):
        if not all(part.isdecimal() for part in value.split(".")):
            parser.error("Numéro de version invalide")
        page = page.replace(key, value)
    args.report.write_text(page.replace("const runs=DATA;", "const runs=" + json.dumps(runs) + ";"),
                           encoding="utf-8")
