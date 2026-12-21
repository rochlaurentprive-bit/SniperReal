"""Encode the 240 in-engine frames from column.gd or villages.gd with two film mixes."""
import json
from pathlib import Path
import subprocess
import sys

import film_surround
from film_levels import mix


def encode(folder, output):
    trace = folder / "sound.jsonl"
    if len(trace.read_text().splitlines()) != 240:
        raise ValueError("Le tournage doit contenir cinq plans de 48 images.")
    surround = folder / "surround.wav"
    film_surround.main(trace, surround)
    campaign = Path("campaign.gd").read_text()
    regions, dates = [json.JSONDecoder().raw_decode(
        campaign.split("const " + key + " = ", 1)[1])[0] for key in ["REGIONS", "DATES"]]
    filters = [
        "drawbox=x=41:y=608:w=294:h=78:color=0x0d1719@0.72:t=fill",
        "drawbox=x=41:y=608:w=4:h=78:color=0xe4bc73:t=fill",
    ]
    for i, (region, date) in enumerate(zip(regions, dates, strict=True)):
        for caption, y, size, colour, font in [
                (region.upper(), 617, 30, "0xfffbf0", "CondBold"),
                (date, 655, 16, "0xf5cf90", "Regular")]:
            filters.append(
                f"drawtext=fontfile=art/OpenSans-{font}.ttf:text='{caption}'"
                f":x=63:y={y}:fontsize={size}:fontcolor={colour}"
                f":enable='between(n,{48*i},{48*i+47})'")
    filters += ["fade=in:d=0.3", "fade=out:st=9.52:d=0.48"]
    subprocess.run([
        "ffmpeg", "-v", "error", "-y", "-i", folder / "cut.avi", "-i", surround,
        "-map", "0:v", "-map", "0:a", "-map", "1:a", "-t", "10",
        "-vf", ",".join(filters),
        *mix(folder / "cut.avi", surround, 10, .48),
        "-c:v", "libx264", "-preset", "fast", "-crf", "17", "-pix_fmt", "yuv420p",
        "-c:a", "aac", "-b:a:0", "192k", "-b:a:1", "448k",
        "-metadata:s:a:0", "title=Jeu stéréo", "-metadata:s:a:1", "title=Mixage 5.1",
        "-metadata", "title=Ligne de brume • Cinq fronts", "-movflags", "+faststart", output,
    ], check=True)


if __name__ == "__main__":
    encode(Path(sys.argv[1]), Path(sys.argv[2]))
