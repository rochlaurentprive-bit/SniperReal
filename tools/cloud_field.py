"""Bake a periodic 1024² density field for sampling from sky and ground."""
from pathlib import Path
import numpy as np
from PIL import Image
from scipy.ndimage import map_coordinates


def field():
    rng = np.random.default_rng(19440606)
    y, x = np.mgrid[0:1024, 0:1024].astype(np.float32) / 1024

    def octave(freq, u, v):
        base = rng.standard_normal((freq, freq), dtype=np.float32)
        return map_coordinates(base, [v * freq, u * freq], order=3, mode="grid-wrap")

    # Warp octaves together so smaller billows follow a weather front.
    u = x + .023 * octave(5, x, y) + .003 * octave(39, x, y)
    v = y + .027 * octave(6, x, y) + .003 * octave(43, x, y)
    weather = octave(4, u, v)
    density = .66 * weather + .48 * octave(11, u, v)
    for i in range(6):
        n = octave(17 << i, u, v)
        density += .52 * .64**i * (.52 * n - .85 * (abs(n) - .67))
    return np.uint8(np.clip(123 + 56 * density, 0, 255))


if __name__ == "__main__":
    Image.fromarray(field()).save(Path("art/relief/stratus.png"))
