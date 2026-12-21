"""Generate the original aircraft, crate and telegraph cues in the repository root."""
import subprocess
import numpy as np
from scipy.signal import butter, sosfilt

sr = 44100
rng = np.random.default_rng(1944)


def write(name, signal):
    audio = np.tanh(signal).astype("<f4")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(sr),
                    "-ac", "1", "-i", "-", "-c:a", "libvorbis", "-q:a", "5",
                    f"sound/{name}.ogg"], input=audio.tobytes(), check=True)


def rumble(t, band):
    return sosfilt(butter(3, band, btype="band", fs=sr, output="sos"), rng.normal(size=len(t)))


t = np.arange(sr * 6) / sr
phase = np.cumsum(2 * np.pi * (47 - 5 * np.tanh((t - 1.4) * 2) + .5 * np.sin(8 * t)) / sr)
engines = sum((np.sin(i * phase) + np.sin(i * phase * 1.013)) / i**.78
              for i in [1, 2, 3, 5, 7, 8, 11])
fade = np.minimum(1, t * 4) * np.maximum(0, 1 - t / 6)**.9
write("transport", fade * (.19 * engines + rumble(t, [80, 860]) * 1.8 + rumble(t, [810, 2550]) * .2))
t = np.arange(sr) / sr
write("landing", .51 * np.sin(2 * np.pi * t * 81) * np.exp(-15*t)
      + rumble(t, [65, 560]) * 4 * np.exp(-6*t)
      + rumble(t, [1100, 4300]) * .9 * np.exp(-27*np.abs(t-.12)))
t = np.arange(int(sr * .86)) / sr
pulse = sum(np.clip(200 * np.minimum(t-a,b-t),0,1)
            for a,b in [(.04,.1),(.18,.24),(.32,.55),(.64,.71)])
write("signal", .36 * pulse * np.sin(2 * np.pi * 711 * t)
      + rumble(t, [240, 3200]) * .14 * np.minimum(1, t*80) * np.minimum(1, (.86-t)*60))
