"""Three synchronised sets of stills and an offline film for the Normandy post."""
import base64
import csv
import json
from pathlib import Path
import sys

from landscape_report import image


def read(folder):
    with (folder / "dispersion.csv").open(encoding="utf8") as src:
        rows = list(csv.DictReader(src))
    assert len(rows) == 288
    for n, row in enumerate(rows):
        assert int(row["Image"]) == n and int(row["Tirs"]) == int(n >= 76)
        assert int(row["Départ entendu"]) == int(row["Contact"]) == 0
    return rows


def build(root, dest):
    old, current, other = folders = [root / name for name in ("old", "film", "reverse")]
    before, after = read(old), read(current)
    assert after == read(other) and before[:76] == after[:76]
    assert all(float(r["PosteX"]) == 0 and float(r["PosteZ"]) == 7 for r in before)
    assert all((a["X"], a["Z"]) == (b["X"], b["Z"]) for a,b in zip(before[:240],after))
    slides = []
    for path in sorted(current.glob("run-???.png")):
        n = int(path.stem[-3:])
        row = after[n]
        slides.append([n, -float(row["PosteX"]), float(row["Hauteur"]),
                       *[image(folder, path.stem) for folder in folders]])
    assert len(slides) == 31
    movie = base64.b64encode((dest / "Dispersion.mp4").read_bytes()).decode("ascii")
    html = Path(__file__).with_suffix(".html").read_text(encoding="utf8")
    html = html.replace("@MOVIE@", movie).replace("@SLIDES@", json.dumps(slides))
    (dest / "Le-poste.html").write_text(html, encoding="utf8")


if __name__ == "__main__":
    build(*map(Path, sys.argv[1:]))
