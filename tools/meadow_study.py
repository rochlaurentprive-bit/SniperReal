"""Pair snapshots from two starts with their own contemporaneous patrol state."""
import json
from pathlib import Path
import sys

from check_meadow_films import trace
from landscape_report import image


def build(road, grass, output):
    keys = sorted(f.stem for f in road.glob("herbes-???.png"))
    assert len(keys) == 39 and keys == sorted(f.stem for f in grass.glob("herbes-???.png"))
    series = []
    for path in (road, grass):
        rows = trace(path)
        data = []
        for key in keys:
            n = int(key[-3:])
            row = rows[n]
            assert int(row["Image"]) == n
            data.append([n, int(row["Accroupi"]), int(row["Dissimulé"]),
                         round(100 * float(row["Détection"])), int(float(row["Vie"])),
                         int(row["Étape"]), image(path, key)])
        series.append(data)
    template = Path(__file__).with_name("meadow_study.html").read_text(encoding="utf8")
    output.write_text(template.replace("CAPTURES", json.dumps(series)), encoding="utf8")


if __name__ == "__main__":
    build(*map(Path, sys.argv[1:]))
