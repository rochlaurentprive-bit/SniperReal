"""Compare the 50 sampled frames at identical times, including smoke and snow."""
from pathlib import Path
import sys

import numpy as np

from compare_air_drivers import read


def compare(desktop, mobile, output):
    names = [f"opening-{zone*72 + n:03d}.png" for zone in range(5)
             for n in (8, 16, 21, 24, 28, 31, 36, 40, 48, 60)]
    rows = []
    for name in names:
        delta = np.abs(read(desktop / name) - read(mobile / name))
        mean = float(delta.mean())
        outliers = 100 * (delta.max(axis=2) > 10).mean()
        if mean >= 5:
            raise ValueError(f"{name} • écart absolu moyen de {mean:.3f}/255")
        rows.append((name, mean, outliers))
    output.write_text(
        "Fichier,Écart absolu moyen RGB sur 255,Pourcentage de pixels avec au moins un canal différant de plus de 10 sur 255\n"
        + "".join("%s,%.5f,%.5f\n" % r for r in rows), encoding="utf-8")
    errors = [r[1] for r in rows]
    print(f"{len(rows)} paires • moyenne {np.mean(errors):.3f} • maximum {max(errors):.3f}/255")


if __name__ == "__main__":
    compare(*map(Path, sys.argv[1:]))
