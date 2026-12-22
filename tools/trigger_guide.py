"""Build a self-contained input guide from engine captures and yaw measurements."""
import csv
import json
from pathlib import Path
import sys

from relief_gallery import jpg


def build(root, dest):
    captures = {}
    for name, z, frames in [("stick", 0, (45, 105, 146)), ("touch", 15, (45, 105, 59, 146))]:
        captures[name] = [jpg(root / f"front{z}/ear-{frame:03d}.png") for frame in frames]
    captures["settings"] = jpg(root / "layout/detente.png")
    with (root / "Sensibilite.csv").open(encoding="utf-8") as f:
        rows = list(csv.reader(f))[1:]
    assert len(rows) == 300
    table = {}
    for device, hz, zoom, dead, gain, angle, ratio in rows:
        assert abs(float(ratio)-int(gain)) < .001
        key = "-".join([device, zoom, dead, gain])
        if key in table:
            assert abs(table[key]-float(angle)) < .0001
        table[key] = float(angle)
    template = Path(__file__).with_name("trigger_guide.html").read_text(encoding="utf-8")
    dest.write_text(template.replace("CAPTURES", json.dumps(captures))
                    .replace("ROTATIONS", json.dumps(table)), encoding="utf-8")
    print("Guide • 8 images, 300 mesures et", len(table), "configurations")


if __name__ == "__main__":
    build(*map(Path, sys.argv[1:]))
