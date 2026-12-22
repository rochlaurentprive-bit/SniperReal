"""Check both map recordings against their engine stills, cues and game states."""
from pathlib import Path
import sys

from check_photo_films import verify_picture
from check_return_films import check_tracks


def check(normandy, vosges, first, second):
    for folder, movie, key, count, witnesses, start, stop, shot in [
        (normandy, first, "chart", 360, 15, 12, 112, 162),
        (vosges, second, "trail", 336, 13, 10, 94, None),
    ]:
        log = verify_picture(movie, folder, key, count, witnesses)
        for n, (frame, state, _, events) in enumerate(log):
            assert frame == n
            expected = "pause" if start <= n < stop else "play"
            if shot and n >= 315:
                expected = "win"
            assert state == expected, (n, expected, state)
            if state == "pause":
                assert [e[1] for e in events] == ["air"], (frame, events)
        # The local trigger uses a 2D voice. Guard shots use spatial
        # voices with the same sample, position, range and occlusion.
        reports = {}
        for n, _, _, cues in log:
            for event in cues:
                if event[1] == "shot":
                    reports.setdefault(event[0], (n, len(event)))
        player = [n for n, size in reports.values() if size == 4]
        guards = [n for n, size in reports.values() if size == 10]
        assert player == ([shot] if shot else []), player
        assert len(guards) == (2 if shot else 3), guards
        print(f"Tirs du joueur {player} • tirs de la patrouille {guards}")
        check_tracks(movie, count, shot)
    print("Carte, reprise, tir, survol et déplacement sans tir du joueur vérifiés.")


if __name__ == "__main__":
    check(*map(Path, sys.argv[1:]))
