"""Five original 16-bar countermelodies and two mono reports. Run from project root."""
from pathlib import Path
import subprocess

import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve

SR = 44100
OUT = Path(__file__).resolve().parents[1] / "sound"
rng = np.random.default_rng(19441223)
# Same chord changes and clock as Veille. Each row spans two bars in D minor.
SCALES = [(50, 53, 57, 62, 65, 69), (46, 53, 58, 62, 65, 70),
          (48, 52, 55, 60, 64, 67), (45, 52, 57, 61, 64, 69),
          (50, 57, 62, 65, 69, 74), (46, 53, 58, 62, 65, 70),
          (43, 50, 55, 58, 62, 67), (45, 52, 57, 61, 64, 69)]
# Beat, degree, length in beats, accent. Answer phrases reflect on alternate bars.
PARTS = {
    "estuaire": [(0, 3, 1.4, .80), (1.5, 2, .45, .57), (2, 1, 2.8, .8),
                 (5, 2, .8, .61), (6, 3, 1.9, 1.)],
    "lavande": [(0, 1, 2, .6), (.5, 3, 1.7, .4), (1, 4, 2, .76), (2.5, 5, 2, .7),
                (3.5, 4, 1.2, .45), (4.5, 2, 2.5, .73), (6, 4, 2, .5), (7, 3, 1.5, .46)],
    "sapins": [(.25, 1, 3.2, .91), (3.5, 2, .47, .63), (4, 3, 2.3, .78),
               (6.5, 2, .9, .7), (7.5, 1, .46, .47)],
    "givre": [(0, 4, 3.7, .87), (1.5, 3, 3., .59), (2, 1, 3., .71), (4, 2, 2.7, .63),
              (5.5, 3, 2.6, .69), (6.5, 5, 2., .37)],
    "acier": [(0, 0, 1.95, .8), (2., 1, .74, .72), (3., 2, 1.7, .82),
              (5.5, 3, .44, .55), (6., 2, 1.98, .98)],
}


def time(seconds):
    return np.arange(round(SR * seconds)) / SR


def noise(t, lo, hi):
    n = sosfilt(butter(3, [lo, hi], fs=SR, btype="bandpass", output="sos"), rng.standard_normal(len(t)))
    return n / np.std(n)


def sine(x):
    return np.sin(2 * np.pi * x)


def save(name, data, level):
    audio = np.tanh(data * level / data.std()).astype("<f4")
    print(name, audio.shape, "peak", round(float(abs(audio).max()), 3), flush=True)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR),
                    "-ac", str(data.ndim), "-i", "-", "-c:a", "libvorbis", "-q:a", "4",
                    OUT / (name + ".ogg")], input=audio.tobytes(), check=True)


def instrument(zone, midi, duration):
    t = time(duration)
    freq = 440 * 2 ** ((midi - 69) / 12)
    phase = t * freq + .023 * sine(t * (4.67 + .17 * zone)) * np.minimum(t * 2, 1)
    attack = [.105, .0025, .063, .006, .136][zone]
    env = (1 - np.exp(-t / attack)) * np.clip((duration - t) / .19, 0, 1)
    if zone in (1, 3):
        # Plucked steel strings in Provence, struck resonant bars in the snow.
        ratios = [1, 2.002, 3.011, 4.04, 5.089, 6.14] if zone == 1 else [1, 2.01, 3.98, 5.42, 8.09]
        wave = sum(sine(freq * ratio * t) * np.exp(-t * (1.72 if zone == 1 else .88) * ratio**.47)
                   / ratio**1.16 for ratio in ratios)
        wave += .21 * noise(t, 1100, 6200) * np.exp(-t * 65)
    else:
        # Breath, bow and stopped brass use different formants and vibrato.
        weights = {0: [1, .44, .18, .09, .04], 2: [1, .57, .52, .21, .3, .15, .07, .05],
                   4: [.68, 1, .57, .29, .15, .12, .09]}[zone]
        wave = sum(w * sine((k + 1) * phase) * env**(.16 * k) for k, w in enumerate(weights))
        wave += .036 * noise(t, 700, 3400)
        wave *= .89 + .11 * sine(.94 * t)
    return wave * env


def theme(zone, name, pattern):
    track = np.zeros((SR * 48, 2))
    for bar, chord in enumerate(SCALES):
        for index, (beat, degree, length, weight) in enumerate(pattern):
            if bar % 2:
                degree = [3, 2, 1, 2, 3, 4][degree]
            if bar == 7 and beat > 5:
                continue
            note = instrument(zone, chord[degree], length * .75)
            start = round((bar * 6 + beat * .75) * SR)
            pan = (.17 if index % 2 else -.23) + .08 * np.sin(bar)
            track[(start + np.arange(len(note))) % len(track)] += (
                note[:, None] * weight * np.sqrt([1 - pan, 1 + pan]))
    t = time(2.7)
    for channel in range(2):
        ir = noise(t, 110, 4900) * np.exp(-2.7 * t) * .0051
        ir[:1000 + 237 * channel] = 0
        ir[0] = 1
        wet = fftconvolve(track[:, channel], ir)
        wet[:len(ir)-1] += wet[len(track):]
        track[:, channel] = wet[:len(track)]
    save(name, track, .13)


def barrage():
    t = time(4.5)
    # A directional crack, then a long, lower reflection from the opposite ridge.
    wave = noise(t, 37, 440) * np.exp(-t * 4.7) + .63 * noise(t, 650, 8800) * np.exp(-t * 24)
    wave += .68 * sine(53*t - 3.1*np.exp(-t*21)) * np.exp(-t * 6)
    wave += .31 * noise(t, 32, 170) * np.exp(-1.6*t)
    wave *= np.minimum(1, t * 1800)
    save("salve", wave, .135)
    valley = noise(t, 34, 323) * (.58 + .31*sine(t*2.3) + .11*sine(t*5.47))
    valley += .16 * noise(t, 230, 1630) * np.exp(-t*2)
    save("revers", valley * np.minimum(1, t * 40) * np.exp(-t * 1.33), .115)


if __name__ == "__main__":
    for z, (name, pattern) in enumerate(PARTS.items()):
        theme(z, name, pattern)
    barrage()
