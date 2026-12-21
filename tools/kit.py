"""Two contacts, cloth friction and metal buckles. Original mono sound for the patrol."""
import subprocess

import numpy as np
from scipy.signal import butter, sosfilt

rate = 44100
rng = np.random.default_rng(1394)
t = np.arange(rate) / rate
noise = rng.normal(size=rate)
fabric = sosfilt(butter(2, [380, 4600], fs=rate, btype="bandpass", output="sos"), noise)
bass = sosfilt(butter(2, 244, fs=rate, output="sos"), noise)
cue = .11 * fabric * np.exp(-((t-.25)/.21)**2)
for delay, weight in [(0, .7), (.297, 1), (.379, .44)]:
    dt = np.maximum(0, t-delay)
    cue += (dt > 0) * weight * np.exp(-dt * 19) * (
        2.3*bass + .22*fabric + .45*np.sin(2*np.pi*(99*dt+.43*(1-np.exp(-dt*33)))))
for delay, pitch in [(.093, 1251), (.225, 2320), (.342, 1355), (.514, 1973)]:
    dt = np.maximum(0, t-delay)
    cue += .16*np.sin(2*np.pi*pitch*dt)*np.exp(-dt*29)
subprocess.run(["ffmpeg","-v","error","-y","-f","f32le","-ar",str(rate),"-ac","1",
                "-i","-","-c:a","libvorbis","-q:a","5","sound/kit.ogg"],
               input=np.tanh(cue).astype("<f4").tobytes(),check=True)
