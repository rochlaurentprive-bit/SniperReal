"""Map mission 02 onto its north-up 390 m chart using the two recorded paths."""
import base64
import csv
import json
import sys
from pathlib import Path

from landscape_report import image


def record(folder):
    with (folder / "mission.csv").open(encoding="utf8") as stream:
        data = list(csv.DictReader(stream))
    assert [int(r["Image"]) for r in data] == list(range(792))
    assert all(r["Etat"] == ("play" if i < 586 else "win") for i, r in enumerate(data))
    assert all(int(r["Retour"]) == (i >= 586) for i, r in enumerate(data))
    assert all(int(r["Cinematique"]) == (586 <= i < 748) for i, r in enumerate(data))
    assert all(int(r["Etape"]) == (i >= 42) + (i >= 238) for i, r in enumerate(data))
    assert all(float(r["Vie"]) == 100 for r in data)
    track = [[round(float(row[k]), 2) for k in ("X", "Z", "AgentX", "AgentZ", "Distance", "Tirs")]
             for row in data]
    return track


PAGE = """<!doctype html>
<html lang="fr"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Le courrier de Bayeux · Ligne de brume</title>
<style>
*{box-sizing:border-box}body{background:#111d20;color:#f5f0db;margin:auto;width:min(1260px,94%);font:16px/1.5 system-ui}
h1{font:normal clamp(30px,5vw,60px) Georgia;margin:0 0 18px}header{margin:28px 0 4px;color:#eab96e;letter-spacing:.19em;font:bold 12px system-ui}
main{display:grid;grid-template-columns:2fr 1fr;gap:18px}aside,section{min-width:0}
[hidden]{display:none!important}img,svg,video{width:100%;display:block;height:auto}svg{background:#ccbd98}
nav,footer,.row{display:flex;flex-wrap:wrap;gap:6px;align-items:center}
button{padding:12px 15px;background:#223439;border:1px solid #45585a;color:inherit;font:inherit;cursor:pointer}
button[aria-pressed=true],button:hover{background:#eabb73;color:#162327}
nav{margin:16px 0}small,footer{color:#beccca}footer{margin:26px 0;border-top:1px solid #415455;padding-top:14px;font-size:14px}
.row{margin:12px 0;flex-wrap:nowrap}.row input{flex:1;min-width:40px;accent-color:#ebbd74}
output{font-variant-numeric:tabular-nums}strong{color:#eabb73}b{color:#99e3ca}p{margin:10px 0 0}
@media(max-width:800px){main{display:block}aside{margin:18px auto;max-width:460px}header{letter-spacing:.1em}button{font-size:14px;padding:11px}body{font-size:15px}}
</style>
<header>LIGNE DE BRUME　 /　 NORMANDIE　 /　 02</header>
<h1>Le courrier de Bayeux</h1>
<nav aria-label="Chapitres"></nav><p style="margin:0 0 14px"><button id="toggle" hidden>▶ Voir le film sur la carte</button></p>
<main><section>
<video id="movie" controls playsinline hidden preload="none" width="960" height="540" MOVIE_ATTR></video>
<img id="still" width="960" height="540" alt="">
<div class="row"><button id="prev" aria-label="Image précédente">‹</button>
<input id="bar" type="range" min="0" max="47" value="0" step="1" aria-label="Parcourir les 48 images">
<button id="next" aria-label="Image suivante">›</button><output id="time"></output></div>
<strong id="stats"></strong><p id="note" aria-live="polite"></p>
</section><aside>
<svg viewBox="-179 -156 110 110" role="img" aria-label="Trajets vers la sacoche et le repli, nord en haut">
<image x="-195" y="-195" width="390" height="390" href="data:image/jpeg;base64,MAP_IMAGE"/>
<g fill="none" stroke-linejoin="round" stroke-linecap="round">
<circle cx="-86" cy="-84" r="7" stroke="#243638" stroke-width=".7" stroke-dasharray="1 1"/>
<path d="M-172 -51h20" stroke="#273133" stroke-width="1.2"/>
<polyline id="a" stroke="#392f28" stroke-width="1.9"/><polyline id="b" stroke="#1f3737" stroke-width="1.9"/>
<polyline id="hero" stroke="#ffbe4d" stroke-width="1.1"/><polyline id="agent" stroke="#48f7df" stroke-width="1.1" stroke-dasharray="1.3 1.6"/>
</g>
<g style="font:bold 4px system-ui" fill="#192826" stroke="#ecdfbc" stroke-width="1" paint-order="stroke">
<text x="-136" y="-131">Sacoche</text><text x="-97" y="-73">Repli</text><text x="-172" y="-54">20 m</text></g>
<path fill="#46271e" d="M-124 -127h3.6v4h-3.6z"/>
<circle id="me" r="2.4" stroke="#392f28" fill="#ffbe4d"/><circle id="him" r="2" stroke="#193c3b" fill="#48f7df"/>
</svg>
<p><strong>● Joueur</strong>　 <b>● Marcel</b>　 <span id="gap"></span></p>
<small>Nord en haut. Le cercle indique les sept mètres autour du repli.</small>
</aside></main>
<footer>0.38.0 · 48 vues Godot tirées du film à 24 i/s. Commandes de manette simulées, cadrage et trajet assistés par le pilote de test. Le chronomètre du film inclut la cinématique et le rapport.</footer>
<script>
const frames=FRAMES_DATA,track=TRACK_DATA;
const chapters=[
 [10,'Rendez-vous','Marcel se met en route au premier ordre. Sur la carte du jeu, cherchez le L.'],
 [42,'Observation','Le poste est identifié. La sacoche devient le prochain objectif.'],
 [68,'Patrouille','Le joueur prend le temps de viser. Marcel suit son trajet à travers le poste.'],
 [238,'Sacoche','La sacoche est récupérée. Le joueur accélère vers le sud-est, Marcel prend du retard.'],
 [432,'Repli','Restez quatre secondes au point de repli sans alerte. Le cercle sur le plan indique où Marcel doit arriver.'],
 [533,'Attente','Le délai est écoulé. Gardez l’ordre Suivre pour attendre Marcel. Halte permettrait de terminer seul.'],
 [593,'Retour','Marcel est entré dans la zone de repli. La cinématique de fin commence.'],
 [631,'Signal','Marcel lève le feu de signalisation. Les avions passent au-dessus du poste.'],
 [670,'Survol','Les deux avions quittent le secteur. Observez les tourbillons derrière les ailes.'],
 [758,'Rapport','Escorte réussie. Chaque prochain déploiement en Normandie donne un quatrième galet.']
];
const el=id=>document.getElementById(id),bar=el('bar'),number=n=>n.toFixed(1).replace('.',',');
const buttons=chapters.map(([n,title],j)=>{
 const btn=document.createElement('button');btn.textContent=title;
 btn.onclick=()=>show(frames.findIndex(f=>f[0]===n));document.querySelector('nav').append(btn);return btn
});
const movie=el('movie'),toggle=el('toggle');
let playing=false;
function show(i){
 i=Math.max(0,Math.min(frames.length-1,i));
 if(playing) movie.currentTime=frames[i][0]/24;
 draw(i,frames[i][0]);
}
function draw(i,n){
 i=Math.max(0,Math.min(frames.length-1,i));bar.value=i;
 const src=frames[i][1],row=track[n],chapter=Math.max(0,chapters.filter(c=>c[0]<=n).length-1);
 buttons.forEach((b,j)=>b.setAttribute('aria-pressed',String(j===chapter)));
 if(!playing){el('still').src=src;el('still').alt=chapters[chapter][1]+' · image '+n}
 el('time').textContent=number(n/24)+' s';
 el('stats').textContent=(playing?'Film':(i+1)+' / 48')+'　 ·　 '+row[5]+' tir'+(row[5]>1?'s':'')+'　 ·　 100 % de vitalité';
 el('gap').textContent='Écart '+number(row[4])+' m';
 el('note').textContent=chapters[chapter][2];
 for(const [line,edge,dot,k] of [['hero','a','me',0],['agent','b','him',2]]){
  const points=track.slice(0,n+1).map(p=>p[k]+','+p[k+1]).join(' ');
  for(const id of [line,edge])el(id).setAttribute('points',points);
  el(dot).setAttribute('cx',row[k]);el(dot).setAttribute('cy',row[k+1]);
 }
}
function sync(){
 if(!playing)return;
 const n=Math.min(791,Math.max(0,Math.floor(movie.currentTime*24+.0001)));
 const next=frames.findIndex(f=>f[0]>n);
 draw(next<0?47:Math.max(0,next-1),n)
}
movie.ontimeupdate=movie.onseeked=sync;
toggle.hidden=!movie.hasAttribute('src');
toggle.onclick=()=>{
 playing=!playing;
 movie.hidden=!playing;el('still').hidden=playing;
 toggle.textContent=playing?'Retour aux 48 vues':'▶ Voir le film sur la carte';
 if(playing){
  movie.currentTime=+bar.value===0?0:frames[+bar.value][0]/24;
  sync();movie.play().catch(()=>{})
 }else{
  movie.pause();show(+bar.value)
 }
};
movie.onerror=()=>{if(playing)toggle.onclick();toggle.hidden=true};
bar.oninput=()=>show(+bar.value);el('prev').onclick=()=>show(+bar.value-1);
el('next').onclick=()=>show(+bar.value+1);show(0);
</script></html>"""


def build(folder, output, film=None):
    track = record(folder)
    frames = [[int(f.stem[-3:]), image(folder, f.stem)] for f in sorted(folder.glob("route-*.png"))]
    assert len(frames) == 48
    chart = Path(__file__).resolve().parents[1] / "art/charts/0.jpg"
    page = PAGE.replace("MAP_IMAGE", base64.b64encode(chart.read_bytes()).decode())
    log = folder / "run.log"
    if log.is_file() and "SWITCH 490 touch true" in log.read_text():
        page = page.replace("Commandes de manette simulées", "Manette et gestes tactiles simulés")
        page = page.replace(" [533,'Attente'", """ [468,'Croix gauche','Le joueur se penche avec la manette. Le point sur la carte ne bouge pas.'],
 [502,'Écran tactile','Un appui a recentré la caméra. Le bouton droit permet de se pencher de l’autre côté.'],
 [533,'Attente'""")
    attr = 'src="data:video/mp4;base64,' + base64.b64encode(film.read_bytes()).decode() + '"' if film else ""
    page = page.replace("MOVIE_ATTR", attr)
    output.write_text(page.replace("TRACK_DATA", json.dumps(track)).replace("FRAMES_DATA", json.dumps(frames)),
                      encoding="utf8")


if __name__ == "__main__":
    build(Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3]) if len(sys.argv) > 3 else None)
