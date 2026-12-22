"""Make an original mono cloth pull, buckle and enamel canteen rattle."""
from pathlib import Path
import subprocess
import numpy as np
from scipy.signal import butter, sosfilt

SR = 44100
rng = np.random.default_rng(71042)
t = np.arange(round(.64 * SR))/SR


def band(lo, hi):
    spec = butter(3, (lo, hi), fs=SR, btype="bandpass", output="sos")
    noise = sosfilt(spec, rng.standard_normal(len(t)))
    return noise / noise.std()


motion = np.exp(-((t-.097)/.061)**2) + .41*np.exp(-((t-.296)/.089)**2)
cue = (.127*band(170, 420) + .086*band(540, 2500) + .035*band(2500, 5800)) * motion
for delay, volume in [(.047,.42),(.124,.88),(.157,.49),(.282,.56),(.363,.22)]:
    x = np.maximum(t-delay, 0.)
    resonance = np.zeros_like(t)
    for hz, strength in [(414,.21),(803,.18),(1478,.126),(2385,.078),(4519,.035)]:
        resonance += strength * np.sin(2*np.pi*x*hz) * np.exp(-x*(21+hz*.006))
    cue += volume*(1-np.exp(-x*4400))*(resonance+.31*band(780,4800)*np.exp(-x*173))
cue *= np.minimum(160*t, 1.) * np.minimum((t[-1]-t)*80, 1.)
dest = Path(__file__).resolve().parents[1]/"sound"/"sangle.ogg"
subprocess.run(["ffmpeg","-v","error","-y","-f","f32le","-ar",str(SR),"-ac","1",
                "-i","-","-c:a","libvorbis","-q:a","5",dest],
               input=np.tanh(cue*1.52).astype("<f4").tobytes(),check=True)
