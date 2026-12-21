"""Render an independent 5.1 mix for the five-front reel (FL FR FC LFE BL BR)."""
from scipy.io.wavfile import write
from scipy.signal import butter,sosfilt
import numpy as np
from pathlib import Path
import subprocess as sp
import sys
sr=48000
length=round(19.8*sr)
x=np.zeros((length,6))
def asset(name):
 return np.frombuffer(sp.check_output(['ffmpeg','-v','error','-i','sound/'+name+'.ogg','-ar',str(sr),'-ac','2','-f','f32le','-']),'<f4').reshape(-1,2)
def add(a,t,ch,volume):
 offset=int(t*sr)
 a=a[:length-offset]
 x[offset:offset+len(a),ch]+=a*volume
def low(a,hz):return sosfilt(butter(3,hz,fs=sr,output='sos'),a)
music=asset('veille')[sr*18:]
wind=asset('air')
for j in range(2):
 add(music[:,j],0,j,.7)
 add(wind[:,j],0,j,.16)
 add(wind[::-1,j],0,j+4,.22)
 add(music[:,j],.092+.015*j,j+4,.14)
add(low(music.mean(axis=1),95),0,3,.43)
add(music.mean(axis=1),0,2,.28)
boom=asset('thunder')[:,0]
for k,t in enumerate([1.2,4.1,7.89,12.12,15.95,17.1]):
 side=k%2
 add(boom,t,side,.37)
 add(low(boom,100),t,3,.48)
 add(boom,t+.065,2,.17)
 add(low(boom,1100),t+.18,5-side,.35)
 add(low(boom,1800),t+.36,side+4,.19)
for k,t in enumerate([4.3,9.3,16.3]):
 a=asset('shot')[:,0]
 add(a,t,4+k%2,.16)
 add(low(a,1300),t+.16,2,.11)
 add(a,t+.31,1-k%2,.06)
x*=np.minimum(1,np.minimum(np.arange(length)/4800,np.arange(length)[::-1]/31000))[:,None]
x/=np.abs(x).max()*1.08
print('channel RMS',np.sqrt(np.mean(x*x,axis=0)))
write(sys.argv[1],sr,(x*32767).astype('<i2'))
