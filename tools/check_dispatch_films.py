"""Validate continuous dispatch footage against the game, its logs and its audio."""
import argparse
import csv
from pathlib import Path

from check_barrage_films import beginnings
from check_photo_films import verify_picture
from check_return_films import check_tracks
from film_levels import cue_offset


def rows(folder, name):
    with (folder / name).open(encoding="utf-8") as data:
        return list(csv.DictReader(data))


def validate(folder, movie, full=False):
    count = 864 if full else 240
    events = verify_picture(movie, folder, "vol", count, 81 if full else 38)
    opening = rows(folder, "vol.csv")
    assert [int(r["Image"]) for r in opening] == list(range(240))
    assert (float(opening[0]["X"]), float(opening[0]["Z"])) == (0., 58.)
    assert all(float(r["Vie"]) == 100 and int(r["Contacts"]) == 0 for r in opening)
    assert all(int(r["Parti"]) == (i >= 101) for i, r in enumerate(opening))
    assert all(int(r["Accroupi"]) == (i >= 72) for i, r in enumerate(opening))
    assert float(opening[101]["Distance"]) < 1.23
    assert float(opening[101]["Envoi"]) == 1.25
    assert float(opening[116]["Trappe"]) < -1.9 and float(opening[145]["Hauteur"]) > 4
    # The guards use spatial instances of the same clip as the local shot.
    shots = [(n, len(e)) for n, e in beginnings(events, "shot")]
    assert shots == ([(278, 4), (349, 10), (361, 10)] if full else [])
    assert [n for n, _ in beginnings(events, "plumes")] == [101]
    cue = next(beginnings(events, "plumes"))[1]
    check_tracks(movie, count, 278 if full else None)
    for track in range(2):
        offset, confidence = cue_offset(movie, track, 101, cue[3], "plumes")
        print(f"Loquet • piste {track+1} • {offset/48:+.2f} ms • corrélation {confidence:.3f}")
        assert abs(offset) <= 576 and confidence >= .25
    if full:
        trace = rows(folder, "route.csv")
        assert [int(r["Image"]) for r in trace] == list(range(240, 864))
        for n, row in enumerate(trace, 240):
            assert int(row["Messages"]) == int(n >= 409)
            assert int(row["Passage"]) == (2 if n >= 633 else 0)
            assert int(row["Mission"]) == 1 + int(n >= 633)
            assert int(row["Tirs"]) == int(278 <= n < 633)
            assert events[n][1] == row["Mode"]
        assert [(r["Image"], r["Mode"]) for n, r in enumerate(trace)
                if n == 0 or r["Mode"] != trace[n-1]["Mode"]] == [
            ("240", "play"), ("409", "win"), ("633", "intro"), ("824", "play")]
        alt = rows(Path(__file__).resolve().parents[1] / "docs", "postes-0.42.0.csv")[1]
        for axis in ("X", "Z"):
            assert float(trace[-1][axis]) == float(alt["Passage " + axis])
        print("Mission 01 réussie • une lettre • départ bis de la mission 02 atteint")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path)
    parser.add_argument("movie", type=Path)
    parser.add_argument("--full", action="store_true")
    args = parser.parse_args()
    validate(args.folder, args.movie, args.full)
