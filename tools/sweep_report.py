"""Pair unmodified observation frames with recorded world coordinates, offline."""
import csv
import json
import math
from pathlib import Path
import sys

from landscape_report import image


def collect(player, patrol):
    table = (player / 'search.csv').read_bytes()
    assert table == (patrol / 'search.csv').read_bytes(), "La caméra a changé la simulation"
    rows = [{k: float(v) for k, v in row.items()}
            for row in csv.DictReader(table.decode().splitlines())]
    assert len(rows) == 288
    last = [rows[45][k] for k in ('X', 'Z')]
    order = ('A', 'B', 'C')
    route = []
    for n, r in enumerate(rows):
        assert r['Image'] == n and abs(r['Temps'] - (n + 1) / 24) < .00001
        assert r['Vie'] == 100 and r['Contacts'] == int(n >= 38)
        assert r['Actif'] == int(46 <= n < 190) and r['Ratissages'] == int(n >= 46)
        for i, guard in enumerate(order):
            # B and C process the new order in the same tick. Their clocks
            # expire one frame ahead of A, who starts the search after his tick.
            stop = 190 if i == 0 else 189
            assert r[guard + '_Role'] == int(46 <= n < stop) * (i + 1)
            if r['Actif']:
                assert not r[guard + '_Vue']
                assert [r[guard + k] for k in ('_Xvu', '_Zvu')] == last
        if 17 <= r['B_Z'] <= 28:
            assert abs(r['B_X'] - 4) > 1, "Garde dans la barricade"
        route.append([[round(r[key + axis], 3) for axis in 'XZ'] for key in ('', 'A_', 'B_', 'C_')])
    assert rows[54]['A_Geste'] > .9 and rows[92]['C_Bas'] > .9
    assert rows[273]['Zoom'] == 1
    assert route[46][3] == route[188][3]
    offsets = [math.dist(x[0], last) for x in route[46:190]]
    print(f"288 états identiques • 144 en recherche • écart maximal {max(offsets):.2f} m")
    print("Déplacement en recherche •", [round(math.dist(a, b), 2)
                                         for a, b in zip(route[46][1:], route[188][1:])])
    frames = []
    for path in sorted(player.glob('sweep-???.png')):
        n = int(path.stem[-3:])
        frames.append([n, image(player, path.stem), image(patrol, path.stem)])
    assert len(frames) == 21
    return {'frames': frames, 'route': route}


PAGE = """<!doctype html>
<html lang="fr"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Perdre la trace · Ligne de brume</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#0d1619;color:#fff5de;font:16px/1.5 system-ui}
main{max-width:1450px;margin:auto;padding:clamp(10px,3vw,38px)}
header,nav,.controls,.key{display:flex;gap:12px;align-items:center;flex-wrap:wrap}
header{justify-content:space-between;border-bottom:1px solid #475452;padding-bottom:16px}
h1{font:clamp(30px,4vw,58px) Georgia;margin:8px 0}small,strong,output,figcaption{font:600 13px/1.6 monospace;letter-spacing:.08em}
strong,output{color:#ffd18a}section{display:grid;grid-template-columns:minmax(0,1fr) clamp(170px,17vw,255px);gap:16px;margin-top:16px}
.views{display:grid;grid-template-columns:1fr 1fr;gap:8px}figure{margin:0;background:#162427}
img{display:block;width:100%;aspect-ratio:16/9}figcaption{padding:8px 12px}
button{font:inherit;background:#1d2d31;color:inherit;padding:9px 14px;border:1px solid #465352;border-radius:4px;min-height:44px;cursor:pointer}
button[aria-pressed=true],button:hover{color:#0d1619;background:#ffd18a}nav{gap:6px;margin:16px 0}
input{flex:1;min-width:85px;height:40px;accent-color:#ffd18a}
p{max-width:70ch;color:#c9d3cf;margin:.7em 0}aside{display:flex;background:#162427;align-items:center}
svg{display:block;width:100%;max-height:660px}h2{margin:.6em 0 0;font-size:1.25rem}
.key{font-size:14px;gap:18px;color:#d3ded7}.key b{color:var(--c);font-size:20px}
@media(max-width:920px){.views{grid-template-columns:1fr}section{grid-template-columns:1fr 25%}aside{align-items:start}svg{position:sticky;top:10px}}
@media(max-width:620px){section{display:flex;flex-direction:column}svg{height:460px}button{padding:8px 10px}nav{gap:4px}.controls{gap:5px}}
</style><main>
<header><div><strong>LIGNE DE BRUME &nbsp; / &nbsp; 01 &nbsp; NORMANDIE</strong>
<h1>Perdre la trace</h1><small>ÉTUDE DE JEU &nbsp; • &nbsp; 0.33.0</small></div>
<output id="clock"></output></header>
<section><article>
<div class="views">
<figure><img id="player" alt="Vue tactile à la première personne"><figcaption>01 &nbsp; VUE DU JOUEUR</figcaption></figure>
<figure><img id="guard" alt="Caméra extérieure sur les gardes"><figcaption>02 &nbsp; CÔTÉ PATROUILLE</figcaption></figure></div>
<nav id="steps" aria-label="Temps forts"></nav>
<div class="controls"><button id="prev" aria-label="Vue précédente">←</button>
<input id="time" aria-label="Paire de vues" type="range" min="0" max="20" value="4">
<button id="next" aria-label="Vue suivante">→</button></div>
<h2 id="title" aria-live="polite"></h2><p id="note"></p>
<div class="key"><span style="--c:#74dfcc"><b>●</b> Joueur</span><span style="--c:#ffd18a"><b>A</b> Chef</span>
<span style="--c:#ff9975"><b>B</b> Flanc</span><span style="--c:#c2bcff"><b>C</b> Guet</span><span style="--c:#fff"><b>×</b> Dernière vue</span></div>
<p>Les deux prises suivent les mêmes gestes tactiles. Les 288 relevés de position et d’état coïncident. Le plan montre les trajets déjà parcourus, le camion et les quatre obstacles en acier. Il reste extérieur au jeu.</p>
<small>21 PAIRES DE CAPTURES &nbsp; / &nbsp; 24 I/S &nbsp; / &nbsp; 12 S</small>
</article><aside><svg viewBox="-15 -14 30 78" id="plan" role="img" aria-label="Trajectoires vues du dessus, en mètres"></svg></aside></section>
</main><script>
const {frames,route}=DATA;
const el=id=>document.getElementById(id);
const chapters=[
[12,"Approche","Le joueur court vers le clocher. Sa silhouette attire l’attention du premier garde."],
[43,"Contact","Le chef identifie le joueur et prévient le poste. Le camion est encore sur sa droite."],
[48,"Signal","Le camion coupe la vue. Le chef lève le bras. La croix reste au dernier endroit où le joueur a été aperçu."],
[70,"Guet","Le troisième homme reste au poste, se baisse et surveille les abords. Le joueur recule accroupi."],
[120,"Détour","Deux gardes avancent. Le second se décale vers la dernière direction observée et contourne les obstacles en acier."],
[192,"Retour","Après six secondes sans nouveau contact, les gardes regagnent le poste. Le joueur peut quitter son abri."],
[252,"Visée","Le joueur observe le retour des gardes à la lunette. Il a conservé toute sa vitalité et ses cinq cartouches."]];
const colors=['#74dfcc','#ffd18a','#ff9975','#c2bcff'];
const buttons=chapters.map(([frame,name])=>{
 const b=document.createElement('button');b.textContent=name;b.onclick=()=>show(frames.findIndex(f=>f[0]===frame));el('steps').appendChild(b);return b;
});
function plan(n){
 let s='<defs><pattern id="grid" width="5" height="5" patternUnits="userSpaceOnUse"><path d="M0 5V0H5" stroke="#43534e" fill="none" stroke-width=".12"/></pattern></defs><rect x="-15" y="-14" width="30" height="78" fill="url(#grid)"/>';
 s+='<g fill="#95a79c" font-size="1.6"><text x="-13" y="-10">↑ N</text><text x="-13" y="61">5 m</text><path d="M-13 62h5" stroke="#95a79c" stroke-width=".3"/><rect x="3.3" y="42" width="2" height="5"/><text x="6" y="45">camion</text></g>';
 for(let z=18;z<=27;z+=3)s+='<rect x="3.26" y="'+(z-1.06)+'" width="1.48" height="2.12" fill="#829089"/>';
 for(let i=0;i<4;i++){
  const [x,z]=route[n][i], color=colors[i], path=route.slice(0,n+1).map(p=>p[i].join(',')).join(' ');
  s+='<polyline fill="none" stroke="'+color+'" stroke-width=".38" points="'+path+'"/>';
  s+='<circle fill="'+color+'" cx="'+x+'" cy="'+z+'" r="1.38"/>';
  if(i)s+='<text x="'+x+'" y="'+(z+.59)+'" text-anchor="middle" font-size="1.7" font-weight="bold" fill="#0d1619">'+' ABC'[i]+'</text>';
 }
 if(n>=46){const [x,z]=route[45][0];s+='<path transform="translate('+x+' '+z+')" d="M-1 -1L1 1 M-1 1L1 -1" stroke="white" stroke-width=".34"/>'}
 el('plan').innerHTML=s;
}
function show(idx){
 idx=Math.max(0,Math.min(frames.length-1,idx));el('time').value=idx;
 const [n,a,b]=frames[idx];el('player').src=a;el('guard').src=b;
 const c=chapters.filter(ch=>ch[0]<=n).length-1;
 buttons.forEach((btn,i)=>btn.setAttribute('aria-pressed',i===c));
 el('title').textContent=chapters[c][1];el('note').textContent=chapters[c][2];
 el('clock').textContent='IMAGE '+String(n).padStart(3,'0')+'  /  '+(n/24).toFixed(2).replace('.',',')+' s';
 el('prev').disabled=idx===0;el('next').disabled=idx===frames.length-1;plan(n);
}
el('prev').onclick=()=>show(+el('time').value-1);el('next').onclick=()=>show(+el('time').value+1);
el('time').oninput=()=>show(+el('time').value);show(4);
</script></html>"""


if __name__ == '__main__':
    player, patrol, out = map(Path, sys.argv[1:])
    data = collect(player, patrol)
    out.write_text(PAGE.replace('DATA', json.dumps(data, separators=(',', ':'))), encoding='utf8')
