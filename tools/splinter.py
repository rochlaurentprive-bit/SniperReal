"""Original spatial mono cue for vibrating glass and falling fragments."""
import subprocess

import numpy as np
from scipy.signal import butter, sosfilt

rate = 44100
rng = np.random.default_rng(772)
t = np.arange(int(.96*rate))/rate
hiss = sosfilt(butter(2, [1700, 13000], fs=rate, btype="bandpass", output="sos"),
               rng.normal(size=t.size))
cue = hiss * (.77*np.exp(-t*75) + .14*np.exp(-t*7))
for freq, level in [(350,.43),(857,.38),(1821,.27),(2996,.24),(4411,.23)]:
    cue += level*np.sin(2*np.pi*t*freq)*np.exp(-t*32)
for i in range(67):
    start = .034+rng.power(.78)*.68
    length = rng.uniform(.011,.066)
    freq = rng.uniform(1050,5600)
    u = np.maximum(t-start,0)
    envelope = np.minimum(u*1900,1)*np.exp(-u/length)
    chip = np.sin(2*np.pi*u*freq)+.56*np.sin(2*np.pi*u*freq*1.63)+.2*hiss
    cue += chip*envelope*.19*(1.-start)
cue *= np.clip((.96-t)*26.,0,1)
subprocess.run(["ffmpeg","-v","error","-y","-f","f32le","-ar",str(rate),"-ac","1",
                "-i","-","-c:a","libvorbis","-q:a","5","sound/impact_glass.ogg"],
               input=np.tanh(cue).astype("<f4").tobytes(),check=True)
