"""Pixel parity on the same Mesa machine, not measurements on an Android GPU."""
from pathlib import Path
import csv
import sys
import numpy as np

from landscape_report import pixels


def shots(base):
    with (base / 'depots.csv').open(encoding='utf8') as source:
        rows = list(csv.reader(source))[1:]
    expected = {f'{z}-{mode}-{pose}' for z in range(5) for mode in ('normal', 'eco')
                for pose in ('depot', 'visee')}
    assert len(rows) == 20 and {r[0] for r in rows} == expected
    return {row[0]: row[1:] for row in rows}


def verify(desktop, es, output):
    ref, alt = shots(desktop), shots(es)
    report = []
    for frame, first in ref.items():
        second = alt[frame]
        assert first[0] == second[0] and first[3:] == second[3:]
        assert min(map(int, second[1:3])) > 0
        diff = np.abs(pixels(desktop, frame) - pixels(es, frame))
        assert diff.shape == (720, 1280, 3)
        changed = 100 * (diff.max(axis=2) > 32).mean()
        assert diff.mean() < 1.0 and changed < 1.0, frame
        report.append([frame, first[0], *first[1:3], *second[1:3], round(diff.mean(), 6),
                       round(changed, 6)])
    with output.open('w', encoding='utf8', newline='') as f:
        writer = csv.writer(f, lineterminator='\n')
        writer.writerow(['Vue', 'Région', 'Appels GL', 'Primitives GL', 'Appels ES', 'Primitives ES',
                         'Écart moyen sur 255', 'Pixels modifiés de plus de 32 niveaux (%)'])
        writer.writerows(report)
    print('20 vues Mesa GL et ES · écart moyen maximal', max(r[-2] for r in report))


if __name__ == '__main__':
    verify(*map(Path, sys.argv[1:]))
