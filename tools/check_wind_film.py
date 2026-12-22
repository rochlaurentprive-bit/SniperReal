"""Verify the original stereo track and five in-engine weather takes."""
from pathlib import Path
import json
import subprocess
import sys

import numpy as np

from check_photo_films import match_frames
from check_takes import decode


def verify(folder, movie):
    info = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-show_streams", "-of", "json", movie
    ]))
    video, audio = info["streams"]
    assert video["codec_name"] == "h264" and video["avg_frame_rate"] == "24/1"
    assert (video["width"], video["height"]) == (1280, 720)
    assert audio["channels"] == 2 and audio["codec_name"] == "aac"
    match_frames(movie, folder, "wind", 360, 14)
    pcm = np.frombuffer(decode(movie, "-map", "0:a:0", "-ar", "48000", "-f", "f32le"),
                        dtype="<f4").reshape(-1, 2)
    assert abs(len(pcm) - 720000) < 2048 and np.isfinite(pcm).all()
    for i in range(5):
        clip = pcm[i*144000:(i+1)*144000]
        level = clip.std(axis=0)
        assert min(level) > .001
        print(f"Plan {i+1} • stéréo {level[0]:.4f} / {level[1]:.4f}")
    print("Cinq plans vérifiés")


if __name__ == "__main__":
    verify(*map(Path, sys.argv[1:]))
