"""Compare 240 engine ticks against the baseline and the two encoded soundtracks."""
import csv
from pathlib import Path
import sys

from check_photo_films import verify_picture
from check_return_films import check_tracks
from check_barrage_films import beginnings


def read(folder):
    with (folder / "abri.csv").open(encoding="utf8") as f:
        data = list(csv.DictReader(f))
    assert len(data) == 240
    return data


def compare(folder, baseline):
    new, old = read(folder), read(baseline)
    pad = int(new[-1]["Tirs"]) == 1
    for n, (now, prior) in enumerate(zip(new, old)):
        for k in ["Image", "X", "Z", "Accroupi", "Tirs", "Angle", "Étape"]:
            assert now[k] == prior[k], (k, n)
        assert int(now["Image"]) == n
        assert int(now["Herbes"]) == (n >= (66 if pad else 67))
        assert int(now["Accroupi"]) == (2 <= n < (240 if pad else 179))
        assert int(now["Dissimulé"]) == ((110 <= n < 190) if pad else (98 <= n < 179))
        assert int(now["Étape"]) == int(now["Tirs"]) == (pad and n >= 208)
        assert float(now["Vie"]) == 100.
        if int(now["Dissimulé"]):
            assert now["En vue"] == "0" and float(now["Repos"]) >= .649
        if pad and n >= 208:
            assert float(now["Repos"]) == 0.
    start, end = [next(n for n, r in enumerate(t) if int(r["Contacts"])) for t in (old, new)]
    assert (start, end) == ((126, 202) if pad else (127, 208))
    assert new[150]["État"] == ("3" if pad else "0")
    print(f"240 positions, postures, tirs, angles et étapes identiques • premier contact {start} → {end} • gain {(end-start)/24:.3f} s")
    return pad, start, end


def verify(folder, movie, baseline):
    pad, _, _ = compare(folder, baseline)
    events = verify_picture(movie, folder, "abri", 240, 34)
    assert all(r[1] == "play" for r in events)
    assert [n for n, _ in beginnings(events, "shot")] == ([208] if pad else [])
    assert len(list(beginnings(events, "step"))) >= 3
    check_tracks(movie, 240, 208 if pad else None)


if __name__ == "__main__":
    verify(*map(Path, sys.argv[1:]))
