"""Measure original Godot PNG pairs and build an offline, touch-friendly viewer."""
import argparse
import base64
import csv
import io
import json
from pathlib import Path

import numpy as np
from PIL import Image


def read(folder, depots=False, grove=False):
    with (folder / "landscape.csv").open(encoding="utf8") as table:
        rows = list(csv.reader(table))[1:]
    names = {f"{z}-{mode}-{view}" for z in range(5) for mode in ("normal", "eco")
             for view in ("intro", "route", "flanc", "x6", "x10")}
    assert len(rows) == 50 and {row[0] for row in rows} == names
    if depots or grove:
        name, views = ("trees.csv", ("bark", "crown")) if grove else ("depots.csv", ("depot", "visee"))
        with (folder / name).open(encoding="utf8") as table:
            detail = list(csv.reader(table))[1:]
        expected = {f"{z}-{mode}-{view}" for z in range(5) for mode in ("normal", "eco")
                    for view in views}
        assert len(detail) == 20 and {row[0] for row in detail} == expected
        rows.extend(detail)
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


def weather_samples(folder, series, names):
    """Pair two moments at one pose and check the third independent sample."""
    for zone, region in enumerate(names):
        for view in ("sun", "soil", "eco"):
            keys = [f"{view}-{zone}-{i}" for i in range(3)]
            start, middle, end = (pixels(folder, k) for k in keys)
            delta = np.abs(end - start)
            cells = delta.reshape(18, 40, 32, 40, 3).mean(axis=(1, 3, 4))
            # Ignore the horizon, which can include smoke, snow or moving silhouettes.
            roi = np.s_[:225] if view != "soil" else np.s_[180:540, 320:960]
            values = [float(np.abs(b[roi]-a[roi]).mean())
                      for a, b in ((start, middle), (middle, end), (start, end))]
            print(region, view, " / ".join(f"{x:.4f}" for x in values))
            if view == "eco":
                if zone == 3:
                    # Camera-attached flakes keep falling even with the weather clock
                    # stopped. Count exact RGB matches rather than averaging white flakes.
                    moving = [float((a[roi] != b[roi]).any(axis=2).mean())
                              for a, b in ((start, middle), (middle, end), (start, end))]
                    print("Flocons Éco • pixels mobiles au maximum %.4f %%" % (100 * max(moving)))
                    assert max(moving) < .001, (region, moving)
                else:
                    assert max(values) < .05, (region, view, values)
            else:
                assert values[2] > .05, (region, view, values)
            series[f"{zone}-{view}"] = {
                "name": region, "before": image(folder, keys[0]), "after": image(folder, keys[2]),
                "delta": cells.round(3).ravel().tolist(), "mean": round(float(delta.mean()), 4),
                "changed": round(float((delta.max(axis=2) > 32).mean()) * 100, 4),
                "samples": values,
            }
    print("45 captures météo vérifiées")


def compare(before, after, csv_path, html_path, weather=None, depots=False, grove=False, field=False, valley=False):
    a, b = read(before, depots, grove), read(after, depots, grove)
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
    if valley:
        template = (template.replace("0.30.0", "0.47.0").replace("0.29.0", "0.46.0")
                    .replace("Les cinq vallées", "La lumière des vallées")
                    .replace("WEATHER_OPTIONS", "")
                    .replace("Les appels incluent", "La nouvelle passe de brume lit la profondeur et échantillonne le volume 3D. Ces compteurs ne mesurent pas son coût en temps de calcul. Les appels incluent"))
    elif field:
        template = (template.replace("0.30.0", "0.46.0").replace("0.29.0", "0.45.0")
                    .replace("Les cinq vallées", "Au ras des herbes")
                    .replace("WEATHER_OPTIONS", ""))
    elif weather:
        names = [a[f"{i}-normal-route"][0] for i in range(5)]
        weather_samples(weather, series, names)
        template = (template.replace("0.30.0", "0.31.0").replace("0.29.0", "0.30.0")
                    .replace("Les cinq vallées", "Le vent des cinq fronts")
                    .replace("WEATHER_OPTIONS", '<option value="sun">Ciel sur 24 s</option>'
                             '<option value="soil">Sol sur 24 s</option>'
                             '<option value="eco">Ciel Éco sur 24 s</option>'))
    elif grove:
        template = (template.replace("0.30.0", "0.39.0").replace("0.29.0", "0.38.0")
                    .replace("Les cinq vallées", "Sous les branches")
                    .replace("50 VUES", "70 VUES").replace("50 vues", "70 vues")
                    .replace("WEATHER_OPTIONS", '<option value="bark" selected>Écorce</option>'
                             '<option value="crown">Cime</option>'))
    elif depots:
        template = (template.replace("0.30.0", "0.38.0").replace("0.29.0", "0.37.0")
                    .replace("Les cinq vallées", "À hauteur de caisse")
                    .replace("50 VUES", "70 VUES").replace("50 vues", "70 vues")
                    .replace("WEATHER_OPTIONS", '<option value="depot" selected>Dépôt</option>'
                             '<option value="visee">Dépôt ×10</option>'))
    else:
        template = template.replace("WEATHER_OPTIONS", "")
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
    if valley:
        for row in table[1:]:
            z, mode, view = row[0].split("-")
            count = [480, 540, 198, 330, 450][int(z)]
            active = mode == "normal"
            assert row[3]-row[2] == (2 if active else 0), row
            assert row[5]-row[4] == (1+2*count if active else 0), row
            assert float(row[7]) < (14. if active else 2.), row
            if active and view.startswith("x"):
                assert float(row[7]) < 2., row
        print("50 paires vérifiées")
        return
    if grove:
        # The local trunks add geometry. Bound the cumulative cost at both
        # quality settings instead of enforcing a reduction for each angle.
        for mode in ["normal", "eco"]:
            rows = [r for r in table[1:] if mode in r[0]]
            assert len(rows) == 35
            assert sum(r[3] for r in rows) <= sum(r[2] for r in rows) + 2 * len(rows)
            assert sum(r[5] for r in rows) < 1.08 * sum(r[4] for r in rows)
            assert max(float(r[7]) for r in rows) < 30.
        print("70 paires vérifiées")
        return
    if depots:
        # The twenty close-ups intentionally show new surfaces. Apply the
        # landscape tolerance only to the original camera set.
        for label, rows, size in [("Référence", table[1:51], 50), ("Dépôts", table[51:], 20)]:
            assert len(rows) == size
            for col in (2, 4):
                assert sum(r[col+1] for r in rows) < sum(r[col] for r in rows)
            print(label, [sum(r[k] for r in rows) for k in range(2,6)])
        assert max(float(r[7]) for r in table[1:51]) < 2.
        assert all(r[5] < r[4] and r[3] < r[2] for r in table[1:])
        assert sum(r[5] for r in table[1:51]) < .91 * sum(r[4] for r in table[1:51])
        print("70 paires vérifiées")
        return
    if weather:
        assert abs(sum(r[5] for r in table[1:]) / sum(r[4] for r in table[1:]) - 1) < .05
        print("50 paires vérifiées")
        return
    assert all(r[5] <= r[4] and r[3] <= r[2] for r in table[1:])
    assert max(float(r[7]) for r in table[1:]) < 2.
    assert max(float(r[8]) for r in table[1:]) < 1.
    assert sum(r[5] for r in table[1:]) < .91 * sum(r[4] for r in table[1:])
    print("50 paires vérifiées")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for label in ("before", "after", "csv", "html"):
        parser.add_argument(label, type=Path)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--valley", action="store_true", help="0.47.0 atmospheric volume and airborne particles")
    mode.add_argument("--field", action="store_true", help="0.46.0 sight cells and grass")
    mode.add_argument("--grove", action="store_true", help="0.39.0 forest and wind")
    mode.add_argument("--depots", action="store_true", help="0.38.0 fixed routes and depot views")
    mode.add_argument("--weather", type=Path, help="0.31.0 fixed camera sequence")
    args = parser.parse_args()
    compare(args.before, args.after, args.csv, args.html, args.weather, args.depots, args.grove, args.field, args.valley)
