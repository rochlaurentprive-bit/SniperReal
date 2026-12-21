"""Short mechanical cues. Generate from the repository root with NumPy and FFmpeg."""
import subprocess

import numpy as np

rate = 44100
rng = np.random.default_rng(1903)
for name, length, strokes in [
    ("lift", .28, [(0, 410, .8), (.088, 225, .55), (.17, 970, .31)]),
    ("seat", .22, [(0, 1480, .52), (.024, 298, .9), (.06, 2270, .15)]),
    ("latch", .32, [(0, 301, .69), (.122, 163, .95), (.148, 960, .58)]),
]:
    t = np.arange(int(length * rate)) / rate
    sound = np.zeros(len(t))
    for delay, freq, gain in strokes:
        x = np.maximum(t - delay, 0)
        tick = sum(np.sin(2 * np.pi * x * freq * n) / n for n in (1, 2.33, 4.85))
        hiss = np.diff(rng.normal(size=len(t)), prepend=0)
        sound += gain * (tick * .47 + hiss * .25) * np.exp(-x * 49) * (x > 0)
    subprocess.run(
        ["ffmpeg", "-loglevel", "error", "-y", "-f", "f32le", "-ar", str(rate),
         "-ac", "1", "-i", "-", "-c:a", "libvorbis", "-q:a", "5", f"sound/{name}.ogg"],
        input=np.tanh(sound).astype("<f4").tobytes(), check=True,
    )
