"""Check two captured missions, map pause, radio cue and shot in both mixes."""
from pathlib import Path
import sys

from check_barrage_films import beginnings, check_attacks, crossing
from check_photo_films import verify_picture
from check_return_films import check_tracks
from film_levels import cue_offset


def starts(rows, name):
    return [frame for frame, _ in beginnings(rows, name)]


def check(takes, films):
    movie = films / "Liaison-air-sol.mp4"
    rows = verify_picture(movie, takes / "recon", "recon", 336, 32)
    assert [frame for frame, state, _, _ in rows if state == "pause"] == list(range(154, 220))
    assert all(state in ("play", "pause") for _, state, _, _ in rows)
    assert starts(rows, "signal") == [59]
    # The player's dry trigger is local, the patrol is spatialised.
    shots = list(beginnings(rows, "shot"))
    assert [n for n, cue in shots if len(cue) == 4] == [286]
    assert [n for n, cue in shots if len(cue) == 10] == [260, 269, 276, 287, 325, 329]
    assert len(starts(rows, "passage")) == 1
    assert len(starts(rows, "salve")) == len(starts(rows, "revers")) == 2
    assert all(any(e[1] == "estuaire" for e in events) == (state == "play")
               for _, state, _, events in rows)
    for track in range(2):
        shift, confidence = cue_offset(movie, track, 59, 1., "signal")
        print(f"Récepteur • piste {track+1} • {shift/48:+.2f} ms")
        assert abs(shift) < 576 and confidence > .25
    check_tracks(movie, 336, 286)
    check_attacks(movie, rows)

    movie = films / "Sous-les-sapins.mp4"
    rows = verify_picture(movie, takes / "film", "snow", 288, 22)
    crossing(rows, 3)
    assert starts(rows, "shot") == starts(rows, "arc") == [76]
    check_tracks(movie, 288, 76)
    check_attacks(movie, rows)
    print("Liaison, carte, reprise, deux tirs du joueur, six tirs adverses et destruction du poste radio vérifiés.")


if __name__ == "__main__":
    check(*map(Path, sys.argv[1:]))
