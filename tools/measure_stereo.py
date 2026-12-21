"""Check rendered stereo, independent of the simulated bus settings."""
import subprocess
import sys
import numpy as np
from scipy.signal import butter, sosfilt

pcm = subprocess.check_output(["ffmpeg", "-v", "error", "-i", sys.argv[1],
                               "-map", "0:a", "-ar", "48000", "-f", "f32le", "-"])
samples = np.frombuffer(pcm, "<f4").reshape(-1, 2)
if len(samples) < 48_000 * 3 or np.max(np.abs(samples)) >= .999:
    raise SystemExit("Truncated recording or clipped signal")
high = sosfilt(butter(4, 3200, fs=48000, btype="highpass", output="sos"), samples, axis=0)


def measure(x):
    # One 24 fps movie frame spans 2000 samples at 48 kHz.
    windows = [x[i*2000:(i+16)*2000] for i in [8, 32, 56]]
    return np.array([10 * np.log10(np.mean(window**2, axis=0) + 1.e-15) for window in windows])


levels = measure(samples)
treble = measure(high)
print("Left, right, then occluded right in dBFS", levels.round(1))
print("Above 3.2 kHz in dBFS", treble.round(1))
if min(levels[0, 0] - levels[0, 1], levels[1, 1] - levels[1, 0]) < 6:
    raise SystemExit("Insufficient separation")
if levels[1, 1] - levels[2, 1] < 4 or treble[1, 1] - treble[2, 1] < 14:
    raise SystemExit("Expected attenuation and high-frequency roll-off")
