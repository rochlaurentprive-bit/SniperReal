"""Locate the amber triangle in ten ES frames and build the offline navigation exercise."""
import base64
import csv
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

from landscape_report import image

FRONTS = ["Normandie", "Provence", "Vosges", "Ardennes", "Rhénanie"]


def inspect(folder, dest):
    with (folder/"directions.csv").open(encoding="utf8") as src:
        rows = list(csv.DictReader(src))
    assert len(rows) == 10
    result = []
    for i, row in enumerate(rows):
        stem = Path(row["Vue"]).stem
        assert stem == f"{1+i//2*5:02d}-" + ("eco" if i%2 else "normal")
        with Image.open(folder / row["Vue"]) as shot:
            assert shot.size == (1280, 720)
            rgb = np.asarray(shot.convert("RGB"), dtype=float)
        cx, cy, px, py = [float(row[k]) for k in ("CentreX","CentreY","PrévuX","PrévuY")]
        yy, xx = np.ogrid[:720,:1280]
        disc = (xx-cx)**2 + (yy-cy)**2 < 69**2
        r, g, b = rgb.transpose(2,0,1)
        y, x = np.nonzero(disc & (r > 153) & (r-g > 62) & (r-b > 93))
        x, y = x+.5, y+.5
        assert 110 < len(x) < 520, (stem,len(x))
        error = np.hypot(x.mean()-px,y.mean()-py)
        assert error < 3., (stem,error)
        turn = int(row["Écart"])
        row["Azimut"] = int(row["Azimut"]) % 360
        assert abs((int(row["Azimut"])-int(row["Cap"])-turn+180)%360-180) <= 1
        row.update({"MesuréX":round(x.mean(),2), "MesuréY":round(y.mean(),2), "ÉcartPixels":round(error,3)})
        print(stem, f"{len(x)} pixels, écart {error:.2f} px")
        result.append([FRONTS[i//2],int(row["Cap"]),int(row["Azimut"]),(turn+180)%360-180,
                       int(row["Distance"]),image(folder,stem)])
    with (dest/"Releves.csv").open("w",encoding="utf8",newline="") as out:
        writer = csv.DictWriter(out,fieldnames=rows[0].keys(),lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)
    return result


def build(folder,dest):
    scenes = inspect(folder,dest)
    clip = base64.b64encode((dest/"Boussole.mp4").read_bytes()).decode()
    template = Path(__file__).with_suffix(".html").read_text(encoding="utf8")
    (dest/"Navigation.html").write_text(template.replace("SCENES",json.dumps(scenes,ensure_ascii=False))
                                         .replace("FILM_CLIP",clip),encoding="utf8")


if __name__ == "__main__":
    build(*map(Path,sys.argv[1:]))
