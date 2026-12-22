"""Short first-person cut with the game's own stereo output.
Compare with the raw PCM and check all three shots after encoding.
"""
from pathlib import Path
import json
import subprocess
import sys
import numpy as np
from scipy.signal import correlate

from film_levels import level


def audio(file):
    raw = subprocess.check_output(["ffmpeg", "-v", "error", "-t", "8", "-i", file,
                                   "-map", "0:a:0", "-ar", "48000", "-ac", "2", "-f", "f32le", "-"])
    return np.frombuffer(raw, "<f4").reshape(-1, 2)


def shots(data):
    source = audio(Path(__file__).resolve().parents[1]/"sound"/"shot.ogg").mean(axis=1)[:7200]
    for frame in (58, 111, 185):
        section = data[frame*2000-4500:frame*2000+11600].mean(axis=1)
        corr = correlate(section, source, mode="valid")
        pos = int(corr.argmax())
        score = corr[pos]/(np.linalg.norm(source)*np.linalg.norm(section[pos:pos+len(source)]))
        yield frame, pos-4500, score


def verify(folder, out):
    raw = folder / "play.avi"
    ref = audio(raw)
    offsets = [shift for _, shift, score in shots(ref) if score > .35]
    assert len(offsets) == 3
    delay = -int(np.median(offsets))
    assert abs(delay) < 2400
    print(f"Compensation pour le film {delay/48:+.1f} ms")
    if delay >= 0:
        sync = f"adelay={delay}S:all=1"
        ref = np.pad(ref, ((delay, 0), (0, 0)))
    else:
        sync = f"atrim=start_sample={-delay},asetpts=PTS-STARTPTS,apad"
        ref = ref[-delay:]
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-threads", "2", "-i", raw,
                    "-t", "8", "-map", "0:v:0", "-map", "0:a:0",
                    "-c:v", "libx264", "-threads", "2", "-preset", "veryfast", "-crf", "19",
                    "-pix_fmt", "yuv420p", "-vf", "fade=out:st=7.8:d=0.2",
                    "-c:a", "aac", "-b:a", "224k", "-af", sync + ",volume=-1.5dB,afade=t=out:st=7.8:d=0.2",
                    "-metadata", "title=Ligne de brume • Bayeux • Stéréo du jeu",
                    "-movflags", "+faststart", out], check=True)
    video, sound = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-show_streams", "-of", "json", out]))["streams"]
    assert int(video["nb_frames"]) == 192 and sound["channels"] == 2
    data = audio(out)
    assert abs(len(data)-48000*8) < 1024
    score = [np.corrcoef(a[:372000], b[:372000])[0, 1] for a, b in zip(ref.T, data.T)]
    print("Stéréo Godot • corrélations des canaux", np.round(score, 4))
    assert min(score) > .97
    for frame, shift, confidence in shots(data):
        print(f"Tir {frame} • décalage {shift/48:.1f} ms • corrélation {confidence:.3f}")
        assert abs(shift) <= 240 and confidence > .35
    print("Niveau et crête", level(out))
    subprocess.run(["ffmpeg", "-v", "error", "-xerror", "-i", out, "-map", "0", "-f", "null", "-"], check=True)


if __name__ == "__main__":
    verify(*map(Path, sys.argv[1:]))
