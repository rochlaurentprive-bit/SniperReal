"""Verify local breath, synchronized strings and spatial returns in the two takes."""
from pathlib import Path
import sys
import numpy as np
from scipy.signal import butter, correlate, sosfilt

from check_barrage_films import beginnings, THEMES
from check_photo_films import verify_picture
from check_return_films import check_tracks
from check_takes import decode
from film_surround import source, direction, BLOCK


def match(mono, sample, start, margin=3600):
    fragment = mono[start-margin:start+margin+len(sample)]
    curve = correlate(fragment, sample, mode="valid")
    pos = int(curve.argmax())
    peak = curve[pos] / (np.linalg.norm(sample)*np.linalg.norm(fragment[pos:pos+len(sample)]) + 1e-12)
    return (pos-margin)/48, peak


def listen(file, track, rows):
    raw = decode(file, "-map", f"0:a:{track}", "-ac", "1", "-ar", "48000", "-f", "f32le")
    pcm = np.frombuffer(raw, "<f4")
    audio = np.frombuffer(decode(file, "-map", f"0:a:{track}", "-ar", "48000", "-f", "f32le"),
                          "<f4").reshape(-1, 6 if track else 2)
    # Match two seconds from the isolated string part, after it has reached
    # its plateau. The stereo engine may start ahead by one movie frame.
    sample = source("suspens")[4*48000:6*48000].mean(axis=1)
    shift, score = match(pcm, sample, 4*48000, 7200)
    print(f"Piste {track+1} • cordes {shift:+.2f} ms • corrélation {score:.3f}")
    assert score > .09
    for key in ("pouls", "reprise", "facade"):
        values = []
        for frame, event in beginnings(rows, key):
            clip = source(key).mean(axis=1)
            size = {"pouls": 7800, "reprise": 26000, "facade": 4800}[key]
            sample = np.interp(np.arange(size)*event[3], np.arange(len(clip)), clip)
            channel = pcm
            if key == "facade":
                # Opposite reflections can start in the same video frame.
                # Match each high-frequency attack on its own dominant speaker.
                side = int(np.argmax(direction(event)[0])) if track else int(event[4] > 0)
                filt = butter(3, 1300, fs=48000, btype="highpass", output="sos")
                channel = sosfilt(filt, audio[:, side])
                sample = sosfilt(filt, sample)
            values.append(match(channel, sample, frame*BLOCK))
        ok = [(delay, conf) for delay, conf in values if conf > .12]
        print(key, len(ok), "sur", len(values), "• décalages en ms et corrélations",
              np.round(values, 3).tolist())
        if key == "pouls":
            assert len(ok) == 7
        if key == "reprise":
            assert len(ok) == 1
        if key == "facade":
            assert len(ok) == 2
            assert max(abs(delay) for delay, _ in ok) < 16
        assert max(abs(delay) for delay, _ in ok) < 1000/24


def verify(root, dest, trigger=False):
    # Progressive shots are deferred until the current camera pose is final.
    # The direct driver fires before the simulation step instead.
    prefix = "Detente" if trigger else "Souffle"
    for mission in (0, 15):
        file = dest / f"{prefix}-{mission}.mp4"
        folder = root / f"front{mission}"
        rows = verify_picture(file, folder, "ear", 288, 35 if trigger else 34)
        focus = []
        for _, state, _, sounds in rows:
            assert state == "play"
            assert [event[1] for event in sounds if event[1] in THEMES] == [THEMES[mission//5]]
            focus.append(next(event[2] for event in sounds if event[1] == "suspens"))
        assert focus[0] < -65 and focus[100] > -10 and focus[220] < -65
        assert [n for n, event in beginnings(rows, "shot") if len(event) == 4] == [146]
        beats = list(beginnings(rows, "pouls"))
        assert len(beats) == 7 and beats[0][0] == 42
        assert np.all(np.diff([event[2] for _, event in beats]) > 0)
        assert np.all(np.diff(np.diff([n for n, _ in beats])) <= 0)
        assert [n for n, _ in beginnings(rows, "reprise")] == [156]
        echoes = list(beginnings(rows, "facade"))
        assert len(echoes) == 2
        assert echoes[0][1][4]*echoes[1][1][4] < 0
        for frame, event in echoes:
            distance = np.linalg.norm(event[4:7])
            wait = (frame-146+int(not trigger))/24
            assert -.001 <= wait-2*distance/343 < .043
            weights, blocked = direction(event)
            assert not blocked
            print(f"Retour à {distance:.1f} m • image {frame} • gains 5.1", weights.round(3))
        check_tracks(file, 288, 146)
        for track in (0, 1):
            listen(file, track, rows)
    print("Deux prises et quatre pistes vérifiées.")


if __name__ == "__main__":
    verify(Path(sys.argv[1]), Path(sys.argv[2]), "--trigger" in sys.argv[3:])
