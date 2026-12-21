"""Offline comparison of the same 24 fps touch rehearsal in two filmed builds."""
import argparse
from base64 import b64encode
import io
import json
from pathlib import Path
import subprocess
import wave

FRAMES = [
    (92, "Entrée", "L’introduction se rapproche du cadran et de la grille du haut-parleur."),
    (121, "Cadran", "Le nouvel angle révèle les deux molettes, les prises, les sangles et les câbles."),
    (311, "Lunette", "La visée ×10 montre le poste avant le tir, à la même distance dans les deux versions."),
    (333, "Contact", "La première décharge éclaire brièvement le coffre et le sol."),
    (336, "Étincelles", "Les étincelles suivent des trajectoires courbes. Le poste est déjà hors service."),
    (345, "Fumée", "Le coffre et le châssis restent en place. Le joueur passe à la recherche de la sacoche."),
]


def stills(movie):
    streams = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-show_streams", "-select_streams", "v:0", "-of", "json", movie
    ]))["streams"]
    video = streams[0]
    if video["avg_frame_rate"] != "24/1" or int(video["nb_frames"]) != 406:
        raise ValueError("Le film doit contenir 406 images à 24 Hz")
    select = "+".join(f"eq(n,{n})" for n, _, _ in FRAMES)
    data = subprocess.check_output([
        "ffmpeg", "-v", "error", "-i", movie, "-an", "-vf", f"select='{select}'",
        "-fps_mode", "vfr", "-vcodec", "mjpeg", "-q:v", "2", "-f", "image2pipe", "-"
    ])
    frames = [chunk+b"\xff\xd9" for chunk in data.split(b"\xff\xd9") if chunk]
    if len(frames) != len(FRAMES) or not all(x.startswith(b"\xff\xd8") for x in frames):
        raise ValueError("Images absentes")
    return ["data:image/jpeg;base64," + b64encode(x).decode("ascii") for x in frames]


def cue():
    path = Path(__file__).resolve().parents[1] / "sound/arc.ogg"
    data = subprocess.check_output(["ffmpeg", "-v", "error", "-i", path, "-ac", "1",
                                    "-ar", "44100", "-f", "s16le", "-"])
    dest = io.BytesIO()
    with wave.open(dest, "wb") as output:
        output.setparams((1, 2, 44100, 0, "NONE", "NONE"))
        output.writeframes(data)
    return "data:audio/wav;base64," + b64encode(dest.getvalue()).decode("ascii")


PAGE = """<!doctype html>
<html lang="fr"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Ligne de brume • Sur le fil</title>
<style>
*{box-sizing:border-box}body{margin:0;padding:20px 0;background:#0e171b;color:#f0eee4;font:16px/1.48 system-ui,sans-serif}
main{width:min(94%,1060px);margin:auto}header,nav,section,aside{display:flex;align-items:center;justify-content:space-between;gap:8px;flex-wrap:wrap}
header{border-top:1px solid #576061;padding-top:15px}h1{font:normal clamp(2.2rem,6vw,3.6rem) Georgia,serif;margin:0}
small{color:#f0bc79;font:bold 13px monospace;letter-spacing:.14em}nav{margin:14px 0}
button{color:inherit;background:#162326;flex:auto;min-height:43px;border:1px solid #3b4c51;border-radius:3px;
padding:7px 12px;cursor:pointer;font-weight:600;font-size:15px}button[aria-pressed=true]{background:#f1bd72;color:#12191a}
button:hover{border-color:#f1bd72}figure{margin:0;position:relative;aspect-ratio:16/9;overflow:hidden;--cut:0%}
img{position:absolute;inset:0;width:100%;height:100%;object-fit:contain}
#old{clip-path:inset(0 calc(100% - var(--cut)) 0 0)}figure i{position:absolute;top:0;bottom:0;left:var(--cut);width:2px;background:#f1bd72}
input{width:100%;margin:0;height:38px;accent-color:#f1bd72}aside{font-size:14px;color:#cad5d5}
p{margin:14px 0 20px;min-height:3em}footer,section{border-top:1px solid #384647;padding:16px 0}
audio{width:min(100%,310px);height:40px}footer{color:#adbbbc;font-size:14px}
@media(max-width:620px){nav{gap:4px}button{font-size:14px;padding:6px;flex:1 0 30%}aside span{display:none}}
</style><main><header><div><small>LIGNE DE BRUME • ARDENNES</small><h1>Sur le fil</h1></div><small id="time"></small></header>
<nav id="chapters" aria-label="Plan de la mission"></nav>
<figure id="stage"><img id="new" alt="Version 0.12.0"><img id="old" alt="Version 0.11.0"><i></i></figure>
<input id="cut" type="range" value="0" min="0" max="100" aria-label="Proportion visible de la version précédente">
<aside><b>← 0.11.0</b><span>Faites glisser le curseur pour comparer</span><b>0.12.0 →</b></aside>
<p id="description" aria-live="polite"></p>
<section><strong>Court-circuit • Bruitage isolé</strong><audio id="sound" controls preload="metadata"></audio></section>
<footer>Douze images issues de deux prises de la mission 16, rendues sur ordinateur avec les ressources des APK.
Le pilote reproduit 167 gestes et événements tactiles à 24 images par seconde. Le cadrage de la cinématique change entre les deux prises.
Les deux films utilisent ensuite le même parcours. La fumée et les flocons peuvent varier.</footer></main>
<script>
const shots=SHOTS;
const el=id=>document.getElementById(id);
function choose(index){
 const [frame,label,note,oldPic,newPic]=shots[index];
 el("old").src=oldPic;el("new").src=newPic;
 el("description").textContent=note;
 el("time").textContent="MISSION 16    /    "+(frame/24).toFixed(2).replace(".",",")+" s";
 Array.from(el("chapters").children).forEach((btn,i)=>btn.setAttribute("aria-pressed",String(i===index)));
}
shots.forEach((row,i)=>{
 const btn=document.createElement("button");
 btn.textContent=row[1];btn.onclick=()=>choose(i);el("chapters").appendChild(btn);
});
el("cut").oninput=()=>el("stage").style.setProperty("--cut",el("cut").value+"%");
el("sound").src="SOUND";
choose(1);
</script></html>"""

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("before", type=Path)
    parser.add_argument("after", type=Path)
    parser.add_argument("result", type=Path)
    args = parser.parse_args()
    a, b = stills(args.before), stills(args.after)
    shots = [(*row, a[i], b[i]) for i, row in enumerate(FRAMES)]
    html = PAGE.replace('"SOUND"', json.dumps(cue())).replace('=SHOTS;', '=' + json.dumps(shots) + ';')
    args.result.write_text(html, encoding="utf-8")
