"""Compare two touch runs and display matched Godot stills with the recorded pose."""
import argparse
import csv
import json
from pathlib import Path

import numpy as np
from landscape_report import image, pixels


def load_motion(folder):
    with (folder / "motion.csv").open(encoding="utf8") as f:
        table = list(csv.reader(f))
    assert len(table) == 241
    samples = np.asarray(table[1:], dtype=float)
    assert np.array_equal(samples[:, 0], np.arange(240))
    assert np.isfinite(samples).all()
    return samples


def make(before, after, es, html, report):
    ref = load_motion(before)
    take = load_motion(after)
    mobile = load_motion(es)
    # Compare trajectory, gait phase, aim clock and yaw, to recording precision.
    keys = [0, 1, 2, 3, 6, 8, 9]
    assert np.array_equal(ref[:, keys], take[:, keys])
    assert np.array_equal(take, mobile)
    assert np.all((take[:, 4:7] >= 0.) & (take[:, 4:7] <= 1.))
    events = {
        15: "Marche", 25: "Accélération", 33: "Course", 54: "Freinage",
        69: "Contre le capot", 92: "Pas de côté", 122: "Mise en joue",
        131: "Lunette", 150: "Retour à l’épaule", 171: "Relance", 209: "Déplacement latéral"
    }
    captures = sorted(after.glob("carry-???.png"))
    assert len(captures) == 30
    series = []
    rows = []
    for file in captures:
        key = file.stem
        n = int(key[-3:])
        a, b, c = (pixels(path, key) for path in [before, after, es])
        assert a.shape == b.shape == c.shape == (720, 1280, 3)
        lower = float(np.abs(a[360:] - b[360:]).mean())
        error = float(np.abs(c - b).mean())
        rows.append([n, *take[n, 4:7], f"{lower:.5f}", f"{error:.5f}"])
        series.append({"frame": n, "title": events.get(n, ""), "old": image(before, key),
                       "new": image(after, key), "pose": take[n, 4:7].tolist()})
    assert {item["frame"] for item in series} >= events.keys()
    table = {int(n): float(v) for n, _, _, _, v, _ in rows}
    assert min(table[k] for k in (33, 40, 63, 69, 171)) > 4.
    assert table[131] < 1.
    assert max(float(row[-1]) for row in rows) < 5.
    with report.open("w", encoding="utf8", newline="") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(["Image", "Course", "Obstacle", "Visée",
                         "Écart RVB moyen entre versions sur la moitié basse (sur 255)",
                         "Écart RVB moyen OpenGL et ES sur tout le cadre (sur 255)"])
        writer.writerows(rows)
    template = Path(__file__).with_name("carry_report.html").read_text(encoding="utf8")
    payload = {"frames": series, "lines": take[:, 4:7].round(4).tolist()}
    html.write_text(template.replace("RECORDING", json.dumps(payload, separators=(",", ":"))),
                    encoding="utf8")
    print("240 instants de mouvement identiques à la précision du relevé")
    print("30 paires • écart RVB moyen OpenGL / ES %.4f sur 255 • maximum %.4f" %
          (np.mean([float(r[-1]) for r in rows]), max(float(r[-1]) for r in rows)))
    print("Écart moitié basse sur 255 • course %.2f • capot %.2f • lunette %.2f" %
          (table[33], table[69], table[131]))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for arg in ["before", "after", "es", "html", "report"]:
        parser.add_argument(arg, type=Path)
    make(**vars(parser.parse_args()))
