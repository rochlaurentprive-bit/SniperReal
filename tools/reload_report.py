"""Compare fixed camera poses in 0.39.0 and 0.40.0 and check the GLES run."""
from pathlib import Path
import base64
import csv
import io
import json
import sys

import numpy as np
from PIL import Image

from landscape_report import pixels

FRAMES = [27, 29, 74, 76, 79, 109]


def read(folder):
    with (folder / "feed.csv").open(encoding="utf8") as f:
        rows = list(csv.reader(f))[1:]
    expected = {f"{i}-{quality}-{n:03}" for i in range(5)
                for quality in ["normal", "eco"] for n in FRAMES}
    assert len(rows) == 60 and {r[0] for r in rows} == expected
    return {r[0]: r[1:] for r in rows}


def jpeg(array):
    buf = io.BytesIO()
    Image.fromarray(array.astype(np.uint8)).save(buf, 'JPEG', quality=88)
    return "data:image/jpeg;base64," + base64.b64encode(buf.getvalue()).decode()


def compare(old, new, es, target, report):
    before, after, mobile = map(read, (old, new, es))
    series, rows = {}, []
    for key, pose in after.items():
        assert before[key] == pose == mobile[key], key
        name, num, mag, reserve, *_, hand, case = pose
        n = int(num)
        assert (int(mag), int(reserve)) == ((3, 30) if n < 79 else ((4, 29) if n == 79 else (5, 28)))
        assert int(hand) == int(n in [74, 76]) and int(case) == int(n == 29)
        x, y, z = (pixels(folder, key) for folder in (old, new, es))
        assert x.shape == y.shape == z.shape == (720, 1280, 3)
        diff = np.abs(y-z)
        changed = float((diff.max(axis=2) > 32).mean() * 100)
        error = float(diff.mean())
        assert error < 1 and changed < 1, (key, error, changed)
        delta = float(np.abs(x-y)[280:690, 320:1040].mean())
        rows.append([key, name, n, mag, reserve, round(delta, 5), round(error, 6), round(changed, 5)])
        series[key] = [name, jpeg(x), jpeg(y), mag, reserve, round(error, 5)]
    with report.open("w", encoding="utf8", newline="") as out:
        writer = csv.writer(out, lineterminator="\n")
        writer.writerow(["Vue", "Région", "Image", "Magasin", "Réserve", "Écart central entre versions sur 255",
                         "Écart GL/ES sur 255", "Pixels GL/ES avec écart supérieur à 32 (%)"])
        writer.writerows(rows)
    page = Path(__file__).with_suffix('.html').read_text(encoding="utf8")
    target.write_text(page.replace("DATASET", json.dumps(series, separators=(',', ':'))), encoding="utf8")
    print("60 vues à pose et inventaire identiques, 120 aperçus, 60 contrôles OpenGL ES 3.0")
    print("Écart moyen maximal GL/ES sur 255", max(row[6] for row in rows))
    print("Pixels avec écart supérieur à 32, maximum en %", max(row[7] for row in rows))


if __name__ == "__main__":
    compare(*map(Path, sys.argv[1:]))
