"""Audit the uncut take, ammunition at each frame and the two encoded mixes."""
from pathlib import Path
import csv
import sys

from check_barrage_films import beginnings
from check_photo_films import verify_picture
from check_return_films import check_tracks
from film_levels import cue_offset


def verify(folder, movie):
    with (folder / 'geste.csv').open(encoding='utf8') as f:
        rows = list(csv.DictReader(f))
    assert len(rows) == 240
    pad = rows[118]["Prévu"] == "1"
    fire = [32, 68, 159] if pad else [32, 68]
    seats = [122] if pad else [122, 138]
    end = 143 if pad else 160
    for i, r in enumerate(rows):
        assert int(r["Image"]) == i and float(r["Vie"]) > 0
        shots = sum(i >= n for n in fire)
        count = sum(i >= n for n in seats)
        planned = (1 if pad and i >= 118 else 2) if 96 <= i < end else 0
        assert int(r["Tirs"]) == shots and int(r["Prévu"]) == planned, i
        assert int(r["Magasin"]) == 5 - shots + count and int(r["Réserve"]) == 30 - count, i
        assert (float(r["Restant"]) > 0.) == bool(planned)
        assert int(r["Extraction"]) == int(any(n+10 <= i <= n+11 for n in fire)), i
        assert int(r["Douille"]) == int(any(n+12 <= i <= n+21 for n in fire)), i
        if pad:
            assert int(r["Étape"]) == int(i >= 159)
    if pad:
        assert float(rows[159]["Angle"]) < 10
    starts = [i for i, r in enumerate(rows) if r["Main"] == "1" and rows[i-1]["Main"] == "0"]
    assert len(starts) == len(seats)
    assert all(rows[n-1]["Main"] == "1" and rows[n]["Main"] == "0" for n in seats)
    events = verify_picture(movie, folder, "geste", 240, 41)
    assert all(r[1] == "play" for r in events)
    assert [i for i, e in beginnings(events, 'shot') if len(e) == 4] == fire
    assert [i for i, e in beginnings(events, 'seat')] == seats
    assert [i for i, e in beginnings(events, 'lift')] == [103]
    latch = [i for i, e in beginnings(events, 'latch')]
    # At 24 Hz the full cycle can land exactly on the 420 ms threshold.
    # The CSV rounds that sample, while the engine compares the full float.
    assert len(latch) == 1 and 96 < latch[0] < end, latch
    before, after = (float(rows[i]["Restant"]) for i in (latch[0] - 1, latch[0]))
    assert before >= .42 - 1e-9 and after <= .42 + 1e-9, (latch, before, after)
    print(f"{len(fire)} tirs · insertions {seats} · verrouillage sonore {latch} · prêt à l’image {end}")
    check_tracks(movie, 240)
    for key, cues in [("shot", fire), ("seat", seats), ("latch", latch)]:
        for frame in cues:
            for track in [0, 1]:
                shift, strength = cue_offset(movie, track, frame, 1., key)
                print(f"{key} {frame} · piste {track+1} · écart {shift/48:+.2f} ms · corrélation {strength:.3f}")
                assert abs(shift) < 2000 and strength > .1


if __name__ == "__main__":
    verify(*map(Path, sys.argv[1:]))
