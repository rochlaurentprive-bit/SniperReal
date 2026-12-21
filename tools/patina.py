"""Generate tileable walnut grain, machining marks and glove grain for forge.gd."""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import gaussian_filter, map_coordinates
from scipy.spatial import cKDTree

N = 512
rng = np.random.default_rng(194401)
y, x = np.mgrid[:N, :N]


def unit(a):
    return (a - a.mean()) / a.std()


def field(sx, sy=None):
    return unit(gaussian_filter(rng.normal(size=(N, N)), (sy or sx, sx), mode="wrap"))


def warp(a, u, v):
    return map_coordinates(a, [v, u], mode="grid-wrap", order=1)


def byte(a):
    return np.clip(128 + 43 * unit(a), 0, 255).astype(np.uint8)


# A board follows the grain around two knots. Broad rings break into
# irregular fine fibres instead of forming parallel stripes on the stock.
bend = 19 * field(37, 84) + 6 * field(13, 63) + 1.8 * field(4, 20)
for cx, cy in [(166, 211), (361, 352)]:
    dx, dy = x - cx, y - cy
    bend += dx * 2.3 * np.exp(-((dx / 42) ** 2 + (dy / 57) ** 2))
u = x + bend
wood = warp(.65 * field(9, 90) + .62 * field(2, 40) + .55 * field(.65, 9), u, y)
wood += .33 * field(.4, 2) + .22 * np.sin(u * .42)
metal = .6 * field(13) + .51 * field(2.6) + .5 * field(.49) + .55 * field(.42, 13)
for _ in range(230):
    px, py = rng.integers(N, size=2)
    d = np.arange(rng.integers(5, 89))
    angle = rng.normal(0, .42)
    metal[(py + d) % N, (px + d * angle).astype(int) % N] += rng.uniform(.85, 3.4)
# Vary the border of each leather grain cell using periodic noise.
points = np.stack([(x + field(1.5) * .7) % N, (y + field(1.5) * .7) % N], -1)
dist = cKDTree(rng.random((5200, 2)) * N, boxsize=N).query(points, k=2)[0]
leather = -.92 * np.exp(-(dist[:, :, 1] - dist[:, :, 0]) * 1.3)
leather += .17 * field(5) + .15 * field(.62) + .19 * field(31)
stamp = Image.new("L", (N, N))
draw = ImageDraw.Draw(stamp)
for line, size, middle in [("M73B1", 162, 177), ("N° 43871   •   1944", 68, 324)]:
    font = ImageFont.truetype("art/OpenSans-CondBold.ttf", size)
    draw.text((N // 2, middle), line, 255, font, anchor="mm")
Path("build").mkdir(exist_ok=True)
np.stack([byte(wood), byte(metal), byte(leather), np.array(stamp)], -1).tofile("build/patina.rgba")
