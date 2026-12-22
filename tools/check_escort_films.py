"""Run against the three rendered folders, followed by the delivery directory."""
import csv
import sys
from pathlib import Path

from check_barrage_films import beginnings, check_attacks
from check_photo_films import verify_picture
from check_return_films import check_tracks
from escort_report import record
from film_levels import cue_offset


def sample(folder, movie, pad):
    with (folder / "escort.csv").open(encoding="utf8") as f:
        rows = list(csv.DictReader(f))
    assert len(rows) == 288
    for n, r in enumerate(rows):
        assert int(r["Image"]) == n
        assert int(r["Ordre"]) == (0 if n < 18 else 2 if 92 <= n < 140 else 1)
        assert float(r["Vie"]) == 100
    assert len({(r["AgentX"], r["AgentZ"]) for r in rows[92:140]}) == 1
    assert float(rows[119]["Accroupi"]) >= .98
    assert float(rows[-1]["Trajet"]) > 6 and float(rows[-1]["Visee"]) > .99
    assert f"pad {str(pad).lower()} stage " in (folder / "run.log").read_text()
    log = verify_picture(movie, folder, "escort", 288, 26)
    assert not list(beginnings(log, "shot"))
    check_tracks(movie, 288)
    if list(beginnings(log, "salve")):
        check_attacks(movie, log)


def mission(folder, movie):
    data = record(folder)
    log = verify_picture(movie, folder, "route", 792, 48)
    check_tracks(movie, 792)
    shots = list(beginnings(log, "shot"))
    assert [n for n, _ in shots] == [58, 111, 185]
    for j, (n, event) in enumerate(shots):
        assert data[n-1][-1] == j and data[n][-1] == j + 1
        for track in range(2):
            shift, corr = cue_offset(movie, track, n, event[3], "shot")
            print(f"Tir {j+1} • piste {track+1} • {shift/48:+.2f} ms • corrélation {corr:.3f}")
            assert abs(shift) <= 576 and corr >= .25
    if list(beginnings(log, "salve")):
        check_attacks(movie, log)


if __name__ == "__main__":
    normandy, provence, full, out = map(Path, sys.argv[1:])
    sample(normandy, out / "Marcel.mp4", False)
    sample(provence, out / "Andre.mp4", True)
    mission(full, out / "Bayeux.mp4")
