"""Compare the same ten cinematic samples in two Android resource packs."""
import csv
import sys
from pathlib import Path


def load(path):
    with (path / "Ouverture.csv").open(encoding="utf-8") as stream:
        rows = list(csv.reader(stream))[1:]
    assert len(rows) == 10
    assert len({front for front, *_ in rows}) == 5
    assert [mode for _, mode, *_ in rows] == ["Normal", "Éco"] * 5
    return rows


def compare(before, after, output):
    table = []
    for a, b in zip(load(before), load(after)):
        assert a[:3] == b[:3], (a, b)
        calls, primitives = map(int, a[3:5])
        now, faces = map(int, b[3:5])
        assert min(calls, primitives, now, faces) > 0
        table.append([*a[:3], calls, now, now-calls, primitives, faces, faces-primitives])
    for full, eco in zip(table[::2], table[1::2]):
        assert eco[0] == full[0] and eco[2] == full[2]
        assert eco[4] < full[4] and eco[7] < full[7], (eco, full)
    with output.open("w", encoding="utf-8", newline="") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(["Front", "Mode", "Temps en s", "Appels 0.26.0",
                         "Appels 0.27.0", "Variation appels", "Primitives 0.26.0",
                         "Primitives 0.27.0", "Variation primitives"])
        writer.writerows(table)


if __name__ == "__main__":
    compare(*map(Path, sys.argv[1:]))
