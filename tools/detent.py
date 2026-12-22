"""Synthesize the two contacts of a spring detent in a small metal housing."""
from pathlib import Path
import subprocess

import numpy as np

rate = 48000
rng = np.random.default_rng(1944)
t = np.arange(round(.12 * rate)) / rate
y = np.zeros_like(t)
for start, amplitude in ((.001, .57), (.012, 1.), (.019, .16)):
    x = np.maximum(0., t - start)
    modes = sum(gain * np.sin(2 * np.pi * f * x) * np.exp(-decay * x)
                for f, gain, decay in [(428, .65, 165), (1192, .61, 129),
                                        (2350, .32, 81), (3890, .24, 173)])
    strike = .54 * rng.standard_normal(x.shape) * np.exp(-1490 * x)
    y += amplitude * (1. - np.exp(-11200 * x)) * (modes + strike)

output = Path(__file__).resolve().parents[1] / "sound" / "detent.ogg"
subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(rate),
                "-ac", "1", "-i", "-", "-c:a", "libvorbis", "-q:a", "7", output],
               input=(y * (.84 / np.abs(y).max())).astype("<f4").tobytes(), check=True)
