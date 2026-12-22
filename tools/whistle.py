"""Render a short two-note patrol signal with breath, overblowing and a reflected tail."""
from pathlib import Path
import subprocess

import numpy as np
from scipy.signal import butter, sosfilt

RATE = 44100


def signal():
    rng = np.random.default_rng(194408)
    sound = np.zeros(RATE)
    for start, length, pitch in [(.009, .155, 1860), (.24, .302, 1670)]:
        t = np.arange(int(RATE * length)) / RATE
        pressure = np.minimum(1., np.minimum(t / .017, (length - t) / .052))
        pressure *= 1. + .054 * np.sin(138 * t) + .027 * np.cos(235 * t)
        freq = pitch + 137 * (pressure - 1.) - 91 * t + 13 * np.sin(52 * t)
        phase = np.cumsum(freq) * (2 * np.pi / RATE)
        air = sosfilt(butter(2, [960, 5600], btype='bandpass', fs=RATE, output='sos'),
                      rng.normal(size=t.size))
        tone = np.sin(phase) + .29 * np.sin(phase * 1.041) + .17 * np.sin(phase * 2.012)
        note = pressure * (pressure * tone + .23 * air)
        for delay, level in [(0., 1.), (.046, .11), (.131, .085), (.234, .043), (.35, .015)]:
            i = round((start + delay) * RATE)
            sound[i:i + len(note)] += level * note
    return (.83 * sound / np.abs(sound).max()).astype('<f4')


if __name__ == "__main__":
    path = Path(__file__).resolve().parents[1] / 'sound' / 'whistle.ogg'
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(RATE),
                    '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '6', path],
                   input=signal().tobytes(), check=True)
