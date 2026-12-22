"""Render the five field sheets offline from tools/chart_survey.gd measurements."""
from pathlib import Path
import json
import sys
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter

N = 1024
scale = N / 390
axis = (np.arange(N) + .5) / scale - 195
x, z = np.meshgrid(axis, axis)
out = Path("art/charts")
out.mkdir(exist_ok=True)
parcel = Image.open("art/parcels.png").convert("RGB")
a = ((axis / 512 + .5) * parcel.width).astype(int)
fields = np.asarray(parcel)[a[:, None], a].astype(float) / 255


def draw(zone, source):
    blocks, trees, heights, bends = json.loads(source.read_text())
    rng = np.random.default_rng(840 + zone)
    h = np.asarray(Image.fromarray(np.float32(heights)).resize((N, N), Image.Resampling.BICUBIC))
    dy, dx = np.gradient(h)
    base = [[232, 215, 169], [241, 214, 169], [221, 211, 174],
            [223, 225, 202], [227, 203, 165]][zone]
    color = base + (dx + dy)[:, :, None] * 248
    color += (fields[:, :, 0:1] - .5) * [40, 12, 14] + (fields[:, :, 1:2] - .5) * 13
    canopy = Image.new("L", (N, N))
    pen = ImageDraw.Draw(canopy)
    dots = []
    for u, v, size, conifer in trees:
        px, py = (u + 195) * scale, (v + 195) * scale
        r = size * scale * .48
        pen.ellipse((px - r, py - r, px + r, py + r), fill=230)
        dots.append((px, py, max(2., r * .24), conifer))
    forest = gaussian_filter(np.asarray(canopy, float), 7) / 255
    color -= forest[:, :, None] * [60, 29, 20]
    # Contours spaced one metre apart, heavier on every fifth metre.
    grade = np.hypot(dx, dy).clip(.007, .15)
    stroke = np.abs(h - np.rint(h)) / grade
    color -= (np.clip(1.24 - stroke, 0, 1) * (1 + .64 * (np.rint(h) % 5 == 0)))[:, :, None] * [35, 53, 49]
    b = np.interp(axis, np.arange(-195, 196), bends)
    road = np.minimum(abs((x + 60) % 120 - 60 + b[:, None]), abs((z + 60) % 120 - 60 + b))
    color[road < 2.42] = [131, 79, 54]
    color[road < 1.8] = [255, 230, 176]
    color[road < .45] = [208, 126, 81]
    sheet = Image.fromarray(color.clip(0, 255).astype("uint8"))
    pen = ImageDraw.Draw(sheet)
    for u, v, r, conifer in dots:
        ink = "#3f563d"
        if conifer:
            pen.polygon([(u, v-r*1.6), (u+r, v+r*.65), (u-r, v+r*.65)], fill=ink)
        else:
            pen.ellipse((u-r, v-r*1.3, u+r, v+r*.5), outline=ink, width=1)
            pen.line((u-r*.6, v, u+r*.3, v+r*.25), fill=ink)
        pen.line((u, v, u, v+r*1.4), fill=ink, width=1)
    for u, v, w, d, height in blocks:
        p, q = (u + 195) * scale, (v + 195) * scale
        pen.rectangle((p, q, p + max(w * scale, 1), q + max(d * scale, 1)),
                      fill="#904c37" if height > 2 else "#756b51", outline="#432f26")
    # Toning, folds and paper fibres.
    noise = rng.normal(0, 6., (N, N))
    noise += gaussian_filter(noise, 11) * 26
    for coord in (x, z):
        r = (coord + 65) % 130 - 65
        noise += 10 * np.exp(-abs(r - 1)) - 21 * np.exp(-abs(r))
        noise -= (coord / 195) ** 8 * 12
    data = np.asarray(sheet) + noise[:, :, None]
    Image.fromarray(data.clip(0, 255).astype("uint8")).save(out / f"{zone}.jpg", quality=91)


if __name__ == "__main__":
    for i in range(5):
        draw(i, Path(sys.argv[1]) / f"zone{i}.json")
