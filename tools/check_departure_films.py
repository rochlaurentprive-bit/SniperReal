"""Match music, engines and spatial events to the delivered 0.36 cut."""
from functools import lru_cache
import json
from pathlib import Path
import subprocess
import sys

import numpy as np
from scipy.signal import correlate

from check_barrage_films import beginnings, THEMES

RATE = 12000
SOUND = Path(__file__).resolve().parents[1] / "sound"


@lru_cache(None)
def mono(path, index=0):
    return np.frombuffer(subprocess.check_output([
        "ffmpeg", "-v", "error", "-xerror", "-i", path, "-map", f"0:a:{index}", "-ar", str(RATE),
        "-ac", "1", "-f", "f32le", "-"]), dtype="<f4")


def score(sound, theme, origin):
    # Use three bell attacks. The Ardennes solo also plays glass partials.
    # Fit the two voices jointly, then subtract the other voice when
    # locating each part independently in the encoded mix.
    keys = (theme, "courrier")
    lo, hi = RATE//2, 5*RATE//2
    refs = [mono(SOUND / f"coda_{key}.ogg") for key in keys]
    basis = np.column_stack([ref[lo:hi] for ref in refs])
    n = origin * (RATE//24)
    gain = np.linalg.lstsq(basis, sound[n+lo:n+hi], rcond=None)[0]
    assert np.all(gain > 0)
    for i, key in enumerate(keys):
        cue = basis[:, i]
        other = refs[1-i][lo-360:hi+360]
        part = sound[n+lo-360:n+hi+360] - other*gain[1-i]
        values = correlate(part, cue, mode="valid")
        k = int(values.argmax())
        confidence = values[k] / (np.linalg.norm(cue)*np.linalg.norm(part[k:k+len(cue)]))
        print(f"{key} à l’image {origin} • corrélation {confidence:.3f} • écart {(k-360)/12:.2f} ms")
        assert confidence > .11 and abs(k-360) <= 60


def verify(folder, movie, montage):
    rows = [json.loads(row) for row in (folder / "sound.jsonl").read_text().splitlines()]
    starts = [65*i for i in range(5)] if montage else [586]
    assert [i for i, _ in beginnings(rows, "coda_courrier")] == starts
    for i, n in enumerate(starts):
        assert [frame for frame, _ in beginnings(rows, "coda_"+THEMES[i])] == [n]
        assert all(any(e[1] == "coda_courrier" for e in x[-1]) for x in rows[n:n+60])
    for channel in [0, 1]:
        print(movie.name, "stéréo" if channel == 0 else "5.1")
        samples = mono(movie, channel)
        for i, n in enumerate(starts):
            score(samples, THEMES[i], n)
    if not montage:
        pairs = []
        for frame, state, _, events in rows:
            keys = {x[1]: x for x in events}
            if state != "play" or "passage" not in keys or "ailier" not in keys:
                continue
            lead, wing = keys["passage"], keys["ailier"]
            assert lead[0] != wing[0] and len(lead) == len(wing) == 10
            assert np.linalg.norm(np.subtract(lead[4:7], wing[4:7])) > 16
            pairs.append((frame, lead[3], wing[3]))
        assert len(pairs) > 200 and min(x[1] for x in pairs) < .94 and max(x[2] for x in pairs) > 1.08
        assert not any(e[1].startswith("coda_") for row in rows[750:] for e in row[-1])
        print(len(pairs), "images de jeu avec deux moteurs distincts")


if __name__ == "__main__":
    source, destination = map(Path, sys.argv[1:])
    verify(source / "signaux", destination / "Signaux.mp4", True)
    verify(source / "finale", destination / "Bayeux.mp4", False)
