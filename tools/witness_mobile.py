"""Pair the actual in-engine angles, preserving the gameplay stereo and the common 24 Hz clock."""
from pathlib import Path
import subprocess
import sys

GOLD = "0xf1bd75"
INK = "0x0c151a"
WHITE = "0xf8f4e9"
CAPTIONS = [
    (0, "La patrouille suit sa ronde."),
    (46, "Le grondement des avions couvre la route."),
    (76, "Le tir passe inaperçu."),
    (100, "Deux notes de sifflet donnent l’alerte."),
    (126, "L’officier avance. Son équipier couvre la route."),
    (184, "L’officier se penche sur le garde à terre."),
    (228, "La patrouille cherche encore le tireur."),
]


def label(text, x, y, size, color, font="CondBold", when=""):
    return (f"drawtext=fontfile=art/OpenSans-{font}.ttf:text='{text}'"
            f":x={x}:y={y}:fontsize={size}:fontcolor={color}{when}")


def encode(game, cinema, destination):
    filters = [
        "drawbox=x=22:y=20:w=5:h=34:color=" + GOLD + ":t=fill",
        "drawbox=x=22:y=580:w=5:h=34:color=" + GOLD + ":t=fill",
        label("VUE DU JOUEUR", 44, 16, 32, WHITE),
        label("NORMANDIE   /   6 JUIN 1944", "w-tw-26", 22, 23, GOLD),
        label("VUE EXTÉRIEURE", 44, 576, 32, WHITE),
        label("LIGNE DE BRUME    /    01", "w-tw-26", 582, 23, GOLD),
    ]
    for i, (first, text) in enumerate(CAPTIONS):
        end = CAPTIONS[i+1][0] if i+1 < len(CAPTIONS) else 288
        filters.append(label(text, "(w-tw)/2", 1149, 31, WHITE, "Regular",
                             f":enable='between(n,{first},{end-1})'"))
    graph = (
        f"[0:v]scale=864:486:flags=lanczos,setsar=1,pad=864:1216:0:74:{INK}[top];"
        "[1:v]scale=864:486:flags=lanczos,setsar=1[bottom];"
        "[top][bottom]overlay=x=0:y=634:shortest=1," + ",".join(filters) + "[pair];"
        f"color=c={GOLD}:s=864x4:r=24:d=12[bar];"
        "[pair][bar]overlay=x='-864+3*n':y=1120:shortest=1[out]"
    )
    subprocess.run([
        "ffmpeg", "-v", "error", "-y", "-i", game, "-i", cinema, "-filter_complex_threads", "2",
        "-filter_complex", graph, "-map", "[out]", "-map", "0:a:0", "-t", "12",
        "-c:v", "libx264", "-threads", "3", "-crf", "20", "-preset", "fast",
        "-pix_fmt", "yuv420p", "-c:a", "copy", "-movflags", "+faststart",
        "-metadata", "title=Ligne de brume • Le signal • Deux points de vue", destination,
    ], check=True)


if __name__ == "__main__":
    encode(*map(Path, sys.argv[1:]))
