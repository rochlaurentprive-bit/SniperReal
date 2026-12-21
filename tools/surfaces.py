"""Bundle the 24 Hz surface test stills and isolated sounds into an offline viewer."""
import argparse
import base64
import io
import json
import wave
from pathlib import Path
import subprocess

SAMPLES = [
    ("wood", "Bois", "Normandie", "Les fibres s’ouvrent autour du point de contact et libèrent des éclats."),
    ("steel", "Métal", "Provence", "Les étincelles soulignent la direction de la face de la sangle."),
    ("stone", "Pierre", "Rhénanie", "Une poussière claire se disperse devant le muret."),
    ("soil", "Terre", "Vosges", "La poussière retombe sur une empreinte sombre."),
    ("snow", "Neige", "Ardennes", "La neige se soulève au-dessus du couvercle de la caisse."),
]


def encode(data):
    return base64.b64encode(data).decode("ascii")


def sample(directory, key, label, region, text):
    frames = []
    for frame in (0, 3, 6, 24):
        jpg = (directory / f"{key}-{frame:02d}.jpg").read_bytes()
        if not jpg.startswith(b"\xff\xd8") or not jpg.endswith(b"\xff\xd9"):
            raise ValueError(f"{key} / {frame}")
        frames.append("data:image/jpeg;base64," + encode(jpg))
    path = Path(__file__).resolve().parents[1] / "sound" / f"impact_{key}.ogg"
    pcm = subprocess.check_output(["ffmpeg", "-v", "error", "-i", str(path),
                                     "-ar", "44100", "-ac", "1", "-f", "s16le", "-"])
    audio = io.BytesIO()
    with wave.open(audio, "wb") as clip:
        clip.setparams((1, 2, 44100, 0, "NONE", "NONE"))
        clip.writeframes(pcm)
    return dict(label=label, region=region, text=text, frames=frames,
                sound="data:audio/wav;base64," + encode(audio.getvalue()))


PAGE = """<!doctype html>
<html lang="fr"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Ligne de brume • Les matières</title>
<style>
*{box-sizing:border-box}body{margin:0;color:#e8e5db;background:#101718;font:16px/1.45 system-ui,sans-serif}
main{width:min(94%,1000px);margin:0 auto;padding:24px 0 42px}
header,section,nav{display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap}
h1{font:normal clamp(27px,5.6vw,46px) Georgia,serif;margin:3px 0 12px}
small,#where{color:#efc17d;letter-spacing:.14em;text-transform:uppercase;font: bold 13px monospace}
nav{margin:10px 0}button{background:#1d2829;border:1px solid #435153;padding:12px 10px;color:inherit;
font:inherit;cursor:pointer;flex:1 0 auto;border-radius:4px;min-height:44px}
button:hover,button:focus-visible{border-color:#efc17d}button[aria-pressed=true]{color:#141819;background:#e6bb79}
img{display:block;width:100%;aspect-ratio:16/9;border-radius:4px;object-fit:contain}
section{margin:1em 0}p{margin:4px 0}#note{max-width:640px}audio{max-width:100%;height:43px}
footer{padding-top:16px;border-top:1px solid #354445;color:#adbfbd;font-size:14px}
@media(max-width:600px){button{font-size:14px;padding:10px 7px}nav{gap:4px}main{padding-top:14px}}
</style>
<main><header><small>SniperReal • Étude des matières</small><span id="where"></span></header>
<h1>Ligne de brume</h1>
<nav id="list" aria-label="Matière"></nav>
<img id="view" alt="">
<nav id="phase" aria-label="Instant du tir"></nav>
<section><p id="note" aria-live="polite"></p><audio id="clip" controls preload="metadata" aria-label="Son isolé"></audio></section>
<footer>Choisissez une matière et un instant. Le lecteur diffuse le son de cette surface seul, sans le fusil ni la musique.
Les quatre images de chaque série ont été rendues dans Godot sur ordinateur, à caméra fixe et sans interface.
Les essais utilisent la logique de tir du jeu à 24 images par seconde.</footer></main>
<script>
const data=DATA;
const q=id=>document.getElementById(id);
let selected=0,frame=1;
const phases=["Avant","Éclats","Dispersion","Trace"];
function draw(){
 const item=data[selected];
 q("view").src=item.frames[frame];
 q("view").alt=[item.region,item.label,phases[frame]].join(" • ");
 q("where").textContent=item.region;
 q("note").textContent=item.text;
 for(const [id,index] of [["list",selected],["phase",frame]]){
  Array.from(q(id).children).forEach((el,i)=>el.setAttribute("aria-pressed",String(index===i)));
 }
}
function select(i){
 q("clip").pause();
 selected=i;
 q("clip").src=data[i].sound;
 draw();
}
function buttons(id,titles,handler){
 titles.forEach((title,i)=>{
  const button=document.createElement("button");
  button.textContent=title;
  button.onclick=()=>handler(i);
  q(id).appendChild(button);
 });
}
buttons("list",data.map(d=>d.label),select);
buttons("phase",phases,i=>{frame=i;draw()});
select(0);
</script></html>"""

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    parser.add_argument("page", type=Path)
    args = parser.parse_args()
    items = [sample(args.directory, *row) for row in SAMPLES]
    args.page.write_text(PAGE.replace("const data=DATA;", "const data=" + json.dumps(items) + ";"),
                         encoding="utf-8")
