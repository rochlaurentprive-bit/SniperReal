"""Draw the left/right energy difference of the two isolated aircraft."""
from pathlib import Path
import sys

import numpy as np
from departures import RATE, LENGTH, decode


def chart(raw, output):
    data = decode(raw)[6*LENGTH:8*LENGTH].reshape(2, 70, RATE//10, 2)
    levels = 10*np.log10(np.mean(data**2, axis=2)+1.e-14)
    balance = levels[:, :, 1] - levels[:, :, 0]
    colors = ["#f7bd76", "#8bdec8"]
    x = lambda k: 112 + 15.4*k
    y = lambda a: 247 - 11*a
    art = ['''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1080 448" role="img">
<title>Deux hélices dans le ciel de Bayeux</title>
<desc>Écart de niveau entre les canaux droit et gauche, en décibels. Deux moteurs arrivent par la droite puis repartent à gauche avec six dixièmes de seconde de décalage.</desc>
<rect width="1080" height="448" rx="12" fill="#111b1e"/>
<g font-family="DejaVu Sans,sans-serif" fill="#f1efe6">
<text x="36" y="37" font-size="14" fill="#eab77b" letter-spacing="2">LIGNE DE BRUME  /  PRISE STÉRÉO     01</text>
<text x="34" y="84" font-family="DejaVu Serif,serif" font-size="36">Le passage de la formation</text>
<text x="36" y="395" font-size="15" fill="#c4d1ce">Écart entre les canaux droit et gauche en dB · Caméra fixe à Bayeux</text>
<text x="36" y="420" font-size="14" fill="#a3b8b6">Mesures sur les deux prises du jeu par tranches de 100 ms. Seules les tranches au-dessus de −46 dBFS figurent ici.</text>''']
    for j, name in enumerate(["Avion de tête", "Ailier"]):
        left = 720+199*j
        art.append(f'<circle cx="{left}" cy="70" r="6" fill="{colors[j]}"/>')
        art.append(f'<text x="{left+15}" y="76" font-size="17">{name}</text>')
    for k in range(7):
        art.append(f'<path d="M{x(10*k)} 132 V346" stroke="#304044"/>')
        art.append(f'<text x="{x(10*k)}" y="365" font-size="14" text-anchor="middle">{k} s</text>')
    for db, label in [(8, "Droite"), (0, "Centre"), (-8, "Gauche")]:
        art.append(f'<path d="M112 {y(db)} H1036" stroke="#46575a"/>')
        art.append(f'<text x="88" y="{y(db)+6}" text-anchor="end" font-size="15">{label}</text>')
    for j, (db, color) in enumerate(zip(balance, colors)):
        active = np.flatnonzero(levels[j].max(axis=1)>-46)
        assert active[-1] <= 60 and np.all(np.diff(active) == 1)
        curve = " ".join(f"{x(i)},{y(db[i]):.1f}" for i in active)
        turn = next(i for i in active if db[i]<0)
        assert turn == [21, 27][j]
        art.append(f'<polyline points="{curve}" fill="none" stroke="{color}" stroke-width="4" stroke-linejoin="round" stroke-linecap="round"/>')
        art.append(f'<circle cx="{x(turn)}" cy="{y(db[turn]):.1f}" r="6" stroke="#111b1e" stroke-width="2" fill="{color}"/>')
        top = 300 if j == 0 else 200
        art.append(f'<text x="{x(turn)}" y="{top}" font-size="17" text-anchor="middle" fill="{color}">{turn//10},{turn%10} s</text>')
    art.append('</g></svg>')
    output.write_text("\n".join(art)+"\n", encoding="utf8")


if __name__ == "__main__":
    chart(*map(Path, sys.argv[1:]))
