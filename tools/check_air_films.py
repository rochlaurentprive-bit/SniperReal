"""Check the two Android resource captures against Godot images and audio cues."""
from pathlib import Path
import sys

from check_barrage_films import beginnings, check_attacks, crossing
from check_photo_films import verify_picture
from check_return_films import check_tracks


def check(snow, watch, game, flight):
    rows = verify_picture(game, snow, "snow", 288, 22)
    crossing(rows, 3)
    assert [n for n, _ in beginnings(rows, "shot")] == [76]
    assert [n for n, _ in beginnings(rows, "arc")] == [76]
    check_tracks(game, 288, 76)
    check_attacks(game, rows)

    rows = verify_picture(flight, watch, "watch", 168, 18)
    assert all(state == "play" for _, state, _, _ in rows)
    assert not list(beginnings(rows, "shot"))
    assert len(list(beginnings(rows, "passage"))) == 1
    assert len(list(beginnings(rows, "salve"))) == 2
    assert len(list(beginnings(rows, "revers"))) == 2
    assert all(any(e[1] == "estuaire" for e in events) for _, _, _, events in rows)
    engines = [e for _, _, _, events in rows for e in events if e[1] == "passage"]
    assert engines[0][3] > 1 and engines[-1][3] < 1
    check_tracks(flight, 168)
    check_attacks(flight, rows)
    print("Deux passages, quatre détonations, quatre échos et tir sur le poste radio vérifiés.")


if __name__ == "__main__":
    check(*map(Path, sys.argv[1:]))
