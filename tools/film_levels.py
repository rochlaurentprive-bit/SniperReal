"""Balance archive mixes by constant gain, preserving the dynamics of each shot."""
import json
from pathlib import Path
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


def pebble_offset(path, track, frame, pitch):
    return cue_offset(path, track, frame, pitch, "gravel")


def cue_offset(path, track, frame, pitch, key, filters='anull'):
    """Locate a known, short attack in either mix, in samples at 48 kHz."""
    from scipy.signal import correlate

    def mono(sound, index, fx='anull'):
        buf = subprocess.check_output([
            "ffmpeg", "-v", "error", "-i", sound, "-map", f"0:a:{index}", "-af", fx,
            "-ac", "1", "-ar", "48000", "-f", "f32le", "-"
        ])
        return np.frombuffer(buf, dtype="<f4")

    original = mono(Path(__file__).resolve().parents[1] / "sound" / f"{key}.ogg", 0)
    cue = np.interp(np.arange(3200) * pitch, np.arange(len(original)), original)
    origin = frame * 2000
    signal = mono(path, track, filters)[origin - 3600:origin + 6800]
    corr = correlate(signal, cue, mode="valid")
    best = int(corr.argmax())
    norm = np.linalg.norm(cue) * np.linalg.norm(signal[best:best + len(cue)])
    return best - 3600, float(corr[best] / max(norm, .000001))


def cue_delay(stereo, trace):
    """Return a signed stereo timing correction in milliseconds."""
    if not trace.is_file():
        return 0
    seen = set()
    marks = []
    rows = list(map(json.loads, trace.read_text().splitlines()))
    # A hit on the observer or the radio can leave no terrain impact.
    # Locate the player's local trigger in the stereo recording.
    if any(e[1] in ("passage", "salve") for row in rows for e in row[-1]):
        for frame, _, _, sources in rows:
            shot = next((s for s in sources if s[1] == "shot" and len(s) == 4), None)
            if shot is not None and frame >= 2:
                shift, confidence = cue_offset(stereo, 0, frame, shot[3], "shot")
                if confidence > .25 and abs(shift) <= 2304:
                    return round(-shift / 48)
                break
    # On a dispatch take the near-field latch is audible before the wings.
    for frame, _, _, sources in rows:
        latch = next((s for s in sources if s[1] == "plumes"), None)
        if latch is not None and frame >= 2:
            shift, confidence = cue_offset(stereo, 0, frame, latch[3], "plumes")
            if confidence > .25 and abs(shift) <= 2304:
                return round(-shift / 48)
            break
    # A positional impact can arrive later than a local sound in the engine.
    # Prefer the non-spatial shutter over a distant gravel hit in a photo take.
    for frame, _, _, sources in rows:
        shutter = next((s for s in sources if s[1] == "shutter"), None)
        if shutter is not None and frame >= 2:
            shift, confidence = cue_offset(stereo, 0, frame, shutter[3], "shutter")
            if confidence > .25 and abs(shift) <= 2304:
                return round(-shift / 48)
            break
    for frame, _, _, sources in rows:
        starts = {s[1] for s in sources if s[0] not in seen}
        seen.update(s[0] for s in sources)
        if "gravel" in starts and frame >= 2:
            pitch = next(s[3] for s in sources if s[1] == "gravel")
            shift, confidence = pebble_offset(stereo, 0, frame, pitch)
            if confidence > .25 and abs(shift) <= 2304:
                return round(-shift / 48)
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


def before_shot(stereo, trace, delay):
    """Bridge different start latencies of the 3D reports and the local shot."""
    if delay <= 0 or not trace.is_file():
        return ""
    seen, salvos = set(), []
    for frame, _, _, events in map(json.loads, trace.read_text().splitlines()):
        for e in events:
            if e[0] in seen:
                continue
            seen.add(e[0])
            if e[1] == "salve":
                salvos.append((frame, e[3]))
            if e[1] != "shot" or len(e) != 4:
                continue
            if len(salvos) != 2 or frame - salvos[-1][0] < 9:
                return ""
            shifts = [cue_offset(stereo, 0, n, pitch, "salve") for n, pitch in salvos]
            if any(conf < .45 or not 0 < shift < 1600 for shift, conf in shifts):
                return ""
            lead = np.mean([s for s, _ in shifts])/48000
            # Crossfade during the decay, with no time stretch or pitch change.
            cut = (frame - 4.5)/24
            print(f"Recalage des salves • {-1000*lead:.1f} ms")
            return (f"asplit=2[pre][post];[pre]atrim=start={lead:.6f}:end={cut+lead+.03:.6f},"
                    f"asetpts=PTS-STARTPTS[early];[post]atrim=start={cut-delay/1000-.03:.6f},"
                    "asetpts=PTS-STARTPTS[late];[early][late]acrossfade=d=0.06,")
    return ""


def whistle_offsets(path, track, frame):
    """Measure both notes separately in the occupied band, even under the score."""
    from scipy.signal import butter, correlate, sosfilt

    band = butter(5, [1450, 2040], fs=48000, btype="bandpass", output="sos")

    def extract(source, index):
        raw = subprocess.check_output([
            "ffmpeg", "-v", "error", "-i", source, "-map", f"0:a:{index}",
            "-ac", "1", "-ar", "48000", "-f", "f32le", "-"
        ])
        return sosfilt(band, np.frombuffer(raw, dtype="<f4"))

    sample = extract(Path(__file__).resolve().parents[1] / "sound/whistle.ogg", 0)
    audio = extract(path, track)
    # At 48 kHz the 24 fps clock has exactly 2,000 samples per frame.
    for start, size in [(0, 4800), (11520, 12000)]:
        cue = sample[start:start+size]
        pos = 2000 * frame + start
        window = audio[pos-4800:pos+size+4800]
        peak = int(correlate(window, cue, mode="valid").argmax())
        norm = np.linalg.norm(window[peak:peak+size]) * np.linalg.norm(cue)
        yield peak - 4800, float(window[peak:peak+size] @ cue / max(norm, .000001))


def return_to_spatial(stereo, trace, delay):
    """Remove the local shot correction before a later positional whistle."""
    if not trace.is_file() or delay <= 0:
        return ""
    first = None
    for frame, _, _, events in map(json.loads, trace.read_text().splitlines()):
        if first is None and any(e[1] == "shot" and len(e) == 4 for e in events):
            first = frame
        if not any(e[1] == "whistle" for e in events):
            continue
        if first is None or frame - first < 18:
            return ""
        notes = list(whistle_offsets(stereo, 0, frame))
        if any(conf < .55 or abs(offset) > 1800 for offset, conf in notes):
            return ""
        correction = delay / 1000 + np.mean([n[0] for n in notes]) / 48000
        if not .005 < correction < .08:
            return ""
        # Crossfade in the decay, leaving pitch and both transients intact.
        cut = frame / 24 - .23
        print(f"Recalage du sifflet • {-1000*correction:.2f} ms")
        return (f"asplit=2[local][world];[local]atrim=end={cut+.03:.6f}[front];"
                f"[world]atrim=start={cut+correction-.03:.6f},asetpts=PTS-STARTPTS[back];"
                "[front][back]acrossfade=d=0.06,")
    return ""


def align_radio(stereo, trace, offset):
    """Move just the local mono radio cue in the original stereo recording.

    The non-spatial receiver can lead the nearby spatial bursts in a take
    mastered for positional sound. Cancel its measured early copy and reinsert the same PCM
    at the cue-sheet time. Do not shift aircraft, score or explosions.
    """
    for frame, _, _, events in map(json.loads, trace.read_text().splitlines()):
        for event in events:
            if event[1] != "signal" or len(event) != 4 or event[3] != 1.:
                continue
            delta, confidence = cue_offset(stereo, 0, frame, 1., "signal",
                                           offset.rstrip(",") or "anull")
            origin = frame * 2000
            if abs(delta) < 96:
                return offset
            if confidence < .25 or abs(delta) > 3000 or origin + delta < 0:
                raise ValueError("Signal de liaison non localisé dans la prise stéréo")
            print(f"Recalage du récepteur • {-delta/48:+.2f} ms")
            # FFmpeg movie sources use a filter-escaped path. The asset name
            # is fixed and relative to the project root.
            if not Path("sound/signal.ogg").is_file():
                raise ValueError("Lancer le montage depuis la racine du projet")
            return (offset + "aformat=sample_fmts=fltp:channel_layouts=stereo[base];"
                    "amovie=sound/signal.ogg,aresample=48000,pan=stereo|c0=c0|c1=c0,"
                    f"volume={event[2]}dB,asplit=2[before][after];"
                    f"[before]volume=-1,adelay={origin+delta}S:all=1[remove];"
                    f"[after]adelay={origin}S:all=1[insert];"
                    "[base][remove][insert]amix=inputs=3:duration=first:normalize=0,")
    raise ValueError("Signal de liaison absent")


def listening_offset(delay):
    """Align the 12 s test driver's local cues without delaying 3D reflections.

    Godot records the local player roughly one audio block before spatial
    sounds. Join the two timing references in the decay, never on a transient.
    Keep the actual stereo samples, with no generated or replaced effects.
    """
    if not 0 < delay < 41:
        return ""
    shot = 146/24
    joins = [(1.97, .04), (3.39, .05), (shot+.037, .014), (shot+.342, .036), (8.2, .04)]
    count = len(joins)+1
    graph = f"asplit={count}" + "".join(f"[a{i}]" for i in range(count)) + ";"
    for i in range(count):
        shift = delay/1000 if i%2 == 0 else 0
        start = joins[i-1][0] - joins[i-1][1]/2 - shift if i else 0
        end = joins[i][0] + joins[i][1]/2 - shift if i < len(joins) else 12.
        graph += f"[a{i}]atrim=start={start:.8f}:end={end:.8f},asetpts=PTS-STARTPTS,"
        graph += f"adelay={delay}:all=1[x0];" if i == 0 else f"anull[x{i}];"
    last = "[x0]"
    for i, (_, width) in enumerate(joins):
        graph += f"{last}[x{i+1}]acrossfade=d={width}"
        if i < len(joins)-1:
            last = f"[z{i}]"
            graph += last + ";"
    return graph + ","


def mix(stereo, surround, duration, fade, radio=False, listening=False, fold=False):
    # Trim the engine's empty shutdown frames before measuring. Use one
    # constant gain per track, leaving headroom for overshoots after AAC.
    effects = f"atrim=end={duration},afade=t=out:st={duration-fade:.2f}:d={fade}"
    delay = 0 if fold else cue_delay(stereo, stereo.parent / "sound.jsonl")
    print(f"Recalage stéréo • {delay} ms")
    offset = ""
    if listening and 0 < delay < 41:
        offset = listening_offset(delay)
    elif delay < 0:
        offset = f"atrim=start={-delay/1000:.3f},asetpts=PTS-STARTPTS,"
    elif delay > 0:
        offset = before_shot(stereo, stereo.parent / "sound.jsonl", delay) or f"adelay={delay}:all=1,"
    offset += return_to_spatial(stereo, stereo.parent / "sound.jsonl", delay)
    if radio:
        offset = align_radio(stereo, stereo.parent / "sound.jsonl", offset)
    if fold:
        # Alternate local shots and positional bursts share the logged frame clock.
        # Measure the stereo fold separately, keeping directional cues and headroom.
        stereo = surround
        offset = "pan=stereo|FL=FL+0.707*FC+0.707*BL+0.4*LFE|FR=FR+0.707*FC+0.707*BR+0.4*LFE,"
    filters = [offset + effects, effects]
    tracks = [level(p, fx) for p, fx in zip((stereo, surround), filters, strict=True)]
    # Tame isolated near-field peaks before gain matching. Compensate
    # lookahead so the impact stays aligned with the source footage.
    if tracks[0][0] - tracks[0][1] - 1.7 < -21.:
        filters[0] += ",alimiter=limit=.40:attack=5:release=75:level=0:latency=1"
        tracks[0] = level(stereo, filters[0])
    target = min([-20.] + [integrated - peak - 1.7 for integrated, peak in tracks])
    result = []
    for i, (integrated, peak) in enumerate(tracks):
        gain = target - integrated
        print(f"Mix {i} • {integrated:.1f} LUFS • {peak:.1f} dBTP • gain {gain:+.1f} dB")
        result.extend([f"-filter:a:{i}", filters[i] + f",volume={gain:.1f}dB"])
    return result
