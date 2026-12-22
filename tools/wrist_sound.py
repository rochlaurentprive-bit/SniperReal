"""Short stereo cues for the left sleeve and the glove settling on the wooden stock."""
import subprocess

import numpy as np
from scipy.signal import butter, sosfilt

rate = 44100
rng = np.random.default_rng(19440819)
t = np.arange(int(.48 * rate)) / rate


def band(lo, hi):
    sos = butter(3, [lo, hi], fs=rate, btype="bandpass", output="sos")
    f = sosfilt(sos, rng.standard_normal(len(t)))
    return f / f.std()


for back, name in enumerate(["manche", "prise"]):
    fabric = .32 * band(210, 650) + .125 * band(900, 3200) + .026 * band(4200, 6900)
    motion = np.exp(-((t - (.088 if back else .19)) / .084) ** 2)
    motion += .57 * np.exp(-((t - (.176 if back else .094)) / .048) ** 2)
    rub = fabric * motion * (.65 + .28 * band(5, 38))
    # Dry contact, low stock resonance and brief vibration of the metal case.
    elapsed = np.maximum(t - (.233 if back else .025), 0.)
    contact = (1 - np.exp(-elapsed * 1600)) * np.exp(-elapsed * 43)
    rub += contact * (.62 * band(130, 350) + .44 * np.sin(2 * np.pi * 183 * elapsed))
    for f in [1530, 2722]:
        rub += .084 * np.sin(2 * np.pi * f * elapsed) * np.exp(-elapsed * 32)
    rub = np.tanh(rub) * np.minimum(t * 125, 1)
    right = .62 * np.roll(rub, 9)
    stereo = np.stack([rub, right], axis=1).astype("<f4")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(rate),
                    "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", "5",
                    f"sound/{name}.ogg"], input=stereo.tobytes(), check=True)
