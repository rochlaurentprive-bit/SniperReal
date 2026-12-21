"""Original 80 BPM orchestral layers and mono landscape loops for Ligne de brume."""
from pathlib import Path
import subprocess
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve

OUT = Path(__file__).resolve().parents[1] / "sound"
SR = 44100
rng = np.random.default_rng(19440606)


def times(seconds):
    return np.arange(round(SR * seconds)) / SR


def band(t, low, high):
    b = butter(3, [low, high], fs=SR, btype="bandpass", output="sos")
    x = sosfilt(b, rng.normal(size=len(t)))
    return x / np.std(x)


def sine(cycles):
    return np.sin(2 * np.pi * cycles)


def layer(mix, start, wave, pan=0.):
    # Let tails ring across the downbeat of the first bar.
    indices = (round(start * SR) + np.arange(len(wave))) % len(mix)
    if mix.ndim == 2:
        mix[indices] += wave[:, None] * np.sqrt([1 - pan, 1 + pan])
    else:
        mix[indices] += wave


def save(name, mix, rms=.16):
    mix = np.tanh(mix * rms / np.std(mix))
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-f", "f32le", "-ar", str(SR),
                    "-ac", str(mix.ndim), "-i", "-", "-c:a", "libvorbis", "-q:a", "5",
                    str(OUT / (name + ".ogg"))], input=mix.astype("<f4").tobytes(), check=True)


def bow(note, duration, brass=False):
    t = times(duration)
    freq = 440 * 2 ** ((note - 69) / 12)
    envelope = (1 - np.exp(-t * (15 if brass else 72))) * np.exp(-3.9 * t / duration)
    envelope *= np.minimum(1, (duration - t) * 20)
    wave = np.zeros_like(t)
    for detune in [-.003, .0001, .0026]:
        phase = t * freq * (1 + detune) + .014 * sine(4.9 * t) + rng.random()
        for h in range(1, 10):
            wave += sine(h * phase) * envelope ** (1.4 if h > 3 else 1) / h ** 1.19
    return wave + .1 * band(t, 1300, 4500) * envelope


def hall(y):
    t = times(2.3)
    ir = band(t, 80, 5400) * np.exp(-3.1 * t) * .005
    ir[:1200] = 0
    ir[0] = 1
    return fftconvolve(np.tile(y, 2), ir)[len(y):2 * len(y)]


def music():
    # Same eight two-measure chords and sample count as score.py's Veille.
    harmony = [(38, 45, 53), (34, 46, 53), (36, 43, 52), (33, 45, 52),
               (38, 45, 53), (34, 46, 53), (31, 43, 50), (33, 45, 52)]
    watch = np.zeros((48 * SR, 2))
    alert = np.zeros_like(watch)
    for bar, chord in enumerate(harmony):
        at = bar * 6.
        for j, degree in enumerate([0, 1, 2, 0, 1, 2, 1, 2] * 2):
            beat = at + j * .375
            pan = -.45 if j % 2 == 0 else .49
            layer(watch, beat, bow(chord[degree] + 12, .49) * (1 if j % 4 == 0 else .52), pan)
            if j in (0, 3, 6, 8, 10, 11, 14):
                t = times(1.12)
                body = sine((55 + 4 * (j % 3)) * t - 2.7 * np.exp(-39 * t))
                membrane = body + .31 * sine(t * 117) + .32 * band(t, 47, 320)
                layer(alert, beat, (2 if j in (0, 8) else 1) * membrane * np.exp(-6 * t), pan * .6)
            if j in (2, 6, 10, 14, 15):
                t = times(.46)
                roll = (.72 * band(t, 920, 7400) + sine(190 * t)) * np.exp(-19 * t)
                layer(alert, beat, .45 * roll, .26)
                layer(alert, beat - .039, .13 * roll, -.3)
        for i, degree in enumerate((0, 1, 0, 2)):
            layer(alert, at + i * 1.5, .69 * bow(chord[degree], 1.8, True), -.19)
        layer(watch, at + 5.24, .12 * bow(chord[2] + 24, 2.3, True), .4)
    for name, stem in (("guet", watch), ("urgence", alert)):
        save(name, np.column_stack([hall(side) for side in stem.T]), .139)


def landscapes():
    t = times(12)
    for name in ("cloche", "pinsons", "moulin", "cigales", "scierie", "corbeaux",
                 "groupe", "rafales", "presse", "vapeur"):
        y = np.zeros_like(t)
        if name == "cloche":
            a = times(6.5)
            for offset in (.4, 3.1):
                for i, harmonic in enumerate([.5, 1., 1.198, 1.505, 2., 2.73, 3.08, 4.14]):
                    tone = sine(a * 293.7 * harmonic) * np.exp(-a * (.82 + .28 * i))
                    layer(y, offset, tone * np.minimum(1, a * 280) / (1 + .28 * i))
        elif name == "pinsons":
            for start in (.46, 2.58, 6.7, 8.65, 10.1):
                for j in range(3):
                    a = times(.193)
                    chirp = sine(a * (2550 + j * 110) - a ** 2 * 3300 + 2 * sine(a * 14))
                    layer(y, start + j * .24, chirp * sine(a / .386) ** 3)
        elif name == "moulin":
            for j in range(3):
                a = times(3.2)
                gust = band(a, 130, 600) * sine(a / 6.4) ** 4
                layer(y, j * 4., gust + sine(88 * a + 3 * sine(1.5 * a)) * sine(a / 6.4) ** 6)
        elif name == "cigales":
            y = band(t, 4550, 7200) * (.55 + .4 * sine(47 * t)) * (.55 + .4 * sine(t / 3))
        elif name == "scierie":
            y = (sine(94 * t + 5 * sine(t / 6)) + band(t, 740, 2310)) * (.68 + .29 * sine(t / 4))
        elif name == "corbeaux":
            for start in (1.1, 2., 5.8, 8.54):
                a = times(.54)
                call = sum(sine(k * (510 * a - 131 * a ** 2 + .19 * sine(35 * a))) / k for k in range(1, 6))
                layer(y, start, (call + .41 * band(a, 400, 1720)) * sine(a / 1.08) ** 2)
        elif name == "groupe":
            p = 24 * t + .28 * sine(t / 2)
            y = sine(p * 3) + .38 * sine(p * 5) + (.7 + .58 * sine(p)) * band(t, 56, 620)
        elif name == "rafales":
            y = (band(t, 230, 820) + .58 * sine(406 * t + 72 * sine(t / 4))) * (.6 + .38 * sine(t / 6))
        elif name == "presse":
            for j in range(6):
                a = times(1.95)
                hit = band(a, 46, 450) * np.exp(-6 * a)
                for k in (146, 315, 515, 1110):
                    hit += sine(k * a) * np.exp(-a * (3.4 + k / 400)) * .32
                layer(y, .15 + j * 2, hit)
        elif name == "vapeur":
            y = band(t, 830, 4900) * (.1 + .9 * sine(t / 12) ** 10)
        y *= np.minimum(1., np.minimum(t, 12 - t) * 24)
        save(name, hall(y), .11 if name in ("pinsons", "corbeaux") else .155)


if __name__ == "__main__":
    music()
    landscapes()
