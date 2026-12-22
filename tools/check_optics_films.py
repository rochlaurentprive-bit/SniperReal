"""Compare the three optical takes with engine frames, local events and decoded tracks."""
import json
from pathlib import Path
import sys

from check_barrage_films import beginnings, check_attacks
from check_photo_films import verify_picture
from check_return_films import check_tracks
from check_takes import check_frames
from film_levels import cue_offset


def events(rows, expected):
    for key, frames in expected.items():
        # Local shots have no position. The patrol can fire while the player reloads.
        observed = [n for n, e in beginnings(rows, key) if len(e) == 4]
        if frames != observed:
            raise ValueError((key, observed, frames))
        print(key, observed)


def check(takes, movies):
    watch = movies / "Les-ailes-du-matin.mp4"
    flight = verify_picture(watch, takes / "watch", "watch", 168, 18)
    assert all(state == "play" for _, state, _, _ in flight)
    assert not list(beginnings(flight, "shot"))
    for key, expected in [("passage", 1), ("salve", 2), ("revers", 2)]:
        assert len(list(beginnings(flight, key))) == expected
    check_tracks(watch, 168)
    check_attacks(watch, flight)

    bolt = movies / "Au-clocher.mp4"
    play = verify_picture(bolt, takes / "jeu", "bolt", 240, 30)
    assert all(state == "play" for _, state, _, _ in play)
    events(play, {"shot": [32, 68], "bolt": [40, 76], "lift": [103], "seat": [122, 138], "latch": [150]})
    assert [n for n, _ in beginnings(play, "impact_glass")] == [32, 68]
    check_tracks(bolt, 240, 32)
    for stream in range(2):
        shift, confidence = cue_offset(bolt, stream, 68, 1., "shot")
        print(f"Second tir {shift/48:+.2f} ms • corrélation {confidence:.3f}")
        if abs(shift) > 576 or confidence < .25:
            raise ValueError("Second tir mal synchronisé")

    closeup = movies / "Acier-et-noyer.mp4"
    scenes = [(r * 48 + n, takes / "acier" / f"region-{r}-{n:02d}.png")
              for r in range(5) for n in (0, 23, 47)]
    check_frames(closeup, scenes[1:-1])
    rows = list(map(json.loads, (takes / "acier" / "sound.jsonl").read_text().splitlines()))
    assert len(rows) == 240
    events(rows, {"shot": [105], "bolt": [113], "lift": [151], "seat": [170], "latch": [181]})
    check_tracks(closeup, 240, 105)


if __name__ == "__main__":
    check(*map(Path, sys.argv[1:]))
