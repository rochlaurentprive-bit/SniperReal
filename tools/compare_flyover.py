"""Compare the flypast cost on the same hardware and fixed camera pairs."""
import csv
from pathlib import Path
import sys


def read(path):
    result = {}
    with path.open(encoding="utf-8") as stream:
        rows = csv.reader(stream)
        next(rows)
        for area, eco, frame, *values in rows:
            key = area, eco, frame
            assert key not in result
            result[key] = tuple(map(int, values))
    assert len(result) == 30 and len({k[0] for k in result}) == 5
    return result


def compare(old, new, report):
    baseline = read(old)
    candidate = read(new)
    assert baseline.keys() == candidate.keys()
    with report.open("w", encoding="utf-8", newline="") as output:
        log = csv.writer(output, lineterminator="\n")
        log.writerow(["Front", "Éco", "Image", "Appels survol avant", "Appels survol après",
                      "Primitives survol avant", "Primitives survol après",
                      "Primitives scène avant", "Primitives scène après"])
        for eco in ("Non", "Oui"):
            sums = [0] * 6
            for key, (d0, d1, p0, p1) in baseline.items():
                if key[1] != eco:
                    continue
                c0, c1, q0, q1 = candidate[key]
                if (d0, p0) != (c0, q0):
                    raise ValueError(f"Charge hors survol différente en {key}")
                values = (d1-d0, c1-c0, p1-p0, q1-q0, p1, q1)
                if not (0 < q1-q0 < p1-p0 and 0 < c1-c0 < d1-d0):
                    raise ValueError(f"Régression en {key} {values}")
                sums = [a+b for a, b in zip(sums, values)]
                log.writerow([*key, *values])
            draw, calls, large, small, total, current = sums
            print(f"Éco {eco} • appels {draw/15:.2f} → {calls/15:.2f} • "
                  f"survol {100*(1-small/large):.2f} % de primitives en moins • "
                  f"scène {100*(1-current/total):.2f} % de primitives en moins")


if __name__ == "__main__":
    compare(*map(Path, sys.argv[1:]))
