"""Synthesize the original five departures and an optional common countermelody.
Run from the project root. No samples are needed. First camera cut at beat 4.
"""
from pathlib import Path
import subprocess

import numpy as np
from scipy.signal import butter, fftconvolve, sosfilt

RATE = 44100
BEAT = 2.75 / 4
N = round(RATE * 6.75)
TAU = 2 * np.pi
# Melody, lower strings before and after the cut, orchestration of the lead.
PARTS = {
    "estuaire": ([62, 65, 69, 67, 69, 72, 74], (38, 45, 53), (34, 41, 50), "horn"),
    "lavande": ([69, 72, 76, 74, 72, 67, 69], (41, 48, 57), (38, 45, 53), "harp"),
    "sapins": ([57, 62, 64, 60, 65, 64, 62], (38, 45, 52), (34, 41, 50), "bow"),
    "givre": ([76, 74, 69, 67, 65, 69, 74], (31, 43, 50), (38, 45, 53), "glass"),
    "acier": ([50, 57, 60, 62, 65, 67, 69], (38, 45, 53), (41, 48, 57), "horn"),
}


def noise(rng, t, low, high):
    band = butter(2, (low, high), fs=RATE, btype="bandpass", output="sos")
    return sosfilt(band, rng.normal(size=t.size))


def voice(rng, kind, note, duration):
    t = np.arange(round(RATE * duration)) / RATE
    f = 440 * 2 ** ((note - 69 + rng.uniform(-.045, .045)) / 12)
    if kind in ("harp", "glass"):
        ratios = (1, 2.002, 3.007, 4.016) if kind == "harp" else (1, 2.72, 4.32, 6.6)
        y = sum(np.cos(TAU * ratio * f * t) * np.exp(-t * (.86 + i * 2.1)) / (i+1)
                for i, ratio in enumerate(ratios))
        y += .45 * noise(rng, t, 740, 4100) * np.exp(-105*t)
        attack = .006
    elif kind == "drum":
        y = np.sin(TAU * (55*t - .82*np.exp(-t*40))) * np.exp(-4*t)
        y += 1.7 * noise(rng, t, 65, 900) * np.exp(-15*t)
        attack = .005
    else:
        bow = kind == "bow"
        attack = min(duration*.33, .24 if bow else .115)
        shimmer = np.sin(TAU * rng.uniform(4.7, 5.6)*t + rng.uniform(0, TAU))
        rate = 1 + (.004 if bow else .0018)*shimmer - .012*np.exp(-40*t)
        phase = TAU*f*np.cumsum(rate)/RATE + rng.uniform(0, TAU)
        y = np.zeros_like(t)
        for i in range(1, 15):
            color = (1 + .5*np.exp(-((f*i-1150)/380)**2)) if bow else np.exp(-.36*(i-1))
            y += color*np.sin(phase*i)*np.exp(-i*.06)/(i**(.88 if bow else .56))
        if bow:
            y += .08*noise(rng, t, 1450, 6500)
        y *= .85 - .15*np.cos(TAU*t/duration)
    env = np.minimum(1, t/attack) * np.minimum(1, (duration-t)/min(.38, duration*.41))
    return y * np.sin(np.pi*.5*env)**2


def compose(name, seed):
    rng = np.random.default_rng(seed)
    track = np.zeros((N, 2))

    def put(kind, note, beat, beats, level, pan):
        start = round((beat*BEAT + rng.uniform(.002, .018))*RATE)
        y = voice(rng, kind, note, beats*BEAT)[:N-start]
        track[start:start+len(y)] += level * y[:, None]*np.sqrt([1-pan, 1+pan])

    if name == "courrier":
        for b, n in zip([1, 1.5, 2, 3.5, 4, 5.5, 6, 7], [81, 76, 74, 81, 86, 81, 77, 74]):
            put("glass", n, b, 2.55, .47 if b != 4 else .72, .35*np.cos(b))
    else:
        line, first, second, kind = PARTS[name]
        for b, chord in [(0, first), (3.77, second)]:
            for j, note in enumerate(chord):
                for pan in [-.68, -.2, .23, .64]:
                    put("bow", note, b + rng.uniform(0, .11), 4.56, .14 if j else .2, pan)
        for j, (b, dur) in enumerate([(0, 1.5), (1.25, 1.), (2, 1.5), (3.3, .9),
                                      (4, 2.1), (5.75, 1.12), (6.5, 2.25)]):
            for pan in [-.32, .2] if kind in ("horn", "bow") else [(-1)**j*.32]:
                put(kind, line[j], b, dur if kind in ("horn", "bow") else 2.65,
                    .38 if kind in ("horn", "bow") else .85, pan)
        put("drum", 0, 4, 2.1, .87, 0)
        put("horn", second[0]+12, 4, 3.95, .46, .45)
        put("harp", second[2]+12, 4, 3., .57, -.5)
    t = np.arange(RATE * 2)/RATE
    for side in (0, 1):
        ir = noise(rng, t, 110, 4450)*np.exp(-3*t)
        ir[:1300] = 0
        ir *= .45/np.linalg.norm(ir)
        ir[0] = 1
        track[:, side] = fftconvolve(track[:, side], ir)[:N]
    track[-RATE:] *= np.linspace(1, 0, RATE)[:, None]**1.5
    track = .79*np.tanh(track/(track.std()*3.75))
    path = Path("sound") / ("coda_" + name + ".ogg")
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-f", "f32le", "-ar", str(RATE),
                    "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", "5", path],
                   input=track.astype("<f4").tobytes(), check=True)
    print(path, path.stat().st_size)


if __name__ == "__main__":
    for i, name in enumerate([*PARTS, "courrier"]):
        compose(name, 194406 + i)
