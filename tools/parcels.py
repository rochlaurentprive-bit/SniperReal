"""Bake field boundaries, planted rows and tramlines in one repeatable RGB mask.
R and G bias the crops, B shades the banks. The game samples once per pixel.
"""
from pathlib import Path
import numpy as np
from scipy.ndimage import gaussian_filter, zoom
from PIL import Image

rng = np.random.default_rng(19440606)
size = 1024


def noise(n):
    return zoom(rng.normal(size=(n, n)), size/n, order=3)


def bake():
    z, x = (np.indices((size, size)) - size/2)*.5
    a = x+.13*z+noise(8)*4+.28*noise(56)
    b = z-.13*x+noise(8)*4+.28*noise(56)
    crops = np.zeros_like(a)
    rows = np.ones_like(a)
    edges = np.ones_like(a)
    # Rows of former strips, irregularly split into adjacent small holdings.
    for i in range(-8, 9):
        col = a/46 - i
        strip = (col>=0)&(col<1)
        if not strip.any():
            continue
        length = rng.uniform(28,79)
        offset = rng.uniform(0,1)
        along = b/length + offset + col*rng.uniform(-.31,.31)
        for j in np.unique(np.floor(along[strip])):
            area = strip & (np.floor(along)==j)
            kind = rng.random()
            crops[area] = kind
            angle = rng.uniform(-.16,.16)+rng.integers(2)*np.pi/2
            u = a[area]*np.cos(angle)+b[area]*np.sin(angle)
            f = (np.cos(2*np.pi*u/rng.uniform(2.,3.9))*.075 if kind>.27 else 0.)
            tracks = np.minimum(abs(u%16-7),abs(u%16-9))
            rows[area] = .9+f-.14*np.exp(-tracks**2/.28)
            dist = np.minimum(abs(col[area]-np.round(col[area]))*46,
                              abs(along[area]-np.round(along[area]))*length)
            edges[area] = 1.-np.exp(-(dist/rng.uniform(.42,1.42))**2)*.70
    crops = np.clip(crops+.11*noise(31)+.063*noise(128),0,1)
    edges = np.clip(edges*(.94+.04*noise(90))+.054*noise(330),.1,1)
    data = np.stack([crops,rows,edges],axis=-1)
    data = gaussian_filter(data, (.58,.58,0))
    return Image.fromarray(np.uint8(np.clip(data*255,0,255)))


if __name__ == "__main__":
    bake().save(Path("art/parcels.png"), optimize=True)
