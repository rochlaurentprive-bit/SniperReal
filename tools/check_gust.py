"""Directional light, motion and pause in the isolated vegetation scene."""
import csv
from pathlib import Path
import sys

import numpy as np
from PIL import Image


def frame(folder, zone, name):
    with Image.open(folder / f"{zone}-{name}.png") as image:
        assert image.size == (1280, 720)
        return np.asarray(image.convert("RGB"), dtype=np.int16)


def measure(folder, zone):
    still, gust, frozen, eco, steady = [
        frame(folder, zone, name) for name in ("start", "gust", "pause", "eco", "steady")
    ]
    assert np.array_equal(gust, frozen) and np.array_equal(eco, steady)
    # Two mirrored trees and a third with the original winding. Check all three
    # receive the key light in a scene with no ambient sky.
    lit = [int((part.max(axis=2) > 65).sum()) for part in np.array_split(still[:400], 3, axis=1)]
    assert min(lit) > 2000, (zone, lit)
    moved = np.abs(still - gust).max(axis=2) > 10
    # A few edge pixels of the source cut-out can protrude around the stem.
    canopy, base = int(moved[:400].sum()), int(moved[640:].sum())
    assert canopy > 5000 and base < 30
    return [still, gust, frozen, eco, steady], [*lit, canopy, base]


def verify(gl, es, output):
    rows = []
    for zone in range(5):
        source, metrics = measure(gl, zone)
        target, _ = measure(es, zone)
        error = max(float(np.abs(x-y).mean()) for x, y in zip(source, target))
        assert error < 1., (zone, error)
        rows.append([zone + 1, *metrics, round(error, 6)])
    with output.open("w", encoding="utf8", newline="") as file:
        writer = csv.writer(file, lineterminator="\n")
        writer.writerow(["Front", "Pixels éclairés à gauche", "Au centre", "À droite",
                         "Pixels mobiles en haut", "Pixels mobiles au pied", "Écart GL/ES maximal sur 255"])
        writer.writerows(rows)
    print("25 paires en scène isolée sous Mesa GL et ES 3.0, écart moyen maximal", max(r[-1] for r in rows))
    print("Pause et Éco identiques pixel par pixel entre les deux instants sur chaque pilote.")


if __name__ == "__main__":
    verify(*map(Path, sys.argv[1:]))
