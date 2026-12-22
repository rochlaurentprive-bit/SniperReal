"""Build an alternate 5.1 film mix from a 24 fps Godot sound.jsonl cue sheet.

The game's stereo track is kept separately. Each cue carries gain, pitch and,
for emitters, listener-local coordinates, falloff and obstruction status.
"""
from collections import defaultdict
from functools import lru_cache
import json
from pathlib import Path
import subprocess
import sys

import numpy as np
from scipy.io.wavfile import write
from scipy.signal import butter, sosfilt

SR = 48000
BLOCK = SR // 24
ASSETS = {p.stem: p for p in (Path(__file__).resolve().parents[1] / "sound").glob("*.ogg")}
MUSIC = {"affut", "suspens", "veille", "guet", "urgence", "estuaire", "lavande", "sapins", "givre", "acier"}
# FL, FR, FC, LFE, BL, BR. Wrap the rear pair through 180 degrees.
ANGLES = (-250, -110, -30, 0, 30, 110, 250)
ORDER = (5, 4, 0, 2, 1, 5, 4)


@lru_cache(None)
def source(key):
    raw = subprocess.check_output(["ffmpeg", "-v", "error", "-i", str(ASSETS[key]),
                                   "-ar", str(SR), "-ac", "2", "-f", "f32le", "-"])
    return np.frombuffer(raw, "<f4").reshape(-1, 2)


def low(x, hz):
    return sosfilt(butter(3, hz, fs=SR, output="sos"), x)


def direction(event):
    x, y, z, unit, limit, blocked = event[4:]
    angle = np.degrees(np.arctan2(x, -z))
    right = int(np.searchsorted(ANGLES, angle))
    mix = (angle - ANGLES[right-1]) / (ANGLES[right] - ANGLES[right-1])
    weights = np.zeros(6)
    weights[ORDER[right-1]] = np.cos(mix * np.pi / 2)
    weights[ORDER[right]] = np.sin(mix * np.pi / 2)
    distance = np.linalg.norm([x, y, z])
    falloff = min(1., unit / max(1., distance))
    if limit:
        falloff *= max(0., 1 - distance / limit)
    return weights * falloff, float(blocked)


def interpolate(values, count):
    return np.interp(np.arange(count), np.arange(len(values)) * BLOCK, values)


def render(track, key, cues):
    start = cues[0][0] * BLOCK
    events = [event for _, event in cues]
    count = len(events) * BLOCK
    gain = interpolate([10 ** (event[2] / 20) for event in events], count)
    pitch = interpolate([event[3] for event in events], count)
    cursor = np.cumsum(pitch) - pitch
    data = source(key)
    if key in MUSIC | {"air", "cloche", "pinsons", "cigales", "moulin", "scierie",
                       "corbeaux", "groupe", "rafales", "presse", "vapeur"}:
        cursor %= len(data)
    signal = np.column_stack([np.interp(cursor, np.arange(len(data)), side, right=0)
                              for side in data.T])
    gain[-240:] *= np.linspace(1, 0, 240)
    sample = signal * gain[:, None]
    mono = sample.mean(axis=1)
    if cues[-1][0] - cues[0][0] + 1 != len(cues):
        # A pause or mute suspends the source cursor. Scatter the mixed blocks
        # back onto their original film frames, keeping the silent intervals.
        block = np.zeros((count, 6))
    else:
        block = track[start:start + count]
    if len(events[0]) == 10:
        pan, wall = zip(*(direction(event) for event in events))
        amount = interpolate(wall, count)
        mono = mono * (1 - amount) + low(mono, 1150) * (.5 * amount)
        for channel, weights in enumerate(zip(*pan)):
            block[:, channel] += mono * interpolate(weights, count)
    elif key in MUSIC or key.startswith("coda_"):
        block[:, :2] += sample
        block[:, 2] += .14 * mono
    elif key == "air":
        block[:, :2] += .66 * sample
        block[:, 4:] += .71 * sample[:, ::-1]
    else:
        block[:, :2] += .49 * sample
        block[:, 2] += .74 * mono
    if not np.shares_memory(track, block):
        for j, (frame, _) in enumerate(cues):
            track[frame*BLOCK:(frame+1)*BLOCK] += block[j*BLOCK:(j+1)*BLOCK]


def main(path, output):
    groups = defaultdict(list)
    rows = Path(path).read_text().splitlines()
    if not rows:
        raise ValueError("The cue sheet is empty")
    for index, line in enumerate(rows):
        frame, _, _, events = json.loads(line)
        if frame != index:
            raise ValueError("Discontinuous capture")
        for event in events:
            groups[event[0], event[1]].append((index, event))
    track = np.zeros((len(rows) * BLOCK, 6))
    for (_, key), cues in groups.items():
        render(track, key, cues)
    # Early stereo reflections at the rear and a filtered low-frequency send.
    for side, delay in enumerate([3371, 4603]):
        reflection = low(track[:, side] + .55 * track[:, 2], 3400)
        track[delay:, 4+side] += reflection[:-delay] * .23
    track[:, 3] = low(track.sum(axis=1), 93) * .33
    track[-18240:] *= np.linspace(1., 0., 18240)[:, None]
    track = np.tanh(track * 1.52)
    track *= .85 / max(.001, np.abs(track).max())
    levels = np.sqrt(np.mean(track**2, axis=0))
    print(len(rows), "frames", len(groups), "sources", "RMS", levels.round(5))
    if not np.isfinite(track).all() or min(levels) < .0005:
        raise ValueError("Missing or invalid audio channel")
    write(output, SR, (track * 32767).astype("<i2"))


if __name__ == "__main__":
    main(*sys.argv[1:])
