"""Wingbeat and wicker latch for Ligne de brume. No recorded samples."""
from pathlib import Path
import numpy as np
from scipy.signal import butter, sosfilt
import subprocess

rate = 48000
rng = np.random.default_rng(1944)
t = np.arange(int(rate * 2.6)) / rate
track = np.zeros_like(t)


def rustle(lo, hi):
    b = butter(3, [lo, hi], fs=rate, btype="band", output="sos")
    n = sosfilt(b, rng.normal(size=t.size))
    return n / n.std()


for onset, start, strength in [(0, 720, .48), (.055, 2160, .28), (.288, 350, .43)]:
    u = np.maximum(0., t - onset)
    track += (np.sin(u * start * 6.28) + .48 * rustle(720, 6400)) * (u > 0) * strength * np.exp(-u * 72)
# A double rustle on each cycle. The pigeon accelerates away from the listener.
for i in range(14):
    start = .374 + i / 6.6
    u = t - start
    envelope = np.exp(-((u - .032) / .024) ** 2) + .32 * np.exp(-((u - .117) / .022) ** 2)
    layer = .26 * rustle(72, 285) + .12 * rustle(570, 1880) + .065 * rustle(3200, 8100)
    track += envelope * layer * np.exp(-.18 * i)
track = np.tanh(track * 1.7) * .89
target = Path(__file__).resolve().parents[1] / 'sound/plumes.ogg'
subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'f32le', '-ar', str(rate),
                '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '6', str(target)],
               input=track.astype('<f4').tobytes(), check=True)
