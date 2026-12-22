"""Assemble matching first-person and patrol renders for a vertical display."""
from pathlib import Path
import subprocess
import sys


def mobile(player, patrol, output):
    label = "drawtext=font='DejaVu Sans Mono':fontsize=21:y=13"
    left = label + ":x=19:fontcolor=0xffd18a:text="
    right = label + ":x=w-tw-19:fontcolor=0xe3ebea:text="
    stack = "scale=768:432,setsar=1,pad=768:480:0:48:color=0x101c20"
    states = [
        (0, 37, "APPROCHE"), (38, 45, "CONTACT"), (46, 69, "SIGNAL"),
        (70, 110, "GUET"), (111, 189, "RATISSAGE"), (190, 287, "RETOUR AU POSTE"),
    ]
    captions = ",".join(f"{right}'{title}':enable='between(n,{first},{last})'"
                        for first, last, title in states)
    graph = (
        f"[0:v]{stack},{left}'01   JOUEUR',{right}'NORMANDIE  /  1944'[front];"
        f"[1:v]{stack},{left}'02   PATROUILLE',{captions}[rear];"
        "[front][rear]vstack=inputs=2:shortest=1[v]"
    )
    subprocess.run([
        "ffmpeg", "-v", "error", "-y", "-filter_complex_threads", "2",
        "-i", player, "-i", patrol, "-filter_complex", graph,
        "-map", "[v]", "-map", "0:a:0", "-c:v", "libx264", "-threads", "3",
        "-crf", "20", "-preset", "fast", "-pix_fmt", "yuv420p",
        "-c:a", "copy", "-movflags", "+faststart", "-metadata",
        "title=Ligne de brume • Perdre la trace", output,
    ], check=True)
    subprocess.run(["ffmpeg", "-v", "error", "-xerror", "-i", output,
                    "-map", "0", "-f", "null", "-"], check=True)


if __name__ == "__main__":
    mobile(*map(Path, sys.argv[1:]))
