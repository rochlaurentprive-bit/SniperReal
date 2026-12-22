"""Compare two local Mesa renders and assemble a self-contained contact sheet."""
from pathlib import Path
import sys

import numpy as np
from landscape_report import image, pixels

REGIONS = ("Normandie", "Provence", "Vosges", "Ardennes", "Rhénanie")
POSES = {"centre": "Au centre", "mur": "Contre le mur", "libre": "Debout", "bas": "Accroupi"}


def build(desktop, mobile_api, destination):
    controls, rules, sections, delta = [], [], [], []
    for key, label in POSES.items():
        checked = " checked" if key == "libre" else ""
        controls.append(f'<input id="{key}" type="radio" name="pose"{checked}><label for="{key}">{label}</label>')
        rules.append(f'body:has(#{key}:checked) .{key}{{display:block}}')
    for z, region in enumerate(REGIONS):
        hand = "Gaucher" if z % 2 else "Droitier"
        direction = "gauche" if z % 2 else "droite"
        views = []
        for key, label in POSES.items():
            name = f"front-{z}-{key}"
            a, b = pixels(desktop, name), pixels(mobile_api, name)
            assert a.shape == b.shape == (720, 1280, 3)
            err = np.abs(a - b)
            delta.append(err.mean())
            assert delta[-1] < 2 and (err > 25).mean() < .01, name
            views.append(f'<img class="{key}" alt="{region} · {label}" src="{image(mobile_api, name)}">')
        assert len(set(s.split('src=')[-1] for s in views)) == 4
        sections.append(f'<figure><figcaption><b>{z*5+1:02}　{region}</b> {hand} · Vue libre à {direction}</figcaption>'
                        + ''.join(views) + '</figure>')
    page = """<!doctype html><html lang="fr"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Les cinq fronts · Ligne de brume</title>
<style>
body{background:#101719;color:#ede4cf;font:16px/1.5 system-ui;margin:auto;padding:3vw;max-width:1450px}
h1{font:2.4rem Georgia,serif;margin:.35em 0}small,b{color:#f0c47f;letter-spacing:.07em}
nav{position:sticky;top:0;background:#101719;display:flex;flex-wrap:wrap;gap:6px;padding:.7em 0}
input{position:absolute;opacity:0}label{cursor:pointer;padding:.7em 1em;background:#273133;border-radius:4px}
input:checked+label{color:#181c19;background:#f0c47f}input:focus-visible+label{outline:3px solid #fff}
main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,490px),1fr));gap:1.3em}
figure{margin:0}figcaption{font-size:.88rem;color:#b9c5be;padding:.6em 0}b{display:inline-block;margin-right:1em}
img{width:100%;display:none;aspect-ratio:16/9}footer{margin:1.7em 0;color:#b9c5be}
@media(max-width:600px){label{font-size:.86em;padding:.85em .4em;flex:1;text-align:center}}
@supports not selector(body:has(input)){nav{display:none}img{display:block;margin-bottom:1em}}
@rules
</style><body><small>LIGNE DE BRUME　 /　 0.43.0</small>
<h1>À couvert sur les cinq fronts</h1>
Choisissez une posture pour changer les cinq vues ensemble. Les pieds restent au même endroit.
Le mur limite le mouvement à environ 25 cm. Du côté libre, le regard se décale de 43 cm debout et de 32 cm accroupi.
<nav aria-label="Posture">@controls</nav><main>@sections</main>
<footer>20 captures de jeu · OpenGL ES 3.0 sous Linux · Placement initial et appuis simulés.
Les prises se suivent dans le temps. Les patrouilles et le décor continuent à évoluer.
Écart moyen par composante avec OpenGL de bureau, au plus @error sur 255 parmi ces 20 comparaisons.</footer></body></html>"""
    bound = f"{np.ceil(max(delta)*100)/100:.2f}".replace(".", ",")
    page = page.replace("@rules", "".join(rules)).replace("@controls", "".join(controls))
    page = page.replace("@sections", "".join(sections)).replace("@error", bound)
    assert page.count("data:image/jpeg;base64,") == 20 and page.count(" checked") == 1
    destination.write_text(page, encoding="utf8")
    print(f"20 paires OpenGL et ES 3.0 · écart moyen maximal ≤ {bound}/255")


if __name__ == "__main__":
    build(*map(Path, sys.argv[1:]))
