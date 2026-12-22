"""Check the game trace, movie frames and both soundtracks for the five walks."""
import csv
from math import dist
from pathlib import Path
import sys

from check_photo_films import verify_picture
from check_return_films import check_tracks


def check(folder, movie):
    with (folder / "grove.csv").open(encoding="utf8") as source:
        rows = list(csv.DictReader(source))
    assert len(rows) == 360
    positions = []
    for i, row in enumerate(rows):
        assert int(row["Image"]) == i and int(row["Mission"]) == 1 + 5 * (i // 72)
        assert int(row["Troncs"]) > 0
        pos = tuple(float(row[k]) for k in "XYZ")
        if i % 72:
            assert 0 < dist(positions[-1], pos) < .25
            assert float(row["Phase"]) > float(rows[i-1]["Phase"])
        positions.append(pos)
    for start in range(0, 360, 72):
        span = dist(positions[start], positions[start + 71])
        assert span > 5. and float(rows[start]["Lacet"]) - float(rows[start + 71]["Lacet"]) > 1.
        print("Mission %02d · %.2f m entre la première et la dernière image" %
              (int(rows[start]["Mission"]), span))
    events = verify_picture(movie, folder, "grove", 360, 33)
    assert all(row[1] == "play" for row in events)
    check_tracks(movie, 360)


if __name__ == "__main__":
    check(*map(Path, sys.argv[1:]))
