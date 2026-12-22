"""Synthesize the short strike, burn and dying crackles of the rescue signal."""
from pathlib import Path
import subprocess
import numpy as np
from scipy.signal import butter, sosfilt


def generate():
    rate = 48000
    rng = np.random.default_rng(19440606)
    t = np.arange(int(rate * 2.48)) / rate

    def noise(lo, hi):
        white = rng.normal(size=len(t))
        x = sosfilt(butter(3, [lo, hi], btype="band", fs=rate, output="sos"), white)
        return x / np.std(x)

    burn = noise(170, 920) * .47 + noise(1350, 5400) * .55
    pulse = .8 + .12 * np.sin(t * 37) + .14 * np.sin(t * 59) + .08 * np.sin(t * 244)
    sound = burn * pulse * (1 - np.exp(-t * 55)) * np.minimum(1., (2.48 - t) * 2.8)
    sound += (noise(65, 340) * 3.8 + noise(1300, 6500)) * np.exp(-t * 15)
    for t0 in np.r_[0, rng.uniform(.06, 2.23, 83)]:
        i = int(t0 * rate)
        a = t[:1650]
        spark = rng.normal(size=len(a)) + .75 * np.sin(2 * np.pi * rng.uniform(950, 4600) * a)
        sound[i:i+len(a)] += rng.uniform(.6, 3.3) * np.exp(-a * rng.uniform(170, 600)) * spark
    out = Path(__file__).resolve().parents[1] / "sound" / "beacon.ogg"
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(rate), "-ac", "1",
                    "-i", "-", "-c:a", "libvorbis", "-q:a", "6", str(out)],
                   input=(.84 * np.tanh(sound * .27)).astype("<f4").tobytes(), check=True)


if __name__ == "__main__":
    generate()
