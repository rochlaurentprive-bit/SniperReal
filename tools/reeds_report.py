"""Build a self-contained atlas from the map, actual takes and engine traces."""
from pathlib import Path
import base64
import csv
import io
import json
import sys

import numpy as np
from PIL import Image

from check_reeds_films import compare, read


def image(path):
    with Image.open(path) as source:
        assert source.size == (1280, 720)
        buf = io.BytesIO()
        source.convert("RGB").save(buf, format="JPEG", quality=88)
    return "data:image/jpeg;base64," + base64.b64encode(buf.getvalue()).decode()


def atlas(captures, es):
    assert (captures / "beds.csv").read_bytes() == (es / "beds.csv").read_bytes()
    with (captures / "beds.csv").open(encoding="utf8") as f:
        rows = list(csv.DictReader(f))
    assert len(rows) == 100 and len({(r["Région"], r["Poste"], r["Îlot"]) for r in rows}) == 100
    zones = list(dict.fromkeys(r["Région"] for r in rows))
    assert len(zones) == 5
    data = []
    errors = []
    for z, name in enumerate(zones):
        views = []
        for key in ("normal-approche", "normal-abri", "normal-carte", "eco-approche", "eco-abri"):
            file = f"{z}-{key}.png"
            views.append(image(captures / file))
            x, y = [np.asarray(Image.open(d / file).convert("RGB"), dtype=np.int16) for d in (captures, es)]
            gap = np.abs(x-y)
            errors.append((float(gap.mean()), float((gap.max(axis=2) > 32).mean())))
            print(file, *(round(e, 6) for e in errors[-1]))
        local = [r for r in rows if r["Région"] == name]
        assert len(local) == 20
        data.append(dict(name=name, views=views, distances=[int(r["Distance guidée (m)"]) for r in local[:4]]))
    mean, ratio = np.max(errors, axis=0)
    assert mean < 1. and ratio < .01
    print(f"25 paires GL et ES • écart moyen maximal {mean:.4f}/255 • pixels au-delà de 32 au maximum {ratio*100:.4f} %")
    return data


def build(captures, es, records, output):
    zones = atlas(captures, es)
    runs = []
    for mode in ["pad", "touch"]:
        folder = records / mode
        baseline = records / ("old-" + mode)
        pad, first, last = compare(folder, baseline)
        assert pad == (mode == "pad")
        new, old = read(folder), read(baseline)
        frames = []
        for n in (22, 73, 91, 115, 129, 149, 172, 181, 196, 203, 212, 228):
            row = new[n]
            status = ["Patrouille", "Soupçon", "Repéré", "Recherche", "Retour"]
            frames.append(dict(n=n, photo=image(folder / f"abri-{n:03d}.png"),
                               now=status[int(row["État"])], old=status[int(old[n]["État"])],
                               low=int(row["Accroupi"]), hidden=int(row["Dissimulé"]),
                               seen=int(row["En vue"]), shot=int(row["Tirs"])))
        runs.append(dict(frames=frames, first=first, last=last))
    body = Path(__file__).with_suffix(".html").read_text(encoding="utf8")
    payload = json.dumps(dict(zones=zones, runs=runs), ensure_ascii=False, separators=(",", ":"))
    output.write_text(body.replace("DATASET", payload), encoding="utf8")


if __name__ == "__main__":
    build(*map(Path, sys.argv[1:]))
