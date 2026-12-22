"""Check frame correspondence, team behaviour and both soundtracks."""
from pathlib import Path
import sys

from check_barrage_films import beginnings, check_attacks
from check_photo_films import verify_picture
from check_return_films import check_tracks
from sweep_report import collect


def verify(folder, movie):
    log = verify_picture(movie, folder, 'sweep', 288, 21)
    assert all(row[1] == 'play' for row in log)
    for key, count in [('passage', 1), ('salve', 2), ('revers', 2), ('shot', 0)]:
        assert len(list(beginnings(log, key))) == count, key
    check_tracks(movie, 288)
    check_attacks(movie, log)
    # Drop the process-specific audio object IDs only.
    return [(n, state, mode, [e[1:] for e in events]) for n, state, mode, events in log]


if __name__ == '__main__':
    player, patrol, first, second = map(Path, sys.argv[1:])
    collect(player, patrol)
    a = verify(player, first)
    b = verify(patrol, second)
    assert a == b, "Les événements audio ne coïncident pas"
    print("288 relevés sonores identiques hors identifiants du moteur")
