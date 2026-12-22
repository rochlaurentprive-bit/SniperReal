"""Separate the effect of drawing only keyframes from the choice of graphics API."""
import argparse
import csv
from pathlib import Path

import numpy as np
from PIL import Image


def read(file):
    with Image.open(file) as image:
        assert image.size == (1280, 720)
        return np.asarray(image.convert("RGB"), dtype=np.int16)


def check(gl, es, gl_sparse, es_sparse, output, legacy=False):
    folders = (gl, es, gl_sparse, es_sparse)
    names = sorted(p.name for p in gl.glob("snow-???.png"))
    assert len(names) == 22 and "snow-046.png" in names
    for folder in folders:
        assert sorted(p.name for p in folder.glob("snow-???.png")) == names
    rows = []
    for name in names:
        a, b, c, d = [read(folder / name) for folder in folders]
        comparisons = ((a, b), (c, d), (a, c), (b, d))
        errors = [float(np.abs(x - y).mean()) for x, y in comparisons]
        rows.append([name, *errors])
    labels = ["OpenGL et ES en continu", "OpenGL et ES en raccourci",
              "Continu et raccourci sur OpenGL", "Continu et raccourci sur ES"]
    with output.open("w", encoding="utf8", newline="") as table:
        writer = csv.writer(table, lineterminator="\n")
        writer.writerow(["Fichier", *labels])
        for name, *values in rows:
            writer.writerow([name, *[f"{v:.6f}" for v in values]])
    for index, label in enumerate(labels, 1):
        worst = max(rows, key=lambda r: r[index])
        mean = sum(r[index] for r in rows) / len(rows)
        print(f"{label} • moyenne {mean:.5f} • maximum {worst[index]:.5f} à {worst[0]}")
    assert max(r[1] for r in rows) < 5.
    if not legacy:
        # A missing flare increases the mean error at frame 46 above 1/255.
        flare = next(r for r in rows if r[0] == "snow-046.png")
        assert max(flare[3:]) < .5, "Éclair manquant dans la prise rapide"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for part in ("gl", "es", "gl_sparse", "es_sparse", "output"):
        parser.add_argument(part, type=Path)
    parser.add_argument("--legacy", action="store_true", help="Measure old quick captures without warmup")
    check(**vars(parser.parse_args()))
