"""Cross-check two gameplay clips against Godot frames, mixer cues and inputs."""
from pathlib import Path
import sys
from check_barrage_films import beginnings, crossing, check_attacks, THEMES
from check_photo_films import verify_picture
from check_return_films import check_tracks


def shots(rows, expected, hostile):
    # soundscape.gd emits a four-field local shot for the player and a
    # positional AudioStreamPlayer3D event at each patrol member's muzzle.
    local, remote = [], []
    for frame, event in beginnings(rows, "shot"):
        assert len(event) in (4, 10)
        if len(event) == 4:
            local.append(frame)
        else:
            assert sum(x*x for x in event[4:7]) > 0
            remote.append(frame)
    assert local == expected, local
    assert len(remote) == hostile, remote
    print(f"Tirs du joueur {local} • patrouilles {remote}")


def check(run, film, course, ardennes, pad=None, rhine=None):
    for folder, movie, prefix, count, witnesses, region in [
        (run, course, "carry", 240, 29, 0), (film, ardennes, "snow", 288, 22, 3)
    ]:
        rows = verify_picture(movie, folder, prefix, count, witnesses)
        crossing(rows, region)
        expected = [76] if region == 3 else []
        shots(rows, expected, 0 if region == 3 else 4)
        assert [n for n, _ in beginnings(rows, "arc")] == expected
        check_tracks(movie, count, 76 if region == 3 else None)
        check_attacks(movie, rows)
    if pad is None and rhine is None:
        print("Vérifiés • 51 images témoins et tir sur la radio")
        return
    # The stick follows the aircraft here, so its horizontal position relative
    # to the listener remains near centre during the second half.
    rows = verify_picture(rhine, pad, "pad", 168, 17)
    assert all(state == "play" and any(e[1] == THEMES[4] for e in voices)
               for _, state, _, voices in rows)
    shots(rows, [], 4)
    for cue, count in [("salve", 2), ("revers", 2), ("passage", 1)]:
        assert len(list(beginnings(rows, cue))) == count
    assert "issues []" in (pad / "run.log").read_text()
    check_tracks(rhine, 168)
    check_attacks(rhine, rows)
    print("Vérifiés • 68 images témoins, 3 thèmes, 6 salves, 6 échos et tir sur la radio")


if __name__ == "__main__":
    check(*map(Path, sys.argv[1:]))
