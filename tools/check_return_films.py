"""Compare both flight exports with Godot stills, state transitions and mixer events."""
from pathlib import Path
import sys

import numpy as np

from check_photo_films import verify_picture
from check_takes import decode
from film_levels import cue_offset


def check_tracks(movie, length, shot=None):
    for i, channels in enumerate([2, 6]):
        values = decode(movie, "-map", f"0:a:{i}", "-ar", "48000", "-f", "f32le")
        pcm = np.frombuffer(values, dtype="<f4").reshape(-1, channels)
        assert abs(len(pcm) - length * 2000) < 2048
        rms = pcm.std(axis=0)
        assert np.isfinite(pcm).all() and np.all(rms > .001)
        print(f"{channels} canaux • niveau minimal {20*np.log10(rms.min()):.1f} dBFS")
        if shot:
            shift, confidence = cue_offset(movie, i, shot, 1., "shot")
            print(f"Tir {shift/48:+.2f} ms • corrélation {confidence:.3f}")
            if abs(shift) > 576 or confidence < .25:
                raise ValueError("Décalage du tir ou bruitage absent")


def flight_events(log):
    planes = {}
    for frame, state, _, sources in log:
        if state != 'win':
            continue
        for voice in sources:
            if voice[1] in ("passage", "ailier"):
                assert len(voice) == 10
                planes.setdefault(voice[0], []).append((frame, voice[4]))
    return list(planes.values())


def check(folder, montage, first, second):
    log = verify_picture(first, folder, "return", 480, 18)
    flights = flight_events(log)
    assert len(flights) == 2
    for frames in flights:
        assert frames[0][0] == 196 and frames[-1][0] == 357
        assert np.ptp([p[1] for p in frames]) > 1.
    assert log[42][1] == "play" and any(s[1] == "shot" for s in log[42][-1])
    assert [row[1] for row in log] == ["play"]*196 + ["win"]*226 + ["intro"]*58
    check_tracks(first, 480, 42)
    log = verify_picture(second, montage, "aerial", 360, 29)
    assert all(state == "win" for _, state, _, _ in log)
    flights = flight_events(log)
    assert len(flights) == 10 and all(len(cues) == 72 for cues in flights)
    check_tracks(second, 360)
    print("Deux avions par séquence, 5 fronts et enchaînement des missions vérifiés.")


if __name__ == "__main__":
    check(*map(Path, sys.argv[1:]))
