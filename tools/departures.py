"""Check, chapter and publish eight isolated Godot players. No audio libraries
or external media are needed to play the finished HTML document.
"""
import base64
import io
import json
from pathlib import Path
import subprocess
import sys

import numpy as np
from scipy.io.wavfile import write
from scipy.signal import correlate, resample_poly

from film_levels import level
from landscape_report import image

RATE = 48000
LENGTH = 7 * RATE
NAMES = ["Normandie", "Provence", "Vosges", "Ardennes", "Rhénanie", "Formation"]
KEYS = ["estuaire", "lavande", "sapins", "givre", "acier", "courrier"]
SOUND = Path(__file__).resolve().parents[1] / "sound"


def decode(path):
    data = subprocess.check_output(["ffmpeg", "-v", "error", "-xerror", "-i", path,
                                    "-map", "0:a:0", "-ac", "2", "-ar", str(RATE), "-f", "f32le", "-"])
    return np.frombuffer(data, dtype="<f4").reshape(-1, 2)


def check_music(pcm):
    offsets = []
    for track, key in zip(pcm[:6], KEYS, strict=True):
        ref = decode(SOUND / f"coda_{key}.ogg")
        assert abs(len(ref)-6.75*RATE) <= 256
        src = ref[RATE//4:6*RATE].mean(axis=1)
        mono = track.mean(axis=1)
        correlation = correlate(mono, src, mode="valid")
        start = int(correlation.argmax())
        score = correlation[start] / (np.linalg.norm(src)*np.linalg.norm(mono[start:start+len(src)]))
        delta = start - RATE//4
        offsets.append(delta)
        print(f"{key} • retard {delta/48:.1f} ms • corrélation {score:.4f}")
        assert score > .91 and abs(delta) < .15*RATE and np.std(track[:, 0]-track[:, 1]) > .001
    assert max(offsets)-min(offsets) < RATE/24 + 50
    return offsets


def align(data):
    # The offline audio callback can precede the next encoded video frame.
    # Recover each note attack from the contiguous PCM before splitting.
    tracks = data[:8*LENGTH].reshape(8, LENGTH, 2).copy()
    offsets = check_music(tracks)
    for i, delay in enumerate(offsets):
        start = max(0, i * LENGTH + delay)
        duration = round(RATE * 6.75)
        tracks[i, :duration] = data[start:start+duration]
        tracks[i, duration:] = 0
    tracks[:, :240] *= np.linspace(0, 1, 240)[None, :, None]
    tracks[:, -960:] *= np.linspace(1, 0, 960)[None, :, None]
    return tracks


def check_flight(pcm):
    crossings = []
    for track, key in zip(pcm[6:], ["avion de tête", "ailier"], strict=True):
        levels = 10*np.log10(np.mean(track.reshape(70, RATE//10, 2)**2, axis=1)+1.e-14)
        diff = levels[:, 1]-levels[:, 0]
        sounding = np.where(levels.max(axis=1) > -46)[0]
        turn = next(i for i in sounding if diff[i] < 0)
        crossings.append(turn)
        print(f"{key} • droite {max(diff[sounding]):.1f} dB • gauche {-min(diff[sounding]):.1f} dB • passage {turn/10:.1f} s")
        assert max(diff[sounding]) > 3 and min(diff[sounding]) < -3
    assert crossings[1] - crossings[0] >= 3


def master(pcm, path):
    suite = np.concatenate([*(pcm[:5]+pcm[5]), pcm[6]+pcm[7]])
    suite = suite * (.72 / np.abs(suite).max())
    meta = ";FFMETADATA1\nartist=Ligne de brume\ntitle=Les voix du retour\n"
    for i, name in enumerate(NAMES):
        meta += f"[CHAPTER]\nTIMEBASE=1/1000\nSTART={7000*i}\nEND={7000*(i+1)}\ntitle={name}\n"
    wav = io.BytesIO()
    write(wav, RATE, (suite * 32767).astype("<i2"))
    # One input through stdin, the other from a temporary metadata file.
    import tempfile
    with tempfile.TemporaryDirectory() as folder:
        chapters = Path(folder) / "chapters.txt"
        chapters.write_text(meta, encoding="utf8")
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", "-", "-f", "ffmetadata", "-i", chapters,
                        "-map", "0:a:0", "-map_metadata", "1", "-map_chapters", "1", "-c:a", "aac",
                        "-b:a", "256k", "-movflags", "+faststart", path], input=wav.getvalue(), check=True)
    info = json.loads(subprocess.check_output(["ffprobe", "-v", "error", "-show_chapters",
                                               "-show_streams", "-of", "json", path]))
    assert info["streams"][0]["channels"] == 2
    actual = decode(path)
    assert abs(len(actual)-len(suite)) < 1024 and np.max(np.abs(actual)) < 1
    for i, (chapter, name) in enumerate(zip(info["chapters"], NAMES, strict=True)):
        assert chapter["tags"]["title"] == name and float(chapter["start_time"]) == 7*i
        segment = slice(i*LENGTH, (i+1)*LENGTH)
        score = np.corrcoef(suite[segment].flatten(), actual[segment].flatten())[0, 1]
        assert score > .97, (name, score)
    volume, peak = level(path)
    print(f"Suite • 6 chapitres • 42 s • {volume} LUFS • crête {peak} dBTP")
    assert -27 <= volume <= -12 and peak < -1


def wav_data(track):
    wav = io.BytesIO()
    write(wav, RATE//2, (resample_poly(track, 1, 2, axis=0)*32767).clip(-32767,32767).astype("<i2"))
    return base64.b64encode(wav.getvalue()).decode("ascii")


def page(pcm, folder, path):
    photos = [image(folder / "signaux", f"signal-{i*65+45:03d}") for i in range(5)]
    photos.append(image(folder / "finale", "route-670"))
    template = Path(__file__).with_name("departures.html").read_text(encoding="utf8")
    stems = [wav_data(part) for part in pcm]
    body = template.replace("__IMAGES__", json.dumps(photos)).replace("__STEMS__", json.dumps(stems))
    path.write_text(body, encoding="utf8")


if __name__ == "__main__":
    raw, dest = map(Path, sys.argv[1:3])
    data = decode(raw)
    assert len(data) >= 8*LENGTH and np.isfinite(data).all() and np.abs(data).max() < .99
    tracks = align(data)
    check_flight(tracks)
    master(tracks, dest / "Retour.m4a")
    if "--page" in sys.argv:
        page(tracks, raw.parent, dest / "Ecoute.html")
