"""Check the recorded stereo waveform against three isolated facade returns."""
from pathlib import Path
import sys

import numpy as np
from check_takes import decode
from film_levels import cue_offset


def verify(movie):
    audio = np.frombuffer(decode(movie, "-map", "0:a", "-ar", "48000", "-f", "f32le"), "<f4").reshape(-1, 2)
    assert len(audio) >= 192*2000 and np.isfinite(audio).all()
    assert abs(audio).max() < .999
    assert abs(audio[156*2000:190*2000]).max() < .001
    peaks = []
    arrivals = []
    for n, length, side in [(16, 47.76, 0), (64, 47.76, 1), (118, 133.76, 1)]:
        shift, score = cue_offset(movie, 0, n, 1.09-length*.00165, "facade")
        t = 2000*n+shift
        levels = 20*np.log10(audio[t:t+11000].std(axis=0)+1.e-9)
        print(f"Image {n} • décalage {shift/48:.2f} ms • corrélation {score:.3f} • dBFS", levels.round(2))
        peaks.append(levels[side])
        arrivals.append(shift)
        assert score > .5 and abs(shift) < 3000
        assert levels[side] - levels[1-side] > 6
    assert max(arrivals)-min(arrivals) < 750
    assert abs(peaks[0]-peaks[1]) < 1 and peaks[1]-peaks[2] > 6
    print("Réflexions gauche, droite, lointaine et absence de retour sans mur vérifiées.")


if __name__ == "__main__":
    verify(Path(sys.argv[1]))
