"""Original sound design. Run in project root with numpy, scipy and ffmpeg."""
import numpy as np
from scipy.signal import butter,sosfilt,fftconvolve
import subprocess as sp
r=np.random.default_rng(44)
sr=44100
def time(s):return np.arange(int(sr*s))/sr
def noise(t,lo,hi):return sosfilt(butter(3,[lo,hi],fs=sr,btype='band',output='sos'),r.normal(size=len(t)))
def sin(t):return np.sin(2*np.pi*t)
def save(name,x):
 x=np.tanh(x*1.6/np.max(np.abs(x)))
 sp.run(['ffmpeg','-loglevel','error','-y','-f','f32le','-ar',str(sr),'-ac',str(x.ndim),'-i','-','-c:a','libvorbis','-q:a','5','sound/'+name+'.ogg'],input=x.astype('<f4').tobytes(),check=True)
def echo(x):
 t=time(3.2)
 ir=noise(t,80,5400)*np.exp(-2.2*t)*.009
 ir[:1900]=0
 ir[0]=1
 for d,p in [(.14,.28),(.31,.17),(.57,.09)]:ir[int(d*sr)]=p
 return fftconvolve(x,ir)[:len(x)]
t=time(3.8)
x=noise(t,80,11000)*np.exp(-34*t)*1.6+noise(t,42,650)*np.exp(-6*t)*2.6+sin(54*t-2*np.exp(-56*t))*np.exp(-15*t)*.76
save('shot',echo(np.tanh(x*3)))
save('thunder',echo(noise(t,29,198)*np.exp(-1.7*t)+.014*sin(t*42)*np.exp(-t*3)))
for name,ts in [('bolt',[0,.12,.38,.43]),('clip',[0,.28,.66,1.08,1.49,1.62]),('step',[0]),('hit',[0,.065])]:
 a=time(.4)
 x=np.zeros(len(time(ts[-1]+.5)))
 for i,d in enumerate(ts):
  y=noise(a,1220,6800)*np.exp(-a*68)*.6+noise(a,140,600)*np.exp(-a*30)*2+sin(a*(2220+i*137))*np.exp(-a*28)*.06
  if name=='step':y=noise(a,80,600)*np.exp(-a*22)+noise(a,1200,9000)*np.exp(-a*15)*.055
  x[int(d*sr):int(d*sr)+len(y)]+=y
 save(name,x)
t=time(24)
save('air',np.array([(noise(t,50,360)*1.7+noise(t,480,2800)*.06)*(.78+.18*sin(t*.125+i)+.1*sin(t*.29)) for i in [0,.5]]).T)
def score(side):
 x=np.zeros(sr*48)
 def play(start,note,dur,vol,att,dec,brass=False):
  t=time(dur)
  f=440*2**((note-69)/12)
  env=np.minimum(1,t/att)*np.minimum(1,(dur-t)/dec)
  env*=.85+.14*sin(t*.31+side*.1)
  y=np.zeros_like(t)
  for det in [-.004,.0002,.003]:
   p=f*t*(1+det+side*.0006)+.016*sin(t*4.85)+r.random()
   for h in range(1,11):y+=sin(h*p)*(env if h>2 else 1)/(h**(1.05 if brass else 1.65))
  ix=(int(start*sr)+np.arange(len(t)))%len(x)
  x[ix]+=vol*env*y
 for bar,(base,chord) in enumerate([(38,[45,53,60]),(34,[46,53,62]),(36,[43,52,60]),(33,[45,52,58]),(38,[45,53,65]),(34,[46,53,62]),(31,[43,50,58]),(33,[45,52,61])]):
  s=bar*6
  play(s,base,7,.32,1,1.8,True)
  play(s,base-12,6.6,.26,.25,1)
  for j,n in enumerate(chord):play(s+.08*j,n,6.9,.13,1.7,2)
  for j,n in enumerate([69,65,64,62,69,72,70,69][bar:bar+1]):
   play(s+1.4,n,4.7,.117,.88,2)
  for j in range(8):
   play(s+j*.75,chord[j%3]-12,.68,.112,.05,.54,True)
   if j in [0,5,6]:
    t=time(1.25)
    y=(sin(t*43-2*np.exp(-t*36))+.8*noise(t,30,300))*np.exp(-4*t)
    x[int((s+j*.75)*sr):int((s+j*.75)*sr)+len(t)]+=y*(.95 if j==0 else .44)
 return echo(np.tile(x,2))[len(x):]
save('veille',np.stack([score(-1),score(1)],axis=1))
