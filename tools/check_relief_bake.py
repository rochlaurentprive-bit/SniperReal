"""Regenerate each band in memory and check all angular columns of the five atlases."""
import numpy as np
from PIL import Image

from relief import LAYERS, OUT, PROFILES, WIDTH, ridge


def check():
    columns = 0
    seam = 0
    for zone in range(len(PROFILES)):
        with Image.open(OUT / f"front_{zone}.png") as source:
            pixels = np.asarray(source)
        assert pixels.shape == (sum(h for h, _ in LAYERS), WIDTH, 4)
        start = 0
        for index, (height, _) in enumerate(LAYERS):
            band = pixels[start:start + height]
            if not np.array_equal(band, ridge(zone, index)):
                raise ValueError(f"Profil différent • front {zone}, plan {index}")
            # Same cutout threshold as relief.gdshader, from the sky to the skirt.
            solid = (band[:, :, 3] >= 115).astype(np.int8)
            if solid[:2].any() or not solid[-12:].all() or (np.diff(solid, axis=0) < 0).any():
                raise ValueError(f"Silhouette discontinue • front {zone}, plan {index}")
            crown = solid.sum(axis=0)
            gap = abs(int(crown[0]) - int(crown[-1]))
            if gap > max(1, np.abs(np.diff(crown)).max()):
                raise ValueError(f"Jonction trop abrupte • front {zone}, plan {index}")
            seam = max(seam, gap)
            start += height
            columns += WIDTH
    print(f"{columns} colonnes vérifiées • écart maximal à la jonction {seam} pixels")


if __name__ == "__main__":
    check()
