"""Check gameplay capture timing, optical response and the cues of both mixes."""
import csv
from pathlib import Path
import sys

from check_photo_films import verify_picture
from check_return_films import check_tracks
from film_levels import cue_offset


def compare(reference, other):
    # A rendered control and its headless rectangle can round the drag
    # position differently by one float32 coordinate step.
    with other.open(encoding="utf8") as src:
        replay = list(csv.DictReader(src))
    assert len(reference) == len(replay) == 240
    peak = 0.
    for row, check in zip(reference, replay):
        assert row.keys() == check.keys()
        for key in row:
            if key in ("Champ", "Consigne"):
                error = abs(float(row[key]) - float(check[key]))
                assert error < .000002, (row["Image"], key, error)
                peak = max(peak, error)
            else:
                assert row[key] == check[key], (row["Image"], key)
    print(f"Relecture de {other.parent.name} • écart optique maximal {peak:.8f}")


def verify(folder, movie, mission, comparisons=()):
    log = verify_picture(movie, folder, "bague", 240, 32)
    with (folder / "bague.csv").open(encoding="utf8") as source:
        rows = list(csv.DictReader(source))
    assert len(rows) == len(log) and (mission in ("11", "16"))
    for path in comparisons:
        compare(rows, Path(path))
    powers = set()
    clicks = {}
    shot = None
    for i, (row, (frame, phase, _, sounds)) in enumerate(zip(rows, log)):
        assert i == frame == int(row["Image"]) and phase == "play"
        power = float(row["Consigne"])
        powers.add(round(10 * power))
        assert 6 <= power <= 10 and float(row["Vie"]) > 0
        assert int(row["Tirs"]) == (i >= 166)
        if 155 <= i <= 165:
            assert abs(54 / float(row["Champ"]) - power) < .002 and 8 < power < 8.5
        for voice, key, _, pitch, *spatial in sounds:
            if key == "detent":
                clicks.setdefault(voice, (frame, pitch))
            if key == "shot" and not spatial and shot is None:
                shot = frame
    assert (min(powers), max(powers)) == (60, 100)
    assert len(powers) == (28 if mission == "11" else 35)
    assert len(clicks) == 6 and shot == 166 and rows[-1]["Étape"] == "1"
    assert all(int(rows[n]["Réglage"]) for n, _ in clicks.values())
    check_tracks(movie, len(rows), shot)
    # Check a click during the forward sweep independently of the later shot.
    frame, pitch = list(clicks.values())[2]
    for track in (0, 1):
        shift, score = cue_offset(movie, track, frame, pitch, "detent", "highpass=f=1100")
        print(f"Cran {frame} • piste {track+1} • {shift/48:+.2f} ms • corrélation {score:.3f}")
        assert abs(shift) <= 576 and score >= .22
    print(f"Mission {mission} • {len(powers)} valeurs au dixième • {len(clicks)} clics • 1 tir")


if __name__ == "__main__":
    verify(Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3], sys.argv[4:])
