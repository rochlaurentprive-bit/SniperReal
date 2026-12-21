"""Original sound of a changing engine load and a passing airscrew, in mono."""
import subprocess
import numpy as np
from scipy.signal import butter, sosfilt

sr = 48000
t = np.arange(int(8.1 * sr)) / sr
rng = np.random.default_rng(1903)
speed = 32.6 + 1.7*np.sin(.94*t) + .22*np.sin(22*t) + .06*rng.normal(size=len(t))
angle = np.cumsum(speed) * 2*np.pi/sr
load = 1 + .15*np.sin(1.3*t) + .055*np.cos(.5*angle)
wave = np.zeros_like(t)
for n, weight in [(1,.14),(2,.22),(3,.53),(4,.16),(6,.17),(9,.08),(12,.04),(15,.03)]:
    wave += weight*np.sin(angle*n + rng.random()*6)
for i in range(1, 12):
    wave += (.3/i)*np.cos(6*angle*i + .1*np.sin(angle*2))
noise = rng.normal(size=len(t))
for low, high, gain in [(42,430,.62),(600,1800,.16),(1900,7500,.075)]:
    air = sosfilt(butter(3, (low,high), fs=sr,btype="bandpass",output="sos"),noise)
    wave += air*gain*(1+.46*np.sin(angle*3))
wave = np.tanh(wave*load)*np.clip(t*4,0,1)*np.clip((8.1-t)*2,0,1)
subprocess.run(["ffmpeg","-v","error","-y","-f","f32le","-ar",str(sr),"-ac","1","-i","-",
                "-c:a","libvorbis","-q:a","6","sound/passage.ogg"],input=wave.astype("<f4").tobytes(),check=True)
