"""Match both delivered takes to individual frames, shutter events and two audio mixes."""
import json
from pathlib import Path
import subprocess
import sys

import numpy as np
from PIL import Image

from check_takes import decode
from film_levels import cue_offset


def verify_picture(movie, folder, prefix, count, expected):
    streams = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-show_streams", "-of", "json", movie
    ]))["streams"]
    video, stereo, surround = streams
    assert video["codec_name"] == "h264" and video["avg_frame_rate"] == "24/1"
    assert (video["width"], video["height"]) == (1280, 720)
    assert (stereo["channels"], surround["channels"]) == (2, 6)
    match_frames(movie, folder, prefix, count, expected)
    log = [json.loads(row) for row in (folder / "sound.jsonl").read_text().splitlines()]
    assert len(log) == count
    return log


def match_frames(movie, folder, prefix, count, expected):
    frames = np.frombuffer(decode(movie, "-filter_threads", "1", "-vf",
                                 "scale=320:180:flags=area,format=gray", "-f", "rawvideo"),
                           dtype=np.uint8).reshape(count, 180, 320)
    errors = []
    for p in sorted(folder.glob(prefix + "-???.png")):
        frame = int(p.stem[-3:])
        if frame >= count - 11:
            continue  # final fade
        with Image.open(p) as img:
            reference = img.convert("L").resize((320, 180), Image.Resampling.BOX)
        error = np.abs(frames[frame].astype(float) - np.asarray(reference)).mean()
        if error > 2.:
            raise ValueError(f"{p.name} • écart {error:.2f}/255")
        errors.append(error)
    assert len(errors) == expected
    print(f"{movie.name} • {count} images • {len(errors)} témoins • écart maximal {max(errors):.2f}/255")


def verify(movie, folder, prefix, count, exposure, expected):
    log = verify_picture(movie, folder, prefix, count, expected)
    assert next(frame for frame, _, _, events in log if any(e[1] == "shutter" for e in events)) == exposure
    assert not any(e[1] == "shot" for row in log for e in row[-1])
    for i, channels in enumerate([2, 6]):
        raw = decode(movie, "-map", f"0:a:{i}", "-ar", "48000", "-f", "f32le")
        pcm = np.frombuffer(raw, dtype="<f4").reshape(-1, channels)
        assert abs(len(pcm) - count * 2000) < 2048
        assert np.isfinite(pcm).all() and np.all(pcm.std(axis=0) > .001)
        shift, confidence = cue_offset(movie, i, exposure, 1., "shutter")
        print(f"{channels} canaux • obturateur {shift/48:+.2f} ms • corrélation {confidence:.3f}")
        if abs(shift) > 576 or confidence < .25:
            raise ValueError("Obturateur désynchronisé ou absent")


if __name__ == "__main__":
    road, parcel, first, second = map(Path, sys.argv[1:])
    verify(first, road, "photo", 432, 300, 13)
    verify(second, parcel, "air", 216, 72, 11)
