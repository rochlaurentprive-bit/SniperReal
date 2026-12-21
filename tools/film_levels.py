"""Balance archive mixes by constant gain, preserving the dynamics of each shot."""
import re
import subprocess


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


def mix(stereo, surround, duration, fade):
    # Trim the engine's empty shutdown frames before measuring. Use one
    # constant gain per track, leaving headroom for overshoots after AAC.
    effects = f"atrim=end={duration},afade=t=out:st={duration-fade:.2f}:d={fade}"
    tracks = [level(p, effects) for p in (stereo, surround)]
    target = min([-20.] + [integrated - peak - 1.7 for integrated, peak in tracks])
    result = []
    for i, (integrated, peak) in enumerate(tracks):
        gain = target - integrated
        print(f"Mix {i} • {integrated:.1f} LUFS • {peak:.1f} dBTP • gain {gain:+.1f} dB")
        result.extend([f"-filter:a:{i}", effects + f",volume={gain:.1f}dB"])
    return result
