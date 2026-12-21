"""Balance archive mixes by constant gain, preserving the dynamics of each shot."""
import json
import re
import subprocess

import numpy as np


def level(path, filters="anull"):
    audio = subprocess.run([
        "ffmpeg", "-hide_banner", "-nostats", "-i", path, "-map", "0:a:0",
        "-af", filters + ",ebur128=peak=true", "-f", "null", "-"
    ], stderr=subprocess.PIPE, text=True, check=True)
    summary = audio.stderr.rsplit("Summary:", 1)[-1]
    loudness = re.search(r"I:\s+([-\d.]+) LUFS", summary)
    peak = re.search(r"Peak:\s+([-\d.]+) dBFS", summary)
    if not (loudness and peak):
        raise ValueError(f"Mesure indisponible pour {path}")
    return float(loudness[1]), float(peak[1])


def shot_delay(stereo, trace):
    """Match the captured stereo attack to the shot frame used by the offline mix."""
    if not trace.is_file():
        return 0
    seen = set()
    marks = []
    for frame, _, _, sources in map(json.loads, trace.read_text().splitlines()):
        starts = {s[1] for s in sources if s[0] not in seen}
        seen.update(s[0] for s in sources)
        if "shot" in starts and any(k.startswith("impact_") for k in starts):
            marks.append(round(frame * 1000 / 24))
    if not marks:
        return 0
    pcm = subprocess.check_output([
        "ffmpeg", "-v", "error", "-i", stereo, "-map", "0:a:0",
        "-ar", "48000", "-ac", "2", "-f", "f32le", "-"
    ])
    audio = np.frombuffer(pcm, dtype="<f4")
    # Work in milliseconds. Reject ambiguous attacks, including loud background
    # effects, rather than moving the whole track on the strength of one peak.
    bins = audio[:audio.size // 96 * 96].reshape(-1, 96)
    rms = np.sqrt(np.mean(bins ** 2, axis=1))
    delays = []
    for t in marks:
        if t < 85 or t + 45 > len(rms):
            continue
        levels = rms[t - 85:t + 45]
        floor = np.median(levels[:26])
        loud = levels > max(3 * floor, .30 * levels.max())
        edges = np.flatnonzero(loud[:-2] & loud[1:-1] & loud[2:])
        if len(edges) and 0 < 85 - edges[0] <= 45:
            delays.append(85 - int(edges[0]))
    if len(delays) != len(marks) or max(delays) - min(delays) > 16:
        return 0
    return round(float(np.median(delays)))


def mix(stereo, surround, duration, fade):
    # Trim the engine's empty shutdown frames before measuring. Use one
    # constant gain per track, leaving headroom for overshoots after AAC.
    effects = f"atrim=end={duration},afade=t=out:st={duration-fade:.2f}:d={fade}"
    delay = shot_delay(stereo, stereo.parent / "sound.jsonl")
    print(f"Recalage stéréo • {delay} ms")
    filters = [f"adelay={delay}:all=1," + effects if delay else effects, effects]
    tracks = [level(p, fx) for p, fx in zip((stereo, surround), filters, strict=True)]
    target = min([-20.] + [integrated - peak - 1.7 for integrated, peak in tracks])
    result = []
    for i, (integrated, peak) in enumerate(tracks):
        gain = target - integrated
        print(f"Mix {i} • {integrated:.1f} LUFS • {peak:.1f} dBTP • gain {gain:+.1f} dB")
        result.extend([f"-filter:a:{i}", filters[i] + f",volume={gain:.1f}dB"])
    return result
