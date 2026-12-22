"""Match two films with frame captures, five scores and acoustic travel times."""
from pathlib import Path
import sys
import numpy as np

from check_photo_films import verify_picture
from check_return_films import check_tracks
from film_surround import direction
from film_levels import cue_offset

THEMES = ("estuaire", "lavande", "sapins", "givre", "acier")


def beginnings(rows, key):
    seen = set()
    for n, _, _, sources in rows:
        for e in sources:
            if e[1] == key and e[0] not in seen:
                seen.add(e[0])
                yield n, e


def crossing(rows, region):
    for _, state, _, cues in rows:
        assert state == "play"
        assert [e[1] for e in cues if e[1] in THEMES] == [THEMES[region]]
        assert len([e for e in cues if e[1] in ("veille", "guet", "urgence")]) == 3
    shots = list(beginnings(rows, "salve"))
    echoes = list(beginnings(rows, "revers"))
    assert len(shots) == len(echoes) == 2
    assert len(list(beginnings(rows, "passage"))) == 1
    # The aircraft moves from right to left relative to the actual listener.
    motors = [e for row in rows for e in row[-1] if e[1] == "passage"]
    assert motors[0][4] > 30 and motors[90][4] < -30
    assert motors[0][3] > 1 and motors[90][3] < 1
    for j, ((n, direct), (m, echo)) in enumerate(zip(shots, echoes)):
        distance = np.linalg.norm(direct[4:7])
        elapsed = (n - rows[0][0] + 1) / 24 - 1.88 - .63*j
        assert -.001 <= elapsed - distance / 343 <= 1/24 + .001
        assert m > n and direct[4] * echo[4] < 0
        a, _ = direction(direct)
        b, _ = direction(echo)
        assert (a[0]-a[1])*(b[0]-b[1]) < 0
        print(f"{THEMES[region]} • {distance:.1f} m • détonation {n} • écho {m}")


def check_attacks(path, rows):
    for track in range(2):
        offsets = []
        for n, e in beginnings(rows, "salve"):
            shift, confidence = cue_offset(path, track, n, e[3], "salve")
            if abs(shift) > 720 or confidence < .45:
                raise ValueError((path, track, n, shift, confidence))
            offsets.append(abs(shift)/48)
        print(f"Salves • piste {track+1} • écart maximal {max(offsets):.2f} ms")


def check(first, second, action, tour):
    rows = verify_picture(action, first, "snow", 288, 22)
    crossing(rows, 3)
    assert [n for n, _ in beginnings(rows, "shot")] == [76]
    assert [n for n, _ in beginnings(rows, "arc")] == [76]
    check_tracks(action, 288, 76)
    check_attacks(action, rows)
    rows = verify_picture(tour, second, "sky", 480, 40)
    for z in range(5):
        crossing(rows[96*z:96*z+96], z)
    check_tracks(tour, 480)
    check_attacks(tour, rows)
    print("Vérifiés • 5 thèmes, 12 détonations, 12 échos et destruction de la radio")


if __name__ == "__main__":
    check(*map(Path, sys.argv[1:]))
