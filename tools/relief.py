"""Bake three periodic terrain profiles per front for the distant 3D slopes.
Radii, elevation and sun directions are tied to relief.gd and scenery.gd.
Run from project root with NumPy, SciPy and Pillow.
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, map_coordinates, maximum_filter1d

OUT = Path("art/relief")
WIDTH = 4096
# Profile height in pixels, radius in metres. Half a texel per end is padding.
LAYERS = [(128, 465), (160, 760), (224, 1220)]
# Angular relief per front, slope roughness, evergreen fraction, sun and palette.
# Shadow, sunlit ground, high rocks, haze.
PROFILES = [
    ((.045, .083, .110), .36, .18, 14, -161, "3c493d", "9c985a", "dbba85", "c5b398"),
    ((.064, .123, .206), .81, .25, 52, 58, "494b46", "a69265", "e5ceb2", "bbced5"),
    ((.081, .134, .191), .61, .90, 18, 139, "202f34", "707047", "ba9475", "a5b4b7"),
    ((.063, .112, .163), .49, .83, 9, -77, "2a3749", "617687", "e3c8bf", "8396ad"),
    ((.049, .085, .126), .51, .38, 12, 153, "383339", "8d7253", "d8a37c", "b09888")
]


def rgb(code):
    return np.array(list(bytes.fromhex(code)), dtype=np.float32)


def mix(a, b, t):
    return a+(b-a)*np.clip(t, 0, 1)[..., None]


def noise(rng, x, y, sx, sy):
    # Periodic cubic value noise. Both axes wrap, including all octaves.
    knots = rng.standard_normal((sy, sx), dtype=np.float32)
    return map_coordinates(knots, [y*sy, x*sx], mode="grid-wrap", order=3)


def ridge(region, band):
    height, radius = LAYERS[band]
    spans, rough, pine, elevation, azimuth, shade, lit, rock, haze = PROFILES[region]
    rng = np.random.default_rng(1944 + region*101 + band)
    x = np.arange(WIDTH, dtype=np.float32)[None, :]/WIDTH
    depth = 240
    y, x = np.broadcast_arrays(np.arange(depth, dtype=np.float32)[:, None]/depth, x)
    azimuth = np.deg2rad(azimuth)
    elevation = np.deg2rad(elevation)
    # A polar height field. Warp the watershed before cutting small gullies.
    u = x + .004*noise(rng, x, y, 16, 2)+.0017*noise(rng, x, y, 48, 4)
    v = y + .058*noise(rng, x, y, 10, 2)
    base = noise(rng, u, v, 12, 2)*.27 + noise(rng, u, v, 28, 3)*.13
    spurs = np.zeros_like(u)
    for i in range(6):
        wave = noise(rng, u, v, 44<<i, 3<<i)
        spurs += (.62-np.abs(wave))*(.23*.57**i)
    crown = np.exp(-((v-.64)/.36)**2)
    profile = spans[band]*np.clip(.89 + base + rough*spurs, .26, 1.42)
    ground = crown*(profile + .042)-.042
    h = ground*radius
    a = x*np.pi*2
    dr = radius*.46/depth
    dx = radius*np.pi*2/WIDTH
    slope = np.gradient(h, axis=0)/dr
    side = (np.roll(h, -1, axis=1)-np.roll(h, 1, axis=1))/(2*dx)
    norm = np.sqrt(1 + side**2 + slope**2)
    # Godot directional light points along local -Z.
    diffuse = (np.sin(elevation)+np.cos(elevation)*(
        np.cos(a + azimuth)*slope-np.sin(a + azimuth)*side))/norm
    occlusion = np.clip((h-gaussian_filter(h, (6, 9), mode="wrap"))/dx, -1., .3)
    sun = np.clip(.12 + diffuse*.99 + .18*occlusion, 0, 1)
    grain = rng.standard_normal(x.shape, dtype=np.float32)
    grove = noise(rng, u, v, 65, 6)+.48*noise(rng, u, v, 174, 15)+.18*grain
    leaves = np.clip(grove*1.9 + .85 + pine*.65, 0, 1)
    floor = mix(rgb(shade), rgb(lit), sun)
    stone = np.clip(1.-1./norm, 0, 1)
    cliffs = np.clip((stone-.21)*3.8 + .25*grain, 0, 1)
    if region == 1:
        cliffs = np.maximum(cliffs, np.clip((ground-.085)*13 + .21*grove + .16*grain, 0, 1))
        leaves *= 1.-cliffs
    if region == 3:
        snow = np.clip(.79-.49*leaves + .06*grain-.4*stone + .58*band/2, 0, 1)
        ice = mix(rgb("889dbb"), rgb(rock), sun)
        floor = mix(floor, ice, snow)
    else:
        floor = mix(floor, rgb(rock), cliffs*(.18 + .76*sun))
    forest = mix(rgb(shade)*.82, rgb(lit)*.78, sun)
    if region == 3:
        forest += np.maximum(0., grain[..., None])*25.
    colour = mix(floor, forest, leaves*.86)
    colour *= np.clip(1.+.052*grain[..., None]+.12*occlusion[..., None], .58, 1.24)
    # Project each radial column from the valley. The nearest visible
    # crossing of a screen row wins, with colours interpolated along slopes.
    top = height-1
    lines = 20 + ground*650
    mono = np.maximum.accumulate(lines, axis=0)
    idx = np.arange(WIDTH)
    output = np.zeros((height, WIDTH, 4), np.uint8)
    # Sparse clusters of broadleaf crowns and narrow conifers on the skyline.
    crest = mono[-1]
    tip = np.argmax(lines, axis=0)
    forest_at_top = leaves[tip, idx]
    extent = np.clip((6.+rng.normal(0, 1.7, WIDTH))*650/radius, 1, 14)
    tall = extent*(.36 + .64*forest_at_top)
    if region == 1:
        tall *= np.clip(1.5-crest/105, .13, 1.)
    trees = np.where(rng.random(WIDTH) < pine, tall, maximum_filter1d(tall*.67, 5, mode="wrap"))
    # Close comb-like gaps and vary the density of stands over the skyline.
    stands = np.clip(.72 + .43*noise(rng, x[:1], y[:1], 83, 2)[0], .16, 1.)
    trees *= stands
    trees = np.maximum(trees, maximum_filter1d(trees, 3, mode="wrap")*.56)
    treeline = crest + trees
    assert treeline.max() < height-3, (region, band, treeline.max())
    # Search all columns in parallel.
    for row in range(height):
        lo = np.zeros(WIDTH, np.int32)
        hi = np.full(WIDTH, depth-1, np.int32)
        for _ in range(8):
            mid = (hi + lo)//2
            left = mono[mid, idx] < row
            lo = np.where(left, mid, lo)
            hi = np.where(left, hi, mid)
        t = (row-lines[lo, idx])/np.maximum(.01, lines[hi, idx]-lines[lo, idx])
        col = mix(colour[lo, idx], colour[hi, idx], t)
        canopy = forest[tip, idx]*(.83 + .19*rng.random((WIDTH, 1)))
        canopy = mix(canopy, colour[tip, idx], .34*(1.-stands))
        col = mix(col, canopy, (row-crest + 1.)*.64)
        # Aerial perspective and valley mist are stronger on the far slopes.
        veil = (.23, .49, .70)[band]+.25*np.exp(-max(0, row-20)/27)
        col = mix(col, rgb(haze), np.full(WIDTH, veil))
        output[top-row, :, :3] = np.clip(col, 0, 255).astype(np.uint8)
        output[top-row, :, 3] = np.uint8(np.clip(treeline-row + .5, 0, 1)*255)
    print(region, band, round(float(crest.mean()), 2), round(float(treeline.max()), 2), flush=True)
    output[output[:, :, 3] == 0] = 0
    return output


def bake():
    OUT.mkdir(parents=True, exist_ok=True)
    for r in range(5):
        image = np.vstack([ridge(r, b) for b in range(3)])
        Image.fromarray(image).save(OUT/f"front_{r}.png", compress_level=4)
    x, y = np.meshgrid(np.arange(256, dtype=np.float32)/256, np.arange(256, dtype=np.float32)/256)
    rng = np.random.default_rng(19441118)
    n = sum(noise(rng, x, y, 4<<i, 4<<i)*.54**i for i in range(5))
    Image.fromarray(np.uint8(np.clip(130 + n*54, 0, 255))).save(OUT/"haze.png")


if __name__ == "__main__":
    bake()
