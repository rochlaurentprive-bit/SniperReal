"""Stereo companion cut with optional timed French descriptions of mission 02."""
import json
import subprocess
import sys
from pathlib import Path

from escort_report import record


def timestamp(frame):
    ms = round(frame * 1000 / 24)
    return f"00:00:{ms // 1000:02d},{ms % 1000:03d}"


def mobile(folder, delivery):
    route = record(folder)
    shots = [n for n in range(1, len(route)) if route[n-1][-1] != route[n][-1]]
    assert shots == [58, 111, 185]
    entries = [
        (4, 42, "↓  Marcel nous suit."),
        (42, 101, "Poste repéré. Premier tir sous la salve."),
        (111, 169, "Deuxième tir. Les gardes nous cherchent."),
        (185, 234, "Troisième tir près du mirador."),
        (238, 313, "Sacoche récupérée. Cap au sud-est."),
        (332, 414, "Marcel nous suit à distance."),
        (432, 517, "Au repli, rester quatre secondes sans alerte."),
        (533, 582, "Attendre Marcel à la sortie."),
        (593, 651, "Marcel est arrivé. Il donne le signal."),
        (652, 731, "Les deux avions survolent la vallée."),
        (748, 791, "Normandie · Un galet de plus au départ.")
    ]
    log = folder / "run.log"
    if log.is_file() and "SWITCH 490 touch true" in log.read_text():
        entries[6:8] = [
            (432, 458, "Repli sans alerte."),
            (458, 490, "Manette · Penché à gauche."),
            (490, 532, "Tactile · Retour au centre, puis à droite."),
            (532, 582, "Manette · Retour au centre. Attendre Marcel."),
        ]
    srt = delivery / "Bayeux-fr.srt"
    srt.write_text("".join(f"{j}\n{timestamp(a)} --> {timestamp(b)}\n{label}\n\n"
                           for j, (a, b, label) in enumerate(entries, 1)), encoding="utf8")
    out = delivery / "Bayeux-mobile.mp4"
    subprocess.run([
        "ffmpeg", "-y", "-v", "error", "-i", delivery / "Bayeux.mp4", "-i", srt,
        "-map", "0:v:0", "-map", "0:a:0", "-map", "1:s:0", "-vf", "scale=960:540:flags=lanczos",
        "-c:v", "libx264", "-threads", "3", "-preset", "veryfast", "-crf", "23",
        "-profile:v", "main", "-level:v", "3.1", "-pix_fmt", "yuv420p", "-c:a", "copy",
        "-c:s", "mov_text", "-metadata:s:s:0", "language=fra", "-disposition:s:0", "0",
        "-metadata", "title=Ligne de brume • Le courrier de Bayeux", "-movflags", "+faststart", out
    ], check=True)
    video, audio, sub = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-show_streams", "-of", "json", out
    ]))["streams"]
    assert (video["width"], video["height"], int(video["nb_frames"])) == (960, 540, 792)
    assert audio["channels"] == 2 and sub["tags"]["language"] == "fra"
    decoded = subprocess.check_output(["ffmpeg", "-v", "error", "-i", out, "-map", "0:s", "-f", "srt", "-"])
    for _, _, label in entries:
        assert label.encode() in decoded
    for source in [out, delivery / "Bayeux.mp4"]:
        aac = subprocess.check_output(["ffmpeg", "-v", "error", "-i", source,
                                       "-map", "0:a:0", "-c:a", "copy", "-f", "adts", "-"])
        if source == out:
            original = aac
        else:
            assert aac == original
    subprocess.run(["ffmpeg", "-v", "error", "-xerror", "-i", out, "-map", "0:v", "-map", "0:a",
                    "-f", "null", "-"], check=True)
    print(f"Mobile · 792 images, {len(entries)} sous-titres français, stéréo AAC identique")


if __name__ == "__main__":
    mobile(Path(sys.argv[1]), Path(sys.argv[2]))
