"""Verify the timing of the two decoy takes, including the spatial gravel cue."""
from pathlib import Path
import sys

from check_takes import check_frames
from film_levels import pebble_offset


def review(folder, movie, prefix, frames, stills, impact):
    paths = sorted(folder.glob(f"{prefix}-???.png"))
    if len(paths) != stills:
        raise ValueError(f"{movie.name} • nombre de captures incorrect")
    samples = [(int(p.stem.split("-")[1]), p) for p in paths]
    check_frames(movie, [(n, p) for n, p in samples if 2 <= n < frames - 11], frames)
    for track in (0, 1):
        shift, confidence = pebble_offset(movie, track, impact, 1.04)
        print(f"Piste {track+1} • contact {shift/48:+.2f} ms • corrélation {confidence:.3f}")
        if abs(shift) > 576 or confidence < .25:
            raise ValueError("Contact désynchronisé ou bruitage absent")


if __name__ == "__main__":
    game, patrol, first, second = map(Path, sys.argv[1:])
    review(game, first, "diversion", 432, 18, 232)
    review(patrol, second, "watch", 216, 14, 16)
