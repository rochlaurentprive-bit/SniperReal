"""Mix the five in-engine opening shots for a 5.1 cinema track (FL FR FC LFE BL BR)."""
from pathlib import Path
import re
import subprocess
import sys

import numpy as np
from scipy.io.wavfile import write
from scipy.signal import butter, sosfilt

root = Path(__file__).resolve().parents[1]
camera = (root / "cinema.gd").read_text()
shot = float(re.search(r"^const REVEAL = ([\d.]+)", camera, re.MULTILINE)[1])
sr = 48000
length = round(5 * shot * sr)
mix = np.zeros((length, 6))


def asset(name):
    data = subprocess.check_output([
        "ffmpeg", "-v", "error", "-i", str(root / "sound" / (name + ".ogg")),
        "-ar", str(sr), "-ac", "2", "-f", "f32le", "-",
    ])
    return np.frombuffer(data, "<f4").reshape(-1, 2)


def add(signal, t, channel, gain):
    offset = round(t * sr)
    if offset >= length:
        return
    samples = (signal * gain)[:length - offset]
    mix[offset:offset + len(samples), channel] += samples


def low(signal, hz):
    return sosfilt(butter(3, hz, fs=sr, output="sos"), signal)


music = asset("veille")[sr * 18:]
wind = asset("air")
for side in range(2):
    add(music[:, side], 0, side, .7)
    add(wind[:, side], 0, side, .16)
    add(wind[::-1, side], 0, side + 4, .22)
    add(music[:, side], .092 + .015 * side, side + 4, .14)
add(low(music.mean(axis=1), 95), 0, 3, .43)
add(music.mean(axis=1), 0, 2, .28)

# Follow the Normandy flypast across the front, with delayed hillside reflections.
engine = asset("transport")[:round(shot * sr), 0]
u = np.linspace(0., 1., len(engine))
engine = engine * np.clip((1. - u) * 4., 0., 1.)
add(engine, 0, 0, .66 * np.cos(u * np.pi / 2))
add(engine, 0, 1, .66 * np.sin(u * np.pi / 2))
add(engine, 0, 2, .27 * np.sin(u * np.pi))
add(low(engine, 105), 0, 3, .41)
add(low(engine, 980), .19, 4, .17 * (1. - u))
add(low(engine, 790), .28, 5, .21 * u)

thunder = asset("thunder")[:, 0]
for i in range(1, 5):
    side = i % 2
    time = i * shot + .13
    add(thunder, time, side, .37)
    add(low(thunder, 100), time, 3, .48)
    add(thunder, time + .065, 2, .17)
    add(low(thunder, 1100), time + .18, 5 - side, .35)
    add(low(thunder, 1800), time + .36, side + 4, .19)

report = asset("shot")[:, 0]
for i in (2, 3, 4):
    time = i * shot + .96
    add(report, time, 4 + i % 2, .16)
    add(low(report, 1300), time + .16, 2, .11)
    add(report, time + .31, 1 - i % 2, .06)

ramp = np.arange(length)
mix *= np.minimum(1, np.minimum(ramp / 4800, ramp[::-1] / 31000))[:, None]
mix /= np.abs(mix).max() * 1.15
print("duration", length / sr, "channel RMS", np.sqrt(np.mean(mix * mix, axis=0)))
write(sys.argv[1], sr, (mix * 32767).astype("<i2"))
