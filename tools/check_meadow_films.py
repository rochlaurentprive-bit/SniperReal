"""Validate the two independent paths and assemble a short chaptered mobile film."""
import csv
from pathlib import Path
import sys

from check_photo_films import verify_picture
from check_return_films import check_tracks
from piste import compact


def trace(folder):
    with (folder / "herbes.csv").open(encoding="utf8") as src:
        rows = list(csv.DictReader(src))
    assert len(rows) == 288
    return rows


def verify(folder, movie, slow):
    rows = trace(folder)
    log = verify_picture(movie, folder, "herbes", 288, 39)
    first = next(f for f, _, _, sounds in log
                 if any(len(s) == 4 and s[1] == "shot" for s in sounds))
    assert first == 244
    for n, (row, (frame, state, _, _)) in enumerate(zip(rows, log)):
        assert frame == n == int(row["Image"]) and state == "play"
        assert int(row["Étape"]) == int(row["Tirs"]) == (n >= first)
        assert int(row["Accroupi"]) == (n >= (2 if slow else 111))
        assert int(row["Dissimulé"]) == (slow and 107 <= n < 188)
        assert 0. <= float(row["Détection"]) <= 1.
    assert float(rows[-1]["Vie"]) == (90 if slow else 20)
    check_tracks(movie, 288, first)


if __name__ == "__main__":
    road, grass, output = map(Path, sys.argv[1:])
    first, second = output / "Traversee.mp4", output / "Approche.mp4"
    verify(road, first, False)
    verify(grass, second, True)
    compact(first, second, output / "Au-ras-des-herbes.mp4",
            chapters=[(0, "Depuis la route"), (79, "Sous le feu"), (190, "À la lunette"),
                      (288, "À pas lents"), (395, "Dissimulé"), (476, "À découvert")],
            title="Au ras des herbes", first=12, second=12)
    print("Deux parcours vérifiés • 576 images • 6 chapitres")
