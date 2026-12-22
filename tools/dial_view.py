"""Package an offline thumb/stick exercise from two real film sequences."""
from base64 import b64encode
import csv
import json
from pathlib import Path
import subprocess
import sys

from piste import compact


def sequence(directory, name, start, stop):
    with (directory / (name + ".csv")).open(encoding="utf8") as stream:
        rows = list(csv.DictReader(stream))
    assert len(rows) == 240
    raw = subprocess.check_output([
        "ffmpeg", "-v", "error", "-i", directory / (name + ".mp4"),
        "-vf", f"trim=start_frame={start}:end_frame={stop},setpts=PTS-STARTPTS", "-q:v", "3",
        "-fps_mode", "passthrough", "-f", "image2pipe", "-c:v", "mjpeg", "-"
    ])
    pictures = raw.split(b"\xff\xd9")
    assert len(pictures) == stop - start + 1 and not pictures[-1]
    result = []
    for i, data in enumerate(pictures[:-1], start):
        assert data.startswith(b"\xff\xd8") and int(rows[i]["Image"]) == i
        power = float(rows[i]["Consigne"])
        if result and power == result[-1][0] and power != 10:
            continue
        if result and result[-1][0] == power == 10:
            result.pop()
        result.append([power, float(rows[i]["Champ"]), i,
                       b64encode(data + b"\xff\xd9").decode("ascii")])
    assert result[0][0] == 6 and result[-1][0] == 10
    return result


if __name__ == "__main__":
    root = Path(sys.argv[1])
    source = Path(__file__).with_name("dial_view.html").read_text(encoding="utf8")
    data = [sequence(root, "Ardennes-16", 83, 118), sequence(root, "Vosges-11", 87, 120)]
    (root / "Lunette.html").write_text(source.replace("/*SEQUENCES*/[]", json.dumps(data)), encoding="utf8")
    print("Vues extraites", *map(len, data))

    chapters = [(0, "Ardennes · Manette"), (84, "Réglage avec R3"), (144, "Retour au centre"),
                (240, "Vosges · Tactile"), (328, "Glissement sur Zoom"), (383, "Fin du geste")]
    compact(root / "Ardennes-16.mp4", root / "Vosges-11.mp4", root / "La-bague.mp4",
            title="La bague de la lunette", chapters=chapters, first=10)
    print("480 images, six chapitres, stéréo")
