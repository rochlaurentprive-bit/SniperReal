"""Verify each captured frame, the two materials and all three trigger events."""
import csv
from pathlib import Path
import sys

from check_barrage_films import beginnings
from check_photo_films import verify_picture
from check_return_films import check_tracks
from film_levels import cue_offset


def check(take, movie):
    with (take / 'depot.csv').open() as f:
        rows = list(csv.DictReader(f))
    winter = len(rows) == 216
    total, last = (216, 184) if winter else (240, 204)
    assert len(rows) == total
    cues = [50, 100, last]
    for frame, row in enumerate(rows):
        assert int(row['Image']) == frame and float(row['Vie']) > 0
        assert int(row['Tirs']) == sum(frame >= n for n in cues)
        assert int(row['Étape']) == int(frame >= last)
    assert float(rows[last]['Angle']) < 10
    assert float(rows[50]['Angle']) == float(rows[100]['Angle']) == 54
    assert abs(float(rows[-1]['X']) - float(rows[0]['X'])) > 2
    events = verify_picture(movie, take, 'depot', total, 22 if winter else 23)
    assert all(e[1] == 'play' for e in events)
    assert [n for n, s in beginnings(events, 'shot') if len(s) == 4] == cues
    for n, sound in [(50, 'impact_wood'), (100, 'impact_steel'), (last, 'hit')]:
        assert [i for i, _ in beginnings(events, sound)] == [n], sound
    print('Bois, acier et objectif confirmés aux images', *cues)
    check_tracks(movie, total, cues[0])
    for frame in cues[1:]:
        for track in (0, 1):
            shift, corr = cue_offset(movie, track, frame, 1., 'shot')
            print(f'Tir {frame} · piste {track + 1} · {shift/48:+.2f} ms · corrélation {corr:.3f}')
            assert abs(shift) <= 576 and corr >= .25


if __name__ == '__main__':
    check(*map(Path, sys.argv[1:]))
