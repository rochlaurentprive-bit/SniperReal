"""Chapter and verify the full regional score captured by listen.gd."""
import json
from pathlib import Path
import subprocess
import sys

import numpy as np
from scipy.signal import correlate

from film_levels import level

FRONTS = [
    ("Normandie", "estuaire"), ("Provence", "lavande"), ("Vosges", "sapins"),
    ("Ardennes", "givre"), ("Rhénanie", "acier")
]
SR = 12000
SOUND = Path(__file__).resolve().parents[1] / "sound"


def master(raw, output):
    meta = ";FFMETADATA1\ntitle=Cinq fronts • Suite originale\nartist=Ligne de brume\n"
    for i, (region, name) in enumerate(FRONTS):
        meta += (f"[CHAPTER]\nTIMEBASE=1/1000\nSTART={i*48000}\nEND={(i+1)*48000}\n"
                 f"title={region} • {name.capitalize()}\n")
    loudness, peak = level(raw, "atrim=end=240")
    gain = min(-18 - loudness, -2 - peak)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", raw, "-f", "ffmetadata", "-i", "-",
                    "-map", "0:a:0", "-map_metadata", "1", "-map_chapters", "1",
                    "-t", "240", "-af", f"volume={gain:.2f}dB", "-c:a", "aac", "-b:a", "256k",
                    "-movflags", "+faststart", output], input=meta.encode(), check=True)


def mono(track):
    return np.frombuffer(subprocess.check_output([
        "ffmpeg", "-v", "error", "-xerror", "-i", track, "-map", "0:a:0", "-ac", "1",
        "-ar", str(SR), "-f", "f32le", "-"
    ]), "<f4")


def match(part, stem, second):
    # A one-frame lead is possible when the engine changes the active stream.
    cue = stem[second*SR:(second+5)*SR]
    signal = part[(second-1)*SR:(second+6)*SR]
    corr = correlate(signal, cue, mode="valid")
    start = int(corr.argmax())
    confidence = corr[start] / (np.linalg.norm(cue) * np.linalg.norm(signal[start:start+len(cue)]))
    if abs(start - SR) > .1*SR or confidence < .45:
        raise ValueError((second, start - SR, confidence))
    return confidence


def check(output):
    info = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-show_chapters", "-show_streams", "-of", "json", output]))
    assert len(info["chapters"]) == 5
    assert info["streams"][0]["channels"] == 2
    data = mono(output)
    assert abs(len(data) - SR*240) < SR*.03 and np.isfinite(data).all()
    alert = mono(SOUND / "urgence.ogg")
    for i, (region, name) in enumerate(FRONTS):
        chapter = info["chapters"][i]
        assert float(chapter["start_time"]) == i*48 and region in chapter["tags"]["title"]
        part = data[i*48*SR:(i+1)*48*SR]
        solo = mono(SOUND / (name+".ogg"))
        values = [match(part, solo, 1), match(part, alert, 26), match(part, solo, 40)]
        print(f"{region} • {name} • corrélations début, contact, retour", np.round(values, 3))
    loudness, peak = level(output)
    assert -21 <= loudness <= -17 and peak < -1
    print(f"Suite • 240 s • stéréo • {loudness} LUFS • crête {peak} dBTP")


if __name__ == "__main__":
    if len(sys.argv) == 3:
        master(*map(Path, sys.argv[1:]))
    check(Path(sys.argv[-1]))
