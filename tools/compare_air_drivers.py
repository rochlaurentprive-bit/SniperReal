"""Compare paired RGB frames from the desktop and OpenGL ES touch runs."""
import csv
from pathlib import Path
import sys

import numpy as np
from PIL import Image


def read(path):
    with Image.open(path) as img:
        if img.size != (1280, 720):
            raise ValueError(f"Taille inattendue pour {path}")
        return np.asarray(img.convert("RGB"), dtype=np.int16)


def compare(root, output):
    rows = []
    for region, ref, test, prefix, count in [
        ("Normandie", "watch", "es-air_watch", "watch", 18),
        ("Ardennes", "film", "es-barrage_take", "snow", 22),
    ]:
        pattern = prefix + "-???.png"
        names = sorted(p.name for p in (root / ref).glob(pattern))
        if len(names) != count or names != sorted(p.name for p in (root / test).glob(pattern)):
            raise ValueError(f"Il faut {count} paires pour {region}")
        errors = []
        for name in names:
            diff = np.abs(read(root / ref / name) - read(root / test / name))
            mae = float(diff.mean())
            outliers = 100 * (diff.max(axis=2) > 32).mean()
            errors.append(mae)
            rows.append([region, int(name[-7:-4]), f"{mae:.4f}", f"{outliers:.4f}"])
            # Smoke, snow and shader clocks can advance differently in proof mode.
            # Allow small shifts and isolated flecks.
            if mae > 5 or outliers > 5:
                raise ValueError(f"{name} • écart {mae:.3f}/255 • {outliers:.2f} % de pixels")
        print(f"{region} • {count} paires • moyenne {np.mean(errors):.3f} • maximum {max(errors):.3f}/255")
    with output.open("w", encoding="utf-8", newline="") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(["Prise", "Image", "Écart absolu moyen RVB sur 255",
                         "Pixels dont un canal diffère de plus de 32 (%)"])
        writer.writerows(rows)


if __name__ == "__main__":
    compare(*map(Path, sys.argv[1:]))
