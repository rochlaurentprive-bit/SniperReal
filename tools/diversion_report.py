"""Make a portable replay from two simulated patrols and the gameplay stills."""
import base64
import io
import json
from pathlib import Path
import sys

from PIL import Image


def encode(path):
    with Image.open(path) as frame:
        out = io.BytesIO()
        frame.convert("RGB").save(out, "JPEG", quality=88, subsampling=0)
    return "data:image/jpeg;base64," + base64.b64encode(out.getvalue()).decode()


def main(folder, shots, output):
    record = json.loads((folder / "map.json").read_text())
    a, b = record["runs"]
    if (len(a) != 432 or len(b) != 432 or any(x[0] != y[0] or x[5] != y[5]
            for x, y in zip(a, b, strict=True)) or a[:record["impact"]] != b[:record["impact"]]):
        raise ValueError("Les deux parcours ne correspondent pas.")
    record["photos"] = [encode(shots / f"diversion-{n:03}.png") for n in record["stills"]]
    template = Path(__file__).with_name("diversion.html").read_text()
    output.write_text(template.replace("/*RECORD*/null", json.dumps(record)))
    print(len(a), "images par simulation,", len(record["photos"]), "captures")


if __name__ == "__main__":
    main(*(Path(arg) for arg in sys.argv[1:]))
