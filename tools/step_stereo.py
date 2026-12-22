"""Verify the engine PCM itself before decoding the alternate film mixes."""
from pathlib import Path
import argparse
import json
import subprocess

import numpy as np
from scipy.signal import correlate, butter, sosfilt

from check_footage_steps import first_contacts
from check_takes import decode
from film_surround import source


def pcm(file):
    return np.frombuffer(decode(file, "-map", "0:a:0", "-ar", "48000", "-f", "s16le"), "<i2").reshape(-1,2)


def test(folder, guard):
    events = list(map(json.loads, (folder/"sound.jsonl").read_text().splitlines()))
    # The movie driver also renders twelve cleanup frames. Discard only those.
    a = pcm(folder/"play.avi")
    assert a.shape == ((len(events)+12)*2000,2)
    a = a[:len(events)*2000]
    assert np.abs(a.astype(float)).max()<32767
    wave = a.astype(float) / 32768
    matches = []
    balance = []
    close = 0
    treble = 0
    highpass = butter(3, 1400, btype="highpass", fs=48000, output="sos")
    for frame, e in first_contacts(events):
        if np.linalg.norm(e[4:7])>10:
            continue
        close += 1
        ref = source(e[1]).mean(axis=1)
        ref = np.interp(np.arange(5000)*e[3],np.arange(len(ref)),ref)
        begin=frame*2000
        window=wave[begin-2500:begin+11000]
        score = correlate(window.mean(axis=1),ref,"valid")
        k = int(score.argmax())
        best = window[k:k+len(ref)]
        strength = score[k] / (np.linalg.norm(ref)*np.linalg.norm(best.mean(axis=1))+1e-10)
        # Verify the texture separately from the lower-pitched heel and score.
        # The filtered and full-range peaks must agree within two milliseconds.
        detail=sosfilt(highpass,ref)
        signal=sosfilt(highpass,window.mean(axis=1))
        band=correlate(signal,detail,"valid")
        i=int(band.argmax())
        clarity=band[i]/(np.linalg.norm(detail)*np.linalg.norm(signal[i:i+len(detail)])+1e-10)
        if abs(k-i)<96 and abs(i-2500)<=960 and clarity>=.13:
            treble+=1
        if abs(k-2500)>960 or strength<.06:
            continue
        matches.append(k-2500)
        if guard and abs(e[4])>.4:
            left,right = ref@best
            balance.append((right-left)*e[4]>0)
    print(folder.name, len(matches), "sur", close, "appuis proches retrouvés en stéréo moteur")
    print("Concordance dans les aigus",treble,"sur",close)
    assert len(matches)>=close*.75 and treble>=close*.7
    print("Décalage mesuré", round(min(matches)/48,2), "à",round(max(matches)/48,2),"ms")
    if guard:
        print("Côté dominant conforme", sum(balance), "sur", len(balance), "appuis latéraux")
        assert len(balance)>=12 and np.mean(balance)>.8
    return a


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    for key in ("tracks","stalk","output"):
        parser.add_argument(key,type=Path)
    args=parser.parse_args()
    straight=np.concatenate([test(args.tracks,False),test(args.stalk,True)])
    subprocess.run(["ffmpeg","-v","error","-y","-f","s16le","-ac","2","-ar","48000","-i","-",
                    "-c:a","flac",args.output],input=straight.tobytes(),check=True)
    assert np.array_equal(straight,pcm(args.output))
    print("Stéréo moteur • 1 200 000 échantillons par canal • FLAC identique au PCM")
