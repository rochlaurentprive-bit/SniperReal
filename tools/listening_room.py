"""Reconstruct four synchronized stems from the actual gameplay event sheet."""
import base64
import json
from pathlib import Path
import sys
from collections import defaultdict

import numpy as np
from scipy.signal import resample_poly
from film_surround import BLOCK, SR, render
from relief_gallery import jpg

PAGE = """<!doctype html>
<html lang="fr"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Ligne de brume • Chambre d’écoute</title>
<style>
*{box-sizing:border-box}body{margin:auto;background:#101718;color:#f6efe1;max-width:1100px;padding:clamp(14px,3vw,42px);font:16px/1.44 system-ui}
small,time,b{letter-spacing:.09em;color:#eac18b;font:600 13px monospace}
h1{font:normal clamp(30px,4.8vw,54px)/1.15 Georgia,serif;margin:8px 0 18px}
header,nav,footer,.row{display:flex;align-items:center;gap:9px;flex-wrap:wrap}
header{justify-content:space-between}button{color:inherit;background:#243232;border:1px solid #465553;border-radius:5px;min-height:44px;padding:8px 14px;font:inherit;cursor:pointer}
button[aria-pressed=true],#go{background:#efc17d;color:#191e1c;border-color:#efc17d}
:focus-visible{outline:3px solid #8ed7cb;outline-offset:3px}
main{display:grid;gap:24px;grid-template-columns:1.42fr 1fr;align-items:center;margin:16px 0}
figure{margin:0}img{width:100%;display:block;aspect-ratio:16/9;object-fit:cover;border-radius:4px}
figcaption,p{color:#bdd0cd;font-size:14px;margin:9px 0}
.row{margin-bottom:8px}.row button{flex:1;display:flex;align-items:center;justify-content:space-between;gap:12px}
.row button:last-child{flex:0;font-size:14px}i{height:18px;flex:1;max-width:100px;background:linear-gradient(to right,currentColor var(--peak,0%),transparent 0);opacity:.7;mask:repeating-linear-gradient(90deg,black 0 4px,transparent 4px 6px)}
footer{border-top:1px solid #415453;padding-top:16px}input{flex:1;min-width:80px;min-height:42px;accent-color:#efc17d}
#go{min-width:100px}time{min-width:95px}#now{min-height:24px}
@media(max-width:750px){main{grid-template-columns:1fr;gap:6px}header{gap:5px}h1{margin-bottom:5px}}
</style>
<header><div><small>LIGNE DE BRUME &nbsp; / &nbsp; 0.28.0</small><h1>Chambre d’écoute</h1></div>
<nav><button id="west">01 · Normandie</button><button id="snow">16 · Ardennes</button></nav></header>
<main><figure><img alt="Capture de la visée dans la mission sélectionnée">
<figcaption id="now" aria-live="polite"></figcaption></figure>
<section><div id="tracks"></div>
<nav><button id="all">Tout écouter</button><button id="wall">Rejouer le tir</button></nav>
<p>Coupez une piste ou choisissez Solo pour l’isoler. Au casque, repérez les échos de chaque côté.</p></section></main>
<footer><button id="go">Écouter</button><input aria-label="Position" type="range" min="0" max="12" value="0" step=".01"><time></time></footer>
<p id="note">Deux prises de douze secondes. Les pistes sont reconstruites en stéréo à partir des événements du moteur, avec un gain commun. L’image est un instantané de chaque partie. Le son direct du jeu est disponible dans les films.</p>
<script>
const bank=PAYLOAD;
const q=s=>document.querySelector(s), names=['Cordes de visée','Pouls et souffle','Échos des murs','Reste du jeu'];
const buttons=[], solos=[], meters=[];
let ctx, index=0, pos=0, origin=0, active=false, sources=[], controls=[], levels=[true,true,true,true], solo=-1;
const pressed=(b,v)=>b.setAttribute('aria-pressed',String(v));
names.forEach((title,k)=>{
 const line=document.createElement('div'),b=document.createElement('button'),s=document.createElement('button'),m=document.createElement('i');
 line.className='row';b.textContent=title;b.append(m);s.textContent='Solo';s.setAttribute('aria-label','Solo · '+title);
 line.append(b,s);q('#tracks').append(line);buttons.push(b);solos.push(s);meters.push(m);
 b.onclick=()=>{solo=-1;levels[k]=!levels[k];mix()};s.onclick=()=>{solo=solo===k?-1:k;mix()};
});
function enabled(k){return solo===-1?levels[k]:solo===k}
function mix(){
 names.forEach((_,k)=>{
  pressed(buttons[k],enabled(k));pressed(solos[k],solo===k);
  if(controls[k])controls[k].gain.setTargetAtTime(enabled(k)?1:0,ctx.currentTime,.009);
 });paint()
}
function paint(){
 const t=Math.min(287,Math.floor(pos*24));
 q('input').value=pos;q('time').textContent=pos.toFixed(1).replace('.',',')+' / 12 s';
 let status=pos<1.75?'Approche':pos<146/24?'Souffle retenu':pos<6.5?'Tir et retours de façade':pos<8?'Reprise de souffle':'Rechargement et déplacement';
 if(q('#now').textContent!==status)q('#now').textContent=status;
 meters.forEach((m,k)=>m.style.setProperty('--peak',(enabled(k)?bank[index].tracks[k].peaks[t]:0)+'%'));
}
function stop(){
 if(active)pos=Math.max(0,Math.min(12,ctx.currentTime-origin));
 active=false;sources.forEach(s=>{s.stop();s.disconnect()});controls.forEach(g=>g.disconnect());
 sources=[];controls=[];q('#go').textContent=pos>0&&pos<12?'Reprendre':'Écouter';paint()
}
function load(track){
 if(track.buffer)return track.buffer;
 const raw=atob(track.pcm),buf=ctx.createBuffer(2,raw.length/4,24000);
 for(let c=0;c<2;c++){
  const x=buf.getChannelData(c);
  for(let i=0;i<x.length;i++){
   let j=i*4+c*2, v=raw.charCodeAt(j)+raw.charCodeAt(j+1)*256;
   x[i]=(v>=32768?v-65536:v)/32768;
  }
 }
 track.buffer=buf;return buf
}
function start(){
 if(!ctx)ctx=new AudioContext();
 ctx.resume().catch(()=>{stop();q('#note').textContent='Autorisez la lecture audio pour utiliser le lecteur.'});
 if(pos>=12)pos=0;
 bank[index].tracks.forEach((track,k)=>{
  const s=ctx.createBufferSource(),g=ctx.createGain();s.buffer=load(track);
  g.gain.value=enabled(k)?1:0;s.connect(g);g.connect(ctx.destination);sources.push(s);controls.push(g)
 });
 const when=ctx.currentTime+.04;origin=when-pos;sources.forEach(s=>s.start(when,pos));active=true;q('#go').textContent='Pause'
}
function seek(t,play){stop();pos=t;paint();if(play&&pos<12)start()}
function region(k){const playing=active;stop();index=k;pos=0;q('img').src=bank[k].image;
 pressed(q('#west'),k===0);pressed(q('#snow'),k===1);paint();if(playing)start()}
function tick(){if(active){pos=Math.max(0,ctx.currentTime-origin);if(pos>=12)stop();else paint()}requestAnimationFrame(tick)}
q('#go').onclick=()=>active?stop():start();q('#wall').onclick=()=>seek(5.65,true);
q('#west').onclick=()=>region(0);q('#snow').onclick=()=>region(1);
q('#all').onclick=()=>{solo=-1;levels.fill(true);mix();if(!active)start()};
q('input').oninput=e=>seek(Number(e.target.value),active);
region(0);mix();tick()
</script></html>"""


def stems(folder):
    cues = defaultdict(list)
    rows = list(map(json.loads, (folder / "sound.jsonl").read_text().splitlines()))
    assert len(rows) == 288
    for i, (frame, _, _, voices) in enumerate(rows):
        assert frame == i
        for event in voices:
            cues[event[0], event[1]].append((frame, event))
    groups = [np.zeros((SR*12, 2)) for _ in range(4)]
    for (_, key), events in cues.items():
        group = {"suspens": 0, "pouls": 1, "reprise": 1, "facade": 2}.get(key, 3)
        track = np.zeros((SR*12, 6))
        render(track, key, events)
        groups[group] += track[:, :2] + .707*track[:, 2:3] + .82*track[:, 4:]
    data = np.array([resample_poly(t, 1, 2, axis=0) for t in groups])
    data[:, -6000:] *= np.linspace(1, 0, 6000)[:, None]
    assert np.all(np.isfinite(data)) and data.shape == (4, 288*(BLOCK//2), 2)
    assert np.all(data.std(axis=(1, 2)) > .001)
    assert np.max(abs(data[2, :146*1000-100])) == 0
    return data


def build(root, output):
    sessions = [root / "front0", root / "front15"]
    recordings = [stems(folder) for folder in sessions]
    scale = .91 / max(np.abs(arr).sum(axis=0).max() for arr in recordings)
    regions = []
    for folder, arr in zip(sessions, recordings):
        tracks = []
        for stem in arr*scale:
            peak = abs(stem.reshape(288, -1)).max(axis=1)
            db = 20*np.log10(np.maximum(peak, .00001))
            pcm = (stem*32767).astype("<i2").tobytes()
            tracks.append(dict(peaks=np.clip((db+50)*2, 0, 100).astype(int).tolist(),
                               pcm=base64.b64encode(pcm).decode("ascii")))
        regions.append(dict(image=jpg(folder / "ear-142.png"), tracks=tracks))
        print(folder.name, "crêtes", np.round(abs(arr*scale).max(axis=(1, 2)), 4))
    output.write_text(PAGE.replace("PAYLOAD", json.dumps(regions)), encoding="utf-8")


if __name__ == "__main__":
    build(*map(Path, sys.argv[1:]))
