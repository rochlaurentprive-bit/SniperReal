"""Build a self-contained French operations index from the shipped campaign data."""
import argparse
import base64
import csv
import json
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("output", nargs="?", type=Path, default=Path("build/Carnet.html"))
parser.add_argument("--prints", type=Path, help="Output directory from check_album.gd")
parser.add_argument("--fronts", type=Path, help="Directory containing the five regional PNGs")
parser.add_argument("--post", type=Path, help="Directory containing all 25 post_stills captures")
args = parser.parse_args()
root = Path(__file__).resolve().parents[1]
source = (root / "campaign.gd").read_text() + (root / "service_record.gd").read_text()
source += (root / "archive.gd").read_text() + (root / "epilogue.gd").read_text()
data = {}
for name in ["REGIONS", "DATES", "NAMES", "ORDERS", "ROUTES", "BRIEF", "TASKS", "FRAMES", "HINTS", "TITLES", "NEWS"]:
    value = source.split("const " + name + " = ", 1)[1]
    data[name] = json.JSONDecoder().raw_decode(value)[0]
data["MAPS"] = [base64.b64encode((root / f"art/charts/{z}.jpg").read_bytes()).decode() for z in range(5)]
data["TRAILS"] = json.loads((root / "docs/chemins-0.44.0.json").read_text())
data["WALKS"] = []
for style in ["course", "discret"]:
    with (root / ("docs/course-0.42.0.csv" if style == "course" else "docs/discret-0.44.0.csv")).open(encoding="utf-8") as trials:
        rows = list(csv.DictReader(trials))
    assert len(rows) == 50
    assert all(int(r["Mission"]) == n//2+1 and int(r["Départ bis"]) == n%2 for n,r in enumerate(rows))
    data["WALKS"].append(rows)
data["FRONTS"] = []
if args.fronts:
    from io import BytesIO
    from PIL import Image

    for region in data["REGIONS"]:
        with Image.open(args.fronts / (region.replace("é", "e") + ".png")) as image:
            assert image.size == (1280, 720)
            buf = BytesIO()
            image.convert("RGB").save(buf, format="JPEG", quality=87)
            data["FRONTS"].append(base64.b64encode(buf.getvalue()).decode())
data["POSTS"] = []
if args.post:
    from io import BytesIO
    from PIL import Image

    for n in range(1, 26):
        with Image.open(args.post / f"pli-{n:02}-323.png") as image:
            assert image.size == (1280, 720)
            buf = BytesIO()
            image.convert("RGB").save(buf, format="JPEG", quality=86)
            data["POSTS"].append(base64.b64encode(buf.getvalue()).decode())
data["PRINTS"] = []
if args.prints:
    for index in range(1, 26):
        buf = (args.prints / f"test-{index:02}.jpg").read_bytes()
        if not buf.startswith(b"\xff\xd8") or not buf.endswith(b"\xff\xd9"):
            raise ValueError(f"Tirage invalide pour la mission {index}")
        data["PRINTS"].append(base64.b64encode(buf).decode())
data["AGENTS"] = json.JSONDecoder().raw_decode((root / "courier.gd").read_text().split("const NAMES = ", 1)[1])[0]
data["SIGNALS"] = [base64.b64encode((root / f"docs/signal-{i}.jpg").read_bytes()).decode()
                   for i in range(5)]
escort = [
    ("marcel", "Retrouver l’agent", "Marcel en Normandie avec son écharpe rouge",
     "Depuis le départ, cherchez le béret et l’écharpe rouge ou repérez le L sur la carte. À moins de huit mètres et sans obstacle, touchez Guider ou appuyez sur ↓ à la manette ou E au clavier."),
    ("andre", "Avancer ensemble", "André répond à un ordre en Provence",
     "Halte fait accroupir l’agent sur place. Ses pas peuvent attirer une patrouille. Appuyez sur Suivre pour le rappeler. Au repli, attendez qu’il soit à moins de sept mètres du point de sortie, en vue directe de ce point. Halte permet de partir seul."),
]
art = base64.b64encode((root / "docs/largage.jpg").read_bytes()).decode()
guide = [
    ("liaison", "Lever les yeux", "Deux avions au-dessus du clocher",
     "En Normandie, repérez les avions en vue libre. À la manette, tournez avec le stick droit et attendez que l’un des avions s’éloigne avant de maintenir LT."),
    ("transmission", "Suivre le vol", "Confirmation turquoise à la lunette",
     "Gardez le fuselage près du centre de la lunette pendant une demi-seconde, sans tirer. Le message turquoise indique combien de gardes le pilote a signalés."),
    ("releve", "Lire la carte", "Relevé du poste D4 et direction des trois gardes",
     "Touchez Carte ou appuyez sur ↑, puis zoomez avec + ou RB. Les éventails montrent la direction du regard lors du message. Les positions restent fixes et disparaissent après 40 secondes de jeu."),
]
withdrawal = [
    ("alerte-route", "Rompre le contact", "Le joueur repéré au bord de la route",
     "Sur la route du clocher, le camion donne un abri. Dès que Repéré apparaît, glissez-vous derrière le capot. À la manette, le stick gauche permet de se décaler sans perdre de vue la route."),
    ("ordre-patrouille", "Lire le signal", "Vue extérieure du chef de poste, bras levé",
     "La vue extérieure montre le chef de poste au moment où il perd le contact. Il indique la dernière position observée. Un garde peut se décaler sur le côté et un autre se mettre en guet."),
    ("abri-camion", "Changer de position", "Le joueur accroupi à couvert derrière le camion",
     "Touchez Bas ou appuyez sur B pour vous accroupir. Reculez doucement en gardant le camion entre les gardes et vous. La barre Ratissage indique le temps restant. Vérifiez la route avant de repartir."),
]


def illustrations(items):
    steps = []
    for number, (filename, name, alt, text) in enumerate(items, 1):
        image = base64.b64encode((root / f"docs/{filename}.jpg").read_bytes()).decode()
        steps.append(f'<section><b>0{number}　{name}</b><p>{text}</p>'
                     f'<img loading="lazy" width="1280" height="720" alt="{alt}" '
                     f'src="data:image/jpeg;base64,{image}"></section>')
    return "".join(steps)


html = """<!doctype html><html lang="fr">
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Ligne de brume · Carnet des opérations</title>
<style>
*{box-sizing:border-box}body{margin:auto;background:#101819;color:#faf5e8;max-width:1100px;font:16px/1.5 system-ui;padding:3vw}
header{background:linear-gradient(90deg,#101819fa 0%,#101819c7 30%,#10181933 65%),var(--cover,url(data:image/jpeg;base64,ARTWORK)) 40% 39%/cover;padding:42px 22px;min-height:210px;display:grid;align-content:center}
small,b{font:600 14px monospace;color:#edc381;letter-spacing:1.2px}
h1,h2{margin:7px 0 0;line-height:1.1;letter-spacing:-.04em}h1{font-size:clamp(28px,4vw,46px);max-width:330px}h2{font-size:32px}
nav{display:flex;gap:6px;margin:12px 0;flex-wrap:wrap}button{color:inherit;font:600 16px system-ui;background:#1d2a2c;border:1px solid #445352;min-height:48px;padding:10px 14px;cursor:pointer}
nav button{flex:1}button[aria-pressed=true]{background:#efc889;color:#131d20;border-color:#efc889}button:hover,button:focus-visible{outline:2px solid #e4bb76;outline-offset:-3px}
main{display:grid;grid-template-columns: minmax(275px,34%) 1fr;gap:18px}aside{display:flex;gap:6px;flex-direction:column}
aside button{text-align:left;min-height:66px}aside span{font:16px monospace;margin-right:14px;opacity:.75}
article{padding:22px;background:#192326;border-top:3px solid #eac487}p{color:#cfdbd9;margin:14px 0}
ol{padding:0;list-style:none;counter-reset:step}li{padding:9px 0;border-top:1px solid #ffffff26;counter-increment:step}
li:before{content:counter(step,decimal-leading-zero);margin-right:12px;color:#efc889;font:14px monospace}
em{font-style:normal;display:block;margin-left:28px;color:#afc8ca;font-size:14px}
details{margin-top:18px;padding:13px 18px;background:#10191c;border-left:2px solid #eac487}
em+b{display:block;margin-top:18px}
section{margin:20px auto}
section img{width:100%;height:auto;display:block}
summary{cursor:pointer;color:#efc889;font-weight:600}
figure{margin:16px auto 0;max-width:480px}
figure img{display:block;width:100%;height:auto;border:9px solid #e8deca}
figcaption{font-size:14px;color:#bbcdca;margin:14px 0}
footer{font-size:14px;color:#bbc8c2;margin-top:24px}
@media(max-width:700px){main{display:block}header{padding:20px 8px;min-height:165px}aside{display:grid;grid-template-columns:repeat(5,1fr);margin-bottom:12px}aside button{min-height:46px;text-align:center}aside span{margin:0}aside strong{display:none}button{padding:8px 10px;font-size:14px}article{padding:16px}}
#runs{width:100%;border-collapse:collapse;font-size:clamp(12px,2.2vw,15px);font-variant-numeric:tabular-nums}
#runs th,#runs td{padding:9px 2px;text-align:right;border-bottom:1px solid #ffffff22}
#runs th:first-child,#runs td:first-child{text-align:left}#runs th{color:#f2d29a}
#runs caption{text-align:left;color:#c5ebe3;font-weight:600}
#lab{font-size:14px;color:#abc1c3}#sheet{display:block;width:100%;max-width:420px;margin:16px auto;background:#d0ba91}
#paths{display:flex;flex-wrap:wrap;gap:6px;margin:12px 0}#paths button{flex:1}
#mapnote{font-size:.93em;color:#b7d9d2}#postal{border-color:#94d5c5}
</style>
<header><small>LIGNE DE BRUME　/　1944–45</small><h1>Carnet des opérations</h1></header>
<nav aria-label="Régions"></nav>
<main><aside aria-label="Missions"></aside>
<article aria-live="polite"><small id="date"></small><h2></h2><p id="brief"></p><ol></ol><b>DISTINCTIONS FACULTATIVES</b><p id="bonus"></p><b>RELEVÉ AÉRIEN FACULTATIF</b><p id="recon"></p><em>Suivez le même avion au centre de la lunette pendant une demi-seconde. Le dernier message indique pendant 40 secondes la position et l’orientation des gardes au moment du survol. Ouvrez la carte pour les consulter. Un autre passage permet de les actualiser.</em><b>ALBUM DE RECONNAISSANCE</b><p id="photo"></p><em>Cadrez à la lunette, à plus de 4 m. Lorsque les coins dorés apparaissent, utilisez Photo, A sur la manette ou P au clavier. Ouvrez l’album en pause ou depuis le menu.</em><p>Quand les avions passent, attendez que le témoin « Tir assourdi » apparaisse. Les gardes proches peuvent toujours vous entendre.</p>
<details hidden><summary>Voir un exemple de cadrage</summary>
<figure><img alt="" width="480" height="360"><figcaption>Vue de test du moteur avec une caméra placée pour vérifier ce sujet. Le tirage dans le jeu dépend de votre position et du moment choisi.</figcaption></figure>
</details>
<details id="postal" open><summary id="dispatch">Le réseau des pigeons</summary>
<p id="award"></p>
<div id="paths" role="group" aria-label="Itinéraire vers le panier">
<button id="regular">Départ initial</button><button id="flank">Départ bis</button></div>
<svg id="sheet" viewBox="0 0 390 390" role="img" aria-labelledby="mapnote">
<image id="base" width="390" height="390" x="-195" y="-195"/>
<g fill="none" stroke-linecap="round" stroke-linejoin="round">
<path id="border" stroke="#183339" stroke-width="1.35"/>
<path id="trail" stroke="#8af1de" stroke-width=".59"/></g>
<g id="start"><circle r="2.5" fill="#122933" stroke="#fff6d9" stroke-width=".4"/>
<path d="M0 -1.6 L1.4 1.1 L0 .5 L-1.4 1.1 Z" fill="#fff6d9"/></g>
<g id="bird"><circle r="2.6" fill="#0b4850" stroke="#a1f2dd" stroke-width=".4"/>
<path d="M-1.8 -.8 L0 1 L1.8 -.8 M-1.3 -1.5 L0 -.3 L1.3 -1.5" stroke="#a1f2dd" stroke-width=".46" fill="none"/></g>
</svg>
<p id="mapnote"></p>
<table id="runs"><caption>Deux essais sur ce trajet</caption>
<thead><tr><th>Allure</th><th>Durée</th><th>Détecté</th><th>Envoi</th></tr></thead>
<tbody><tr><td>Course</td><td id="time0"></td><td id="risk0"></td><td id="sent0"></td></tr>
<tr><td>Accroupi</td><td id="time1"></td><td id="risk1"></td><td id="sent1"></td></tr></tbody></table>
<p id="lab">Un essai par allure dans le moteur, à la manette simulée, sans tir. La course s’arrête à 4 m du panier pour finir en marchant. La durée inclut l’envoi ou s’arrête à l’échec. Les déplacements des gardes peuvent changer le résultat.</p>
<p>Près du panier, baissez la lunette, accroupissez-vous et regardez le pigeon sans bouger pendant 1,25 s. Terminez la mission pour transmettre le message.</p>
<p id="access"></p></details>
<details id="mailbag" hidden><summary id="folded">Consulter la dépêche</summary>
<section><img width="1280" height="720" id="letter" alt=""></section>
<p>Après une victoire avec un envoi, ouvrez <b>Dépêches</b> dans la campagne avec le bouton tactile, L3 ou R. Feuilletez les plis avec les flèches. Choisissez <b>Départ bis</b> pour entrer directement en mission.</p>
<p>Le carnet présente les 25 dépêches capturées en fin de mission dans une partie de test. En jeu, seuls les plis reçus sont disponibles.</p>
<button id="follow"></button></details>
<details id="play"><summary>Jouer sur Android · manette et tactile</summary>
<p>Associez la manette dans Android avant le lancement. La croix directionnelle choisit la mission et A confirme. En sélection, X ouvre les réglages des commandes.</p>
<p><b>Se déplacer</b><br>Utilisez les deux sticks ou glissez un doigt de chaque côté de l’écran. B ou Bas permet de s’accroupir. Pour vous pencher, appuyez sur ← ou → ou touchez une silhouette près du joystick.</p>
<p><b>Observer</b><br>Maintenez LT ou touchez Visée. Glissez sur Zoom de bas en haut pour passer progressivement de ×6 à ×10. À la manette, maintenez R3 et inclinez le stick droit vers le haut ou le bas. Relâchez le stick au centre avant de reprendre la visée. Une pression sur Y ou Zoom bascule directement entre ×6 et ×10. A ou Photo déclenche l’obturateur. Pour ouvrir la carte, appuyez sur ↑ ou touchez Carte.</p>
<p><b>Tirer</b><br>Maintenez LB ou Souffle pour stabiliser la vue. Pressez RT ou Tir, puis relâchez. Avec cinq cartouches, appuyez sur X ou Boussole hors visée pour lire le cap. Le triangle orange suit le repère personnel ou, à défaut, l’objectif. Appuyez de nouveau pour ranger la boussole. Avec moins de cinq cartouches, X ou Recharger lance la recharge. Appuyez de nouveau pour fermer la culasse après la cartouche en cours.</p>
<p><b>Se dissimuler</b><br>Sur la carte, zoomez avec RB ou +. Les épis verts signalent les hautes herbes. Accroupissez-vous au centre et relâchez le stick jusqu’à l’apparition de DISSIMULÉ. Un garde peut vous voir de près ou suivre votre entrée s’il vous a déjà repéré. Après un tir, attendez trois secondes avant de vous dissimuler de nouveau.</p>
<p><b>Pigeons voyageurs.</b> Sur la carte, repérez les deux ailes turquoise. Accroupissez-vous devant le panier et regardez-le sans bouger, lunette baissée, pendant 1,25 s. Terminez la mission pour ouvrir un second départ dans la mission suivante du même front. La cinquième ouvre un passage pour rejouer la première. Au briefing, touchez le départ ou pressez R3 ou F pour changer de côté.</p>
<p>Les arbres servent de repères visuels. Cherchez un mur ou une caisse pour vous mettre à couvert.</p>
<section id="panorama" hidden><b id="place"></b><img id="sector" width="1280" height="720" alt=""></section></details>
<details id="escort"><summary id="person"></summary>
<p>Escorte facultative. Ramenez l’agent pour commencer les prochaines missions de ce front avec quatre galets au lieu de trois.</p>ESCORT_STEPS</details>
<details id="search"><summary>Échapper à une patrouille · Mission 01</summary>SWEEP_STEPS</details>
<details id="guide"><summary>Liaison air-sol en trois images · Mission 01</summary>RECON_STEPS</details>
<details id="return"><summary>Révéler le message de fin de mission</summary><p id="news"></p>
<section id="ending"><img loading="lazy" id="beacon" width="1280" height="720" alt="">
<p>Si vous ramenez l’agent, son signal précède le survol. Au bilan, touchez Revoir ou appuyez sur Y à la manette pour revoir la scène. La progression reste enregistrée.</p></section></details></article></main>
<footer>25 missions · 25 pigeons · 5 agents · 50 distinctions · 25 relevés · 25 clichés · Version 0.49.0<br>Ce carnet hors ligne présente les objectifs du jeu. Les records et distinctions de chaque joueur restent sur son appareil.</footer>
<script>
const {POSTS,MAPS,TRAILS,WALKS,FRONTS,SIGNALS,AGENTS,REGIONS,DATES,NAMES,ORDERS,ROUTES,BRIEF,TASKS,FRAMES,HINTS,TITLES,PRINTS,NEWS}=DATASET;
const one=q=>document.querySelector(q),pad=n=>String(n).padStart(2,'0');
const hint={A:"Attendre l’atterrissage puis s’approcher de la caisse pour porter la réserve à 35.",H:"Rester 3,4 secondes près du récepteur à bande jaune, sans obstacle entre lui et vous.",X:"Rester 4 secondes au point de repli sans soupçon ni contact visuel.",V:"Maintenir le poste dans la lunette pendant 1,3 seconde."};
let selected=0;
function showPath(which){
 const z=Math.floor(selected/5), start=z*5;
 const cells=TRAILS[selected][which], last=cells.at(-1);
 const span=Math.max(40,...[0,1].map(k=>{
  const coords=cells.map(p=>p[k]);
  return Math.max(...coords)-Math.min(...coords)+18
 }));
 const offsets=[0,1].map(k=>{
  const coords=cells.map(p=>p[k]);
  return Math.min(195-span,Math.max(-195,(Math.max(...coords)+Math.min(...coords)-span)/2))
 });
 one('#sheet').setAttribute('viewBox',[...offsets,span,span].join(' '));
 one('#base').setAttribute('href','data:image/jpeg;base64,'+MAPS[z]);
 const d='M'+cells.map(p=>p.join(' ')).join(' L');
 for(const line of ['#trail','#border']) one(line).setAttribute('d',d);
 for(const [id,point] of [['#start',cells[0]],['#bird',last]]){
  one(id).setAttribute('transform','translate('+point.join(' ')+') scale('+span/57+')');
 }
 one('#regular').setAttribute('aria-pressed',String(which===0));
 one('#flank').setAttribute('aria-pressed',String(which===1));
 WALKS.forEach((rows,n)=>{
  const sample=rows[2*selected+which];
  one('#time'+n).textContent=Number(sample.Secondes).toFixed(1).replace('.',',')+' s';
  one('#risk'+n).textContent=Number(sample.Contacts)?'Oui':'Non';
  one('#sent'+n).textContent=Number(sample.Envoi)?'Réussi':'Échec';
 });
 const metres=cells.slice(1).reduce((sum,p,j)=>sum+Math.hypot(p[0]-cells[j][0],p[1]-cells[j][1]),0);
 one('#mapnote').textContent='Nord en haut. De la flèche aux ailes, environ '+Math.round(metres)+' m par le tracé turquoise. Le trajet tient compte des obstacles fixes. Surveillez les patrouilles.';
 one('#access').textContent=which?'Pour utiliser ce départ, terminez la mission '+pad(start+(selected+4)%5+1)+' avec son message, puis sélectionnez Départ bis au briefing avec R3, F ou le bouton tactile.':'Le départ initial est accessible dès la première partie.';
 if (WALKS[1][2*selected+which].Envoi==="0") one("#access").textContent+=" Dans cet essai, le joueur accroupi a été intercepté. Essayez le départ initial ou contournez la patrouille.";
 one('#award').textContent='Le pigeon de cette mission ouvre un autre départ pour la mission '+pad(start+(selected+1)%5+1)+' · '+NAMES[start+(selected+1)%5]+'.';
 one('#dispatch').textContent='Poste '+pad(selected+1)+' · Trouver le pigeon';
}
one('#regular').onclick=()=>showPath(0);
one('#flank').onclick=()=>showPath(1);
function render(i){
 const z=Math.floor(i/5);selected=i;showPath(0);
 if(POSTS.length){
  const dest=z*5+(i+1)%5;
  one('#mailbag').hidden=false;
  one('#folded').textContent='Dépêche '+pad(i+1)+' · '+REGIONS[z];
  one('#letter').src='data:image/jpeg;base64,'+POSTS[i];
  one('#letter').alt='Passage ouvert vers '+NAMES[dest];
  one('#follow').textContent='Voir le départ bis de la mission '+pad(dest+1)+' · '+NAMES[dest];
  one('#follow').onclick=()=>{
   render(dest);showPath(1);
   one('#postal').open=true;one('#postal').scrollIntoView?.();
  };
 }
 if(FRONTS.length){
  const url='data:image/jpeg;base64,'+FRONTS[z];
  one('header').style.setProperty('--cover','url('+url+')');
  one('#panorama').hidden=false;
  one('#place').textContent=REGIONS[z]+' · Mission '+pad(z*5+1);
  one('#sector').src=url;one('#sector').alt='Vue de jeu · '+REGIONS[z];
 }
 one('#date').textContent=REGIONS[z].toUpperCase()+'　/　'+DATES[z];
 one('h2').textContent=pad(i+1)+'　'+NAMES[i];one('#brief').textContent=BRIEF[i];
 one('ol').replaceChildren(...ROUTES[i].split(' ').map(code=>{
 const li=document.createElement('li');li.textContent=ORDERS[code[0]];
 if(hint[code[0]]){let e=document.createElement('em');e.textContent=hint[code[0]];li.append(e)}return li}));
 const sites=new Set(ROUTES[i].split(' ').map(step=>step[1]));
 one('#recon').textContent=(sites.size===2?'Deux postes. Faites un relevé avant de changer de secteur, puis un autre au passage suivant.':'Un poste. Obtenez un relevé au cours de la mission.')+' Terminez la mission pour le valider.';
 one('#escort').hidden=i%5!==1;
 one('#escort').open=false;
 one('#person').textContent='Raccompagner '+AGENTS[z]+' au point de repli';
 one('#return').open=false;
 one('#news').textContent=NEWS[i];
 one('#ending').hidden=i%5!==1;
 if(i%5===1){
  one('#beacon').src='data:image/jpeg;base64,'+SIGNALS[z];
  one('#beacon').alt=AGENTS[z]+' donne le signal · '+REGIONS[z];
 }
 const [task,value]=TASKS[i];
 const [kind,name]=FRAMES[i];
 if(PRINTS.length){
   const details=one('details'),print=one('figure img');
   details.hidden=false;details.open=false;
   print.src='data:image/jpeg;base64,'+PRINTS[i];
   print.alt='Mission '+pad(i+1)+' · '+TITLES[kind];
 }
 one('#photo').textContent=name+'　/　'+TITLES[kind]+'. '+HINTS[kind];
 one('#bonus').textContent='Aucune blessure　·　'+({shots:value===1?'Un seul tir maximum':value+' tirs maximum',quiet:'Aucune détection',hits:'Aucun tir manqué',time:'Finir en '+pad(Math.floor(value/60))+':'+pad(value%60)+' ou moins'})[task];
 document.querySelectorAll('nav button').forEach((el,j)=>el.setAttribute('aria-pressed',String(j===z)));
 document.querySelectorAll('aside button').forEach((el,j)=>{let id=z*5+j;
 el.setAttribute('aria-pressed',String(i===id));el.setAttribute('aria-label',pad(id+1)+' '+NAMES[id]);
 el.firstChild.textContent=pad(id+1);el.lastChild.textContent=NAMES[id]});
}
REGIONS.forEach((r,z)=>{
 const front=document.createElement('button');front.textContent=r;front.onclick=()=>render(z*5);one('nav').append(front);
 const mission=document.createElement('button');mission.append(document.createElement('span'),document.createElement('strong'));
 mission.onclick=()=>render(Math.floor(selected/5)*5+z);one('aside').append(mission)
});render(selected);
</script></html>"""
out = args.output
out.parent.mkdir(parents=True, exist_ok=True)
out.write_text(html.replace("ESCORT_STEPS", illustrations(escort)).replace("RECON_STEPS", illustrations(guide)).replace("SWEEP_STEPS", illustrations(withdrawal)).replace("ARTWORK", art).replace("DATASET", json.dumps(data, ensure_ascii=False)))
