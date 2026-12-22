"""Export the two time trials with original rendered frames, all available offline."""
import json
from pathlib import Path
import sys

from diversion_report import encode


def build(takes, output):
    data = json.loads((takes / "patrol.json").read_text())
    a, b = data["runs"]
    assert len(a) == len(b) == 288 and a[:30] == b[:30]
    assert all(len(x["team"]) == 6 and x["player"] == y["player"] for x, y in zip(a, b))
    assert [i for i, f in enumerate(b) if f["reports"]] == list(range(100, 288))
    assert a[-1]["hp"] < 100 and b[-1]["hp"] == 100 and b[-1]["contacts"] == 0
    shots = sorted((takes / "film").glob("watch-???.png"))
    assert len(shots) == 23
    data["still"] = [[int(p.stem[-3:]), encode(p)] for p in shots]
    template = Path(__file__).with_name("witness.html").read_text(encoding="utf-8")
    output.write_text(template.replace("__RUNS__", json.dumps(data, separators=(",", ":"))), encoding="utf-8")


if __name__ == "__main__":
    build(*map(Path, sys.argv[1:]))
