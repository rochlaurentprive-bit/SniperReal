"""Original mono foley for a sleeve, compacted earth and hard surfaces."""
from pathlib import Path
import subprocess

import numpy as np
from scipy.signal import butter, sosfilt

sr = 48000
rng = np.random.default_rng(1703)
t = np.arange(int(.63 * sr)) / sr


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


write("swing", 2 * band(150, 750) * np.exp(-((t - .06) / .05)**2) +
      band(800, 6000) * (.3 * pulse(.02, .09) + .24 * pulse(.083, .06)))
for hard in [True, False]:
    taps = [0, .115, .191, .228] if hard else [0., .072, .102]
    out = np.zeros_like(t)
    for k, start in enumerate(taps):
        texture = band(650, 8500 if hard else 4300) * pulse(start, .011 + .007 * k)
        body = band(90, 370) * pulse(start, .055)
        note = np.sin(2 * np.pi * t * rng.uniform(1750, 2300)) * pulse(start, .024)
        out += (.54 ** k) * (texture + 4 * body + (.44 if hard else .035) * note)
    for start in rng.uniform(.01, .37, 32):
        out += .18 * band(2700, 9100) * pulse(start, .005) * np.exp(-start * 7)
    write("clack" if hard else "gravel", out)
