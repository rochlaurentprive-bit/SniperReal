"""Original two-curtain mechanical shutter."""
from pathlib import Path
import subprocess

import numpy as np
from scipy.signal import butter, sosfilt

sr = 48000
rng = np.random.default_rng(1830)
t = np.arange(int(.32 * sr)) / sr


def band(lo, hi):
    noise = rng.standard_normal(t.shape)
    return sosfilt(butter(3, (lo, hi), "band", fs=sr, output="sos"), noise)


def pulse(start, length):
    age = np.maximum(0, t - start)
    return (1 - np.exp(-age * 7500)) * np.exp(-age / length)


def write(key, wave):
    path = Path("sound") / f"{key}.ogg"
    buf = wave * (.85 / np.max(np.abs(wave)))
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-f", "f32le",
                    "-ar", str(sr), "-ac", "1", "-i", "-", "-c:a", "libvorbis",
                    "-q:a", "7", path], input=buf.astype("<f4").tobytes(), check=True)


out = np.zeros_like(t)
for start, weight in [(0., .74), (.022, .36), (.087, 1.), (.097, .28)]:
    latch = band(1800, 9900) * pulse(start, .008)
    body = band(250, 1200) * pulse(start, .018)
    spring = np.sin(2 * np.pi * t * 2350) * pulse(start, .025)
    out += weight * (latch + 2.8 * body + .15 * spring)
write("shutter", out + .3 * band(1400, 5600) * pulse(.025, .045))
