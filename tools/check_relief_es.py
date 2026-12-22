"""Detect large driver-specific differences at identical simulation times."""
import csv
from pathlib import Path
import sys

import numpy as np

from compare_relief import pixels, read


def compare(gl, es, out):
    results = []
    for i, (a, b) in enumerate(zip(read(gl), read(es))):
        if a[:3] != b[:3] or a[5:] != b[5:]:
            raise ValueError(f"Caméra ou terrain différent pour {a[:3]}")
        name = f"{i//4}-{i%4}.png"
        delta = np.abs(pixels(gl, name) - pixels(es, name))
        mean = delta.mean()
        diff = 100 * (delta.max(axis=2) > 32).mean()
        results.append([*a[:3], f"{mean:.4f}", f"{diff:.4f}"])
        if mean >= 5. or diff >= 5.:
            raise ValueError(f"{name} • moyenne {mean:.3f}/255 • {diff:.3f} % de pixels")
    with out.open("w", encoding="utf-8", newline="") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(["Front", "Vue", "Éco", "Écart absolu moyen RVB sur 255",
                         "Pixels dont un canal diffère de plus de 32 (%)"])
        writer.writerows(results)
    print(f"{len(results)} paires de vues vérifiées")


if __name__ == "__main__":
    compare(*map(Path, sys.argv[1:]))
