"""Measure original Godot PNG pairs and build an offline, touch-friendly viewer."""
import argparse
import base64
import csv
import io
import json
from pathlib import Path

import numpy as np
from PIL import Image


def read(folder):
    with (folder / "landscape.csv").open(encoding="utf8") as table:
        rows = list(csv.reader(table))[1:]
    names = {f"{z}-{mode}-{view}" for z in range(5) for mode in ("normal", "eco")
             for view in ("intro", "route", "flanc", "x6", "x10")}
    assert len(rows) == 50 and {row[0] for row in rows} == names
    return {row[0]: row[1:] for row in rows}


def image(folder, key):
    with Image.open(folder / (key + ".png")) as source:
        assert source.size == (1280, 720)
        rgb = source.convert("RGB")
    preview = io.BytesIO()
    rgb.thumbnail((960, 540), Image.Resampling.LANCZOS)
    rgb.save(preview, format="JPEG", quality=85)
    return "data:image/jpeg;base64," + base64.b64encode(preview.getvalue()).decode("ascii")


def pixels(folder, key):
    with Image.open(folder / (key + ".png")) as source:
        return np.asarray(source.convert("RGB"), dtype=np.int16)


def compare(before, after, csv_path, html_path):
    a, b = read(before), read(after)
    series = {}
    table = [["Vue", "Région", "Appels avant", "Appels après", "Primitives avant",
              "Primitives après", "Baisse des primitives (%)", "Écart moyen RVB sur 255",
              "Pixels avec écart > 32 sur un canal (%)", "Position", "Rotation", "Angle"]]
    for key in a:
        region, count0, p0, *pose = a[key]
        name, count1, p1, *other = b[key]
        assert (region, pose) == (name, other), key
        calls, draws, base, current = map(int, [count0, count1, p0, p1])
        assert min(calls, draws, base, current) > 0
        delta = np.abs(pixels(before, key) - pixels(after, key))
        mean = float(delta.mean())
        changed = 100 * float((delta.max(axis=2) > 32).mean())
        # Store native 40 x 40 pixel block averages, independent of lossy previews.
        cells = delta.reshape(18, 40, 32, 40, 3).mean(axis=(1, 3, 4))
        saving = 100 * (base - current) / base
        table.append([key, region, calls, draws, base, current, f"{saving:.4f}",
                      f"{mean:.5f}", f"{changed:.5f}", *pose])
        series[key] = {
            "name": region, "before": image(before, key), "after": image(after, key),
            "delta": cells.round(3).ravel().tolist(), "mean": round(mean, 4),
            "changed": round(changed, 4), "draw": [calls, draws], "geo": [base, current]
        }
    with csv_path.open("w", encoding="utf8", newline="") as file:
        csv.writer(file, lineterminator="\n").writerows(table)
    template = Path(__file__).with_name("landscape_report.html").read_text(encoding="utf8")
    html_path.write_text(template.replace("MEASUREMENTS", json.dumps(series, separators=(",", ":"))),
                         encoding="utf8")
    for group in ("", "normal", "eco", "intro", "route", "flanc", "x6", "x10"):
        selected = [r for r in table[1:] if group in r[0]]
        values = [sum(r[k] for r in selected) for k in range(2, 6)]
        print(group or "Tous", len(selected), values, "gain %.3f %%" % (100*(1-values[3]/values[2])))
    print("Écart moyen", np.mean([float(r[7]) for r in table[1:]]))
    for k in (7, 8):
        worst = max(table[1:], key=lambda row: float(row[k]))
        print(table[0][k], worst[0], worst[k])
    assert all(r[5] <= r[4] and r[3] <= r[2] for r in table[1:])
    assert max(float(r[7]) for r in table[1:]) < 2.
    assert max(float(r[8]) for r in table[1:]) < 1.
    assert sum(r[5] for r in table[1:]) < .91 * sum(r[4] for r in table[1:])
    print("50 paires vérifiées")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for label in ("before", "after", "csv", "html"):
        parser.add_argument(label, type=Path)
    args = parser.parse_args()
    compare(args.before, args.after, args.csv, args.html)
