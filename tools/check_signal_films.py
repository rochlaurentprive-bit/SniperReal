"""Check rescue scenes, the fire, the four salvos and exact gameplay in the APK take."""
import json
import sys
from pathlib import Path

from check_barrage_films import beginnings, THEMES
from check_escort_films import mission
from check_photo_films import verify_picture
from check_return_films import check_tracks
from film_levels import cue_offset


def strikes(rows, film, starts):
    bursts = list(beginnings(rows, "beacon"))
    assert len(bursts) == len(starts)
    for (n, event), expected in zip(bursts, starts, strict=True):
        assert abs(expected - n) <= 1 and event[3] == 1 and len(event) == 10
        positions = [(i, x) for i, _, _, active in rows for x in active if x[0] == event[0]]
        assert 45 <= len(positions) <= 51
        assert positions[0][1][5] < positions[19][1][5]
        assert all(-5 < x[6] < -1.5 for _, x in positions)
        assert positions[-1][1][2] < -25
        for track in (0, 1):
            offset, corr = cue_offset(film, track, n, event[3], "beacon")
            print(f"Signal {n} • piste {track+1} • {offset/48:+.2f} ms • corrélation {corr:.3f}")
            assert abs(offset) < 480 and corr > .25


def montage(folder, film):
    log = verify_picture(film, folder, "signal", 360, 32)
    check_tracks(film, 360)
    for n, state, _, active in log:
        assert state == "win"
        assert [e[1] for e in active if e[1] in THEMES] == [THEMES[min(n//65, 4)]]
    strikes(log, film, [17 + 65 * i for i in range(5)])


def bayeux(folder, film):
    mission(folder, film)
    log = [json.loads(line) for line in (folder / "sound.jsonl").read_text().splitlines()]
    assert all((state == "win") == (n >= 586) for n, state, _, _ in log)
    strikes(log, film, [603])


if __name__ == "__main__":
    take, path, film = sys.argv[1:]
    {"signaux": montage, "mission": bayeux}[take](Path(path), Path(film))
