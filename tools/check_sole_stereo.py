"""Measure the five direct stereo controls produced by sole_stereo.gd."""
from pathlib import Path
import sys
import numpy as np
from step_stereo import pcm

sound = pcm(Path(sys.argv[1])).astype(float)/32768
assert len(sound)==132*2000
sections = sound[:240000].reshape(5,48000,2)
levels=20*np.log10(np.maximum(sections.std(axis=1),1e-9))
pan=levels[:,1]-levels[:,0]
assert np.all(levels>-90)
print('Droite moins gauche (dB)',pan.round(3))
assert pan[0]<0<pan[1] and pan[2]<-2 and pan[3]>2
assert abs(pan[0]+pan[1])<.15 and abs(pan[2]+pan[3])<.15
loss=levels[3].mean()-levels[4].mean()
print('Perte derrière le mur (dB)',round(loss,3))
assert loss>5
