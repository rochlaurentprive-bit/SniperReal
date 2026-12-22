"""Synthesize the score's suspended strings and three close-listening cues."""
from pathlib import Path
import subprocess
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve

SR = 44100
RNG = np.random.default_rng(194412)
OUT = Path(__file__).resolve().parents[1] / "sound"


def clock(duration):
    return np.arange(round(duration*SR)) / SR


def noise(t, lo, hi):
    return sosfilt(butter(3, (lo, hi), fs=SR, btype="band", output="sos"),
                   RNG.standard_normal(len(t)))


def wave(phase):
    return np.sin(2*np.pi*phase)


def save(name, x):
    x = x / np.abs(x).max()
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ac", str(x.ndim),
                    "-ar", str(SR), "-i", "-", "-c:a", "libvorbis", "-q:a", "6",
                    OUT / (name + ".ogg")], input=(.89*x).astype("<f4").tobytes(), check=True)


def strings(side):
    # Mirror the 8 six-second bars of veille. Bowed high harmonics and short
    # plucks in contrary motion, with a circular room tail across the loop seam.
    out = np.zeros(SR*48)
    for bar, chord in enumerate([(69, 65, 62), (70, 65, 62), (67, 64, 60), (69, 64, 58),
                                 (69, 65, 62), (70, 65, 62), (67, 62, 58), (69, 64, 61)]):
        for j, note in enumerate((*chord, chord[1], chord[0], chord[2], chord[1])):
            pluck = j >= 3
            t = clock(1.48 if pluck else 6.82)
            delay = (j-3)*1.5 + .375 if pluck else j*.14
            gain = (np.minimum(1., t/.006)*np.exp(-4.4*t) if pluck else
                    np.minimum(1., t/.76)*np.minimum(1., (6.82-t)/1.18))
            gain *= np.minimum(1., (len(t)/SR-t)/.02)
            f = 440*2**((note-69)/12) * (2 if pluck else 1)
            tone = np.zeros_like(t)
            for detune in (-.002, .0017):
                phase = t*f*(1 + detune + side*.00062) + RNG.random()
                phase += .036*wave(4.94*t+side*.11) + .014*wave(t*2.12)
                tone += wave(phase) + .24*wave(2*phase) + .13*wave(3*phase)
            tone += noise(t, 1350, 3700)*.12
            index = (np.arange(len(t))+round((bar*6+delay)*SR)) % len(out)
            out[index] += tone*gain*(1.12 if pluck else .35 + .09*j*side)
    t = clock(2.4)
    ir = noise(t, 240, 4900)*.009*np.exp(-t*3.1)
    ir[:1100] = 0
    ir[0] = 1
    return fftconvolve(np.r_[out[-len(ir):], out], ir)[len(ir):len(ir)+len(out)]


def cues():
    t = clock(.39)
    beat = np.zeros_like(t)
    for d, gain, hz in [(0., 1., 77.), (.166, .68, 109.)]:
        u = np.maximum(0., t-d)
        envelope = np.minimum(1., u/.012)*np.exp(-31*u)
        beat += gain*envelope*(wave(hz*u - .31*np.exp(-45*u)) + .47*wave(2*hz*u)
                               + .21*wave(3*hz*u) + 1.5*noise(t, 72, 337))
    save("pouls", beat*np.minimum(1., (.39-t)/.02))
    t = clock(1.52)
    air = .95*noise(t, 260, 760) + .36*noise(t, 1230, 2450) + .15*noise(t, 3600, 5400)
    air *= (.96 + .12*wave(4.4*t) + .08*wave(13*t))
    env = np.interp(t, [0, .07, .16, .47, .73, .89, 1.1, 1.52], [0, .18, .94, .73, .18, .06, .39, 0])
    save("reprise", air*env)
    t = clock(1.25)
    crack = noise(t, 420, 3100)*np.exp(-16*t) + 3.1*noise(t, 83, 645)*np.exp(-5.6*t)
    crack *= np.minimum(1., t/.003)
    tail = noise(t, 144, 2500)*np.exp(-t*5.2)*.038
    tail[0] = 1
    save("facade", fftconvolve(crack, tail)[:len(t)]*np.minimum(1., (1.25-t)/.04))


if __name__ == "__main__":
    cues()
    save("suspens", np.column_stack([strings(-1), strings(1)]))
