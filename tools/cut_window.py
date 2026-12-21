"""Encode window_take.gd. Reuse the picture when mastering an existing take."""
import argparse
from pathlib import Path
import subprocess

import film_surround
from film_levels import mix


def encode(folder, output, picture):
    trace = folder / "sound.jsonl"
    if len(trace.read_text().splitlines()) != 216:
        raise ValueError("La prise doit comprendre 216 images.")
    stereo = folder / "play.avi"
    surround = folder / "surround.wav"
    film_surround.main(trace, surround)
    video = ["-c:v", "copy"] if picture else [
        "-vf", "fade=out:st=8.58:d=0.42", "-c:v", "libx264", "-preset", "fast",
        "-crf", "18", "-pix_fmt", "yuv420p"
    ]
    paths = ["-i", picture] if picture else []
    subprocess.run([
        "ffmpeg", "-v", "error", "-y", "-i", stereo, "-i", surround, *paths,
        "-map", "2:v" if picture else "0:v", "-map", "0:a", "-map", "1:a",
        "-t", "9", *video, *mix(stereo, surround, 9, .42),
        "-c:a", "aac", "-b:a:0", "192k", "-b:a:1", "448k",
        "-metadata:s:a:0", "title=Jeu stéréo", "-metadata:s:a:1", "title=Mixage 5.1",
        "-metadata", "title=Ligne de brume • Mission 16", "-movflags", "+faststart", output,
    ], check=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--picture", type=Path, help="Already encoded picture with fade")
    args = parser.parse_args()
    encode(args.folder, args.output, args.picture)
