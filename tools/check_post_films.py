"""Verify both language-neutral audio cues and the French dispatch archive."""
from pathlib import Path
import argparse
import json

from check_barrage_films import beginnings
from check_dispatch_films import rows, validate
from check_photo_films import verify_picture
from check_return_films import check_tracks
from film_levels import cue_offset


def stamp(movie, events, expected):
    hits = list(beginnings(events, "cachet"))
    assert [n for n,_ in hits] == expected, hits
    for frame, event in hits:
        assert len(event)==10 and event[4] > 0., "stamp position"
        for i in [0, 1]:
            shift, confidence = cue_offset(movie, i, frame, event[3], "cachet")
            print(f"Cachet • image {frame} • piste {i+1} • {shift/48:+.2f} ms • corrélation {confidence:.3f}")
            assert abs(shift) <= 576 and confidence >= .28


def check(folder, movie, mail):
    if mail:
        events = verify_picture(movie,folder,"archive",384,42)
        check_tracks(movie,384)
        trace = rows(folder, "archive.csv")
        assert len(trace) == 384
        for n, row in enumerate(trace):
            assert int(row["Image"]) == n
            assert row["État"] == events[n][1] == ("menu" if n < 204 else "intro" if n < 264 else "play")
            assert int(row["Mission"]) == (1 if n < 204 else 16)
            assert int(row["Pli"]) == (1 if 16 <= n < 106 else 20 if 106 <= n < 204 else 0)
            assert int(row["Encre"]) == int(66 <= n < 106 or 156 <= n < 204)
        post = rows(Path(__file__).resolve().parents[1]/"docs","postes-0.42.0.csv")[15]
        for axis in ("X","Z"):
            assert post["Passage "+axis] == trace[264][axis]
        stamp(movie,events,[66,156])
        print("Archives 01 et 20 • passage 16 • commandes tactiles")
    else:
        validate(folder,movie,True)
        events = [json.loads(line) for line in (folder/"sound.jsonl").read_text().splitlines()]
        frame, = [n for n,_ in beginnings(events,"cachet")]
        # A non-integral step can cross the trigger on the next simulation tick.
        assert 526 <= frame <= 527 and events[frame][1]=="win"
        stamp(movie,events,[frame])


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('folder',type=Path)
    parser.add_argument('movie',type=Path)
    parser.add_argument('--mail',action='store_true')
    args = parser.parse_args()
    check(args.folder,args.movie,args.mail)
