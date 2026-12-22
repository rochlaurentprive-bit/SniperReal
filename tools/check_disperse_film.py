"""Check that both cameras observe the same reaction, then cut on frame boundaries."""
import csv
from pathlib import Path
import sys

import numpy as np

from check_photo_films import verify_picture
from check_return_films import check_tracks
from check_takes import decode
from check_wrist_film import mobile

RANGES = [(78, 98), (113, 132), (151, 201)]
CHAPTERS = [
    (0, "Le clocher muet", "Normandie  •  Mission 01"),
    (39, "La salve", "Les canons couvrent le bruit du tir"),
    (78, "Réflexe", "La balle frôle la patrouille"),
    (99, "Dispersion", "Le garde quitte son poste"),
    (133, "À couvert", "Il se baisse derrière la caisse"),
    (202, "Fin de l’alerte", "La patrouille reprend sa ronde"),
]


def verify(folder, movie):
    log = verify_picture(movie, folder, "run", 288, 31)
    with (folder / "dispersion.csv").open(encoding="utf8") as src:
        rows = list(csv.DictReader(src))
    assert len(rows) == len(log)
    cues = {"shot": {}, "sangle": {}}
    for i, (n, state, _, events) in enumerate(log):
        row = rows[i]
        assert i == n == int(row["Image"]) and state == "play"
        assert int(row["Tirs"]) == int(n >= 76)
        assert int(row["Contact"]) == int(row["Départ entendu"]) == 0
        assert float(row["Vie"]) == 100
        assert int(row["Abri"]) == int(129 <= n < 215)
        if n < 93:
            assert float(row["PosteX"]) == 0
        for event in events:
            if event[1] in cues:
                assert len(event) == (10 if event[1] == "sangle" else 4)
                cues[event[1]].setdefault(event[0], i)
    assert list(cues["shot"].values()) == [76]
    assert list(cues["sangle"].values()) == [93, 93]
    assert float(rows[80]["Protection"]) == 1 and float(rows[85]["Hauteur"]) < 1.39
    assert float(rows[93]["PosteX"]) < 0 and float(rows[129]["PosteX"]) < -4.96
    assert float(rows[157]["Hauteur"]) < 1.49 and float(rows[287]["PosteX"]) > -1.5
    check_tracks(movie, 288, 76)
    return rows


def luma(path):
    raw = decode(path, "-filter_threads", "1", "-vf", "scale=320:180:flags=area,format=gray",
                 "-f", "rawvideo")
    return np.frombuffer(raw, dtype=np.uint8).reshape(288, -1).astype(np.int16)


def deliver(root, out):
    fpv = out / "Dispersion-HD.mp4"
    chase = out / "La-patrouille-HD.mp4"
    dest = out / "Dispersion.mp4"
    assert verify(root / "film", fpv) == verify(root / "reverse", chase)
    mobile(fpv, dest, CHAPTERS, "Dispersion", chase, RANGES)
    expected = luma(fpv)
    reverse = luma(chase)
    for start, end in RANGES:
        expected[start:end+1] = reverse[start:end+1]
    errors = np.abs(expected - luma(dest)).mean(axis=1)
    assert errors.max() < 2., (errors.argmax(), errors.max())
    print(f"Montage • 288 images conformes • écart maximal {errors.max():.2f}/255")


if __name__ == "__main__":
    deliver(*map(Path, sys.argv[1:]))
