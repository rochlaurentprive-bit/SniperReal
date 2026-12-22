"""One offline movie and a five-region contact sheet for touch or gamepad."""
import base64
import json
from pathlib import Path
import sys

from check_valley_film import REGIONS, records
from landscape_report import image


def build(folder, output):
    rows = records(folder)
    frames = []
    for src in sorted(folder.glob("val-???.png")):
        n = int(src.stem[-3:])
        row = rows[n]
        frames.append([n, int(row["Mission"]), round(float(row["Vie"])), int(row["Étape"]),
                       round(float(row["Angle"]), 1), image(folder, src.stem)])
    assert len(frames) == 75
    assert all(sum(1 for f in frames if f[0]//120 == z) == 15 for z in range(5))
    clip = base64.b64encode((output/"La-lumiere-des-vallees.mp4").read_bytes()).decode()
    template = Path(__file__).with_suffix(".html").read_text(encoding="utf8")
    page = (template.replace("REGIONS", json.dumps(REGIONS, ensure_ascii=False))
            .replace("FRAMES", json.dumps(frames)).replace("MOVIE", clip))
    (output/"Projection.html").write_text(page, encoding="utf8")


if __name__ == "__main__":
    build(*map(Path,sys.argv[1:]))
