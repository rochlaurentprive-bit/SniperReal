"""Compare the same 20 views, including the exact walkable grid and collision hash."""
import csv
from pathlib import Path
import sys

import numpy as np
from PIL import Image


def read(folder):
    with (folder / "Vues.csv").open(encoding="utf-8") as stream:
        rows = list(csv.reader(stream))[1:]
    if len(rows) != 20 or len({tuple(row[:3]) for row in rows}) != 20:
        raise ValueError(f"Vues manquantes ou en double dans {folder}")
    return rows


def pixels(folder, name):
    with Image.open(folder / name) as im:
        if im.size != (1280, 720):
            raise ValueError(f"Taille de {name}")
        return np.asarray(im.convert("RGB"), dtype=np.int16)


def compare(old, new, report):
    output = []
    for i, (a, b) in enumerate(zip(read(old), read(new))):
        if a[:3] != b[:3] or a[5:] != b[5:] or int(a[1]) != i % 4:
            raise ValueError(f"Le sol, les obstacles ou la vue ont changé en {a[:3]}")
        calls, prim = map(int, a[3:5])
        now, count = map(int, b[3:5])
        name = f"{i//4}-{i%4}.png"
        delta = np.abs(pixels(new, name) - pixels(old, name))
        changed = (delta[:440].max(axis=2) > 10).mean() * 100
        if changed < .1 or now - calls > 4 or count - prim > 7000:
            raise ValueError(f"Vérifier {name}, {changed:.2f} %, {now-calls} appels et {count-prim} primitives")
        output.append([*a[:3], calls, now, prim, count, f"{changed:.2f}", *a[5:]])
    with report.open("w", encoding="utf-8", newline="") as out:
        writer = csv.writer(out, lineterminator="\n")
        writer.writerow(["Front", "Vue", "Éco", "Appels avant", "Appels après",
                         "Primitives avant", "Primitives après", "Variation visuelle (%)",
                         "Empreinte obstacles", "Empreinte sol"])
        writer.writerows(output)
    for view in range(4):
        subset = np.asarray([row[3:7] for row in output[view::4]])
        calls, now, prim, count = subset.sum(axis=0)
        print(f"Vue {view} • appels {calls/5:.1f} → {now/5:.1f} • "
              f"primitives {prim/5:.1f} → {count/5:.1f} ({100*(count/prim-1):+.2f} %)")
    print("20 vues, empreintes identiques du sol et des obstacles.")


if __name__ == "__main__":
    compare(*map(Path, sys.argv[1:]))
