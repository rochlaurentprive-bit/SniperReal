"""Bind the paired, real 24 fps viewpoints to their in-game camera telemetry."""
import csv
import json
from pathlib import Path
import sys

from check_barrage_films import beginnings
from check_photo_films import verify_picture
from check_return_films import check_tracks
from landscape_report import image


def check(folder, movie, side):
    with (folder / "angle.csv").open() as f:
        rows = list(csv.DictReader(f))
    assert len(rows) == 240
    for i, row in enumerate(rows):
        assert i == int(row["Image"])
        assert int(row["Inclinaison"]) == (side if 18 <= i < 120 else 0)
        assert int(row["Tirs"]) == int(i >= 96)
        assert abs(float(row["Amplitude"])) <= 1.000001
        assert abs(float(row["Roulis"])) <= 8.31
        if i < 159:
            assert float(row["Pieds"]) == 0
        if i < 18 or 135 <= i <= 158:
            assert row["LigneLibre"] == "0"
        if 38 <= i < 120:
            assert float(row["Amplitude"]) * side > .999 and row["LigneLibre"] == "1"
    assert abs(float(rows[88]["Roulis"]) + side*4.985) < .01
    assert float(rows[221]["Pieds"]) > 1.
    events = verify_picture(movie, folder, "angle", 240, 21)
    assert all(row[1] == "play" for row in events)
    # Player shots are local. Gunfire from patrols uses 3D emitters.
    shots = list(beginnings(events, "shot"))
    assert [n for n, sound in shots if len(sound) == 4] == [96]
    replies = [n for n, sound in shots if len(sound) == 10]
    assert replies and len(shots) == len(replies) + 1
    print(f"{movie.name} • tir du joueur 96 • tirs de la patrouille {replies}")
    assert len(list(beginnings(events, "salve"))) == 2
    check_tracks(movie, 240, 96)
    print(f"{movie.name} • 240 mesures • position inchangée sur 159 images • roulis {rows[88]['Roulis'][:5]}° à la lunette")
    return rows


def build(base, dest):
    sets = []
    for mode, title, side in [("touch", "Tactile", -1), ("pad", "Manette", 1)]:
        folder = base / mode
        rows = check(folder, dest / (title + ".mp4"), side)
        views = []
        for path in sorted(folder.glob("angle-???.png")):
            n = int(path.stem[-3:])
            row = rows[n]
            views.append([n, image(folder, path.stem), round(float(row["Amplitude"])*43, 1),
                          round(float(row["Roulis"]), 1), int(row["LigneLibre"]),
                          round(float(row["Pieds"]), 2), int(float(row["Vie"]))])
        sets.append(views)
        (dest / (title + ".csv")).write_bytes((folder / "angle.csv").read_bytes())
    assert len(sets[0]) == len(sets[1]) == 21
    assert [v[0] for v in sets[0]] == [v[0] for v in sets[1]]
    template = Path(__file__).with_suffix(".html").read_text(encoding="utf8")
    (dest / "Angles.html").write_text(template.replace("__TAKES__", json.dumps(sets)), encoding="utf8")


if __name__ == "__main__":
    build(*map(Path, sys.argv[1:]))
