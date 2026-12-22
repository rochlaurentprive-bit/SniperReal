"""Sweep the region's sunlight through terrain, buildings and porous crowns.

Each packed slice is a horizontal XZ plane. Grey denotes clear air, lower
values encode cool shade in mist, higher ones encode direct illumination.
"""
from pathlib import Path
import json
import sys

import numpy as np
from scipy import ndimage as ndi


SIZE = 384
STEP = 1.25
PLANES = 24
BOTTOM = -4.
DZ = 1.25


def bake(folder, zone):
    layout = json.loads((folder / f"region{zone}.json").read_text())
    terrain = np.fromfile(folder / f"heights{zone}.bin", "<f4").reshape(256, 256)
    axis = ((np.arange(SIZE, dtype=np.float32) + .5) - SIZE / 2) * STEP
    z, x = np.meshgrid(axis, axis, indexing="ij")
    ground = ndi.map_coordinates(terrain, [(z+255)/2, (x+255)/2], order=1)
    heights = BOTTOM + DZ*(np.arange(PLANES, dtype=np.float32)+.5)
    opacity = np.zeros((PLANES, SIZE, SIZE), np.float32)
    for left, bottom, near, right, top, far in layout["blocks"]:
        if min(right-left, far-near) < .6:
            continue
        # Include the roof silhouette for masonry volumes.
        if min(right-left, far-near) > 3.5:
            top += 1.2
        x0, x1, z0, z1 = np.searchsorted(axis, [left, right, near, far])
        y0, y1 = np.searchsorted(heights, [bottom-.5, top])
        opacity[y0:y1,z0:z1,x0:x1] = 1
    for px, py, pz, h, trunk in layout["forest"]:
        # Broad crowns are rounded. Conifers taper toward their tips.
        broad = trunk/h > .014
        r = h*(.30 if broad else .164)
        l, u, a, b = np.searchsorted(axis, [px-r, px+r, pz-r, pz+r])
        if l >= u or a >= b:
            continue
        radius = np.hypot(axis[None,l:u]-px, axis[a:b,None]-pz)
        t = ((heights-py)/h)[:,None,None]
        width = r * (np.sqrt(np.maximum(0, 1-((t-.64)/.36)**2)) if broad else (1.1-t))
        leafy = np.clip((width-radius)/.65+.5,0,1) * (t>.18) * (t<1) * (width>.01)
        trunk_mask = np.clip(.35+trunk-radius,0,1) * (t>=0) * (t<.65)
        branch = opacity[:,a:b,l:u]
        np.maximum(branch, (.69*leafy + trunk_mask).clip(0,1), out=branch)
    sx, sy, sz = layout["sun"]
    assert .14 < sy < .9 and np.isclose(sx*sx+sy*sy+sz*sz, 1.)
    field = np.empty_like(opacity)
    beam = np.ones_like(ground)
    # Substeps prevent low-angle light skipping a roof or wall.
    n = int(np.ceil(DZ/(STEP*sy)))
    shift = -sz*DZ/(STEP*sy*n), -sx*DZ/(STEP*sy*n)
    for i in reversed(range(PLANES)):
        alt = heights[i]-ground
        block = np.maximum(opacity[i], (alt<0).astype(np.float32))
        transport = (1-block)**(1/(n*sy))
        for j in range(n):
            beam = ndi.shift(beam, shift, order=1, mode="constant", cval=1.)
            beam *= transport
        density = np.exp(-np.maximum(alt,0)/[10.,7.,14.,8.,12.][zone])
        field[i] = .5+.5*density*(2*beam-1)
    field = ndi.gaussian_filter(field, (.32,.44,.44))
    assert np.isfinite(field).all() and field.min() < .04 and field.max() > .94
    packed = np.rint(field*64).clip(0,63).astype(np.uint8)*4
    print(zone, "shadow", (packed < 90).sum(), "sun", (packed > 164).sum())
    packed.tofile(folder / f"light{zone}.bin")


if __name__ == "__main__":
    for region in range(5):
        bake(Path(sys.argv[1]), region)
