"""Join the two verified takes for mobile players. No cuts inside either take."""
import argparse
import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

CHAPTERS = [
    (0, "Le clocher muet · manette"),
    (101, "L’envol"),
    (240, "L’observateur"),
    (409, "Le repli"),
    (475, "Le bureau des dépêches"),
    (633, "Le courrier de Bayeux"),
    (864, "Les archives · tactile"),
    (970, "La dépêche 20"),
    (1068, "Sur le fil"),
    (1128, "Les Ardennes"),
]
CAPTIONS = [
    (0, 86, "Normandie · Mission 01, manette simulée"),
    (101, 166, "[Déclic et battements d’ailes]"),
    (175, 235, "Valider l’envoi en terminant la mission."),
    (278, 322, "[Coup de feu]"),
    (349, 400, "[Deux tirs de la patrouille]"),
    (409, 473, "[Survol des deux avions]"),
    (480, 525, "L’épingle marque le départ débloqué."),
    (527, 565, "[Coup de tampon]"),
    (574, 631, "R3 ouvre le passage vers Bayeux."),
    (634, 738, "Normandie · Mission 02"),
    (864, 927, "Essai tactile · Trois dépêches enregistrées"),
    (930, 966, "[Coup de tampon]"),
    (972, 1017, "Le dernier poste mène au premier du front."),
    (1020, 1064, "[Coup de tampon]"),
    (1068, 1126, "Ardennes · Mission 16"),
    (1130, 1218, "Départ bis · Le poste radio est en vue."),
]


def timestamp(n):
    s, ms = divmod(round(n * 1000 / 24), 1000)
    return f"00:00:{s:02d},{ms:03d}"


def probe(path):
    return json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-show_streams", "-show_chapters", "-of", "json", path
    ]))


def make(field, archive, output):
    for file, frames in [(field, 864), (archive, 384)]:
        video, stereo, surround = probe(file)["streams"]
        assert int(video["nb_frames"]) == frames and video["r_frame_rate"] == "24/1"
        assert stereo["channels"] == 2 and surround["channels"] == 6
    with TemporaryDirectory() as work:
        meta = Path(work) / "post.ffmeta"
        sub = Path(work) / "post.srt"
        ends = [frame for frame, _ in CHAPTERS[1:]] + [1248]
        meta.write_text(";FFMETADATA1\ntitle=Ligne de brume • Les dépêches\n" + "".join(
            f"[CHAPTER]\nTIMEBASE=1/24\nSTART={a}\nEND={b}\ntitle={name}\n"
            for (a, name), b in zip(CHAPTERS, ends)), encoding="utf8")
        sub.write_text("".join(
            f"{i}\n{timestamp(a)} --> {timestamp(b)}\n{line}\n\n"
            for i, (a, b, line) in enumerate(CAPTIONS, 1)), encoding="utf8")
        subprocess.run([
            "ffmpeg", "-v", "error", "-y", "-i", field, "-i", archive, "-i", meta, "-i", sub,
            "-filter_complex", "[0:a:0]atrim=end=36[a];[1:a:0]atrim=end=16[b];"
            "[0:v][a][1:v][b]concat=n=2:v=1:a=1[v][music];[v]scale=854:480,setsar=1[p]",
            "-map", "[p]", "-map", "[music]", "-map", "3:s", "-map_metadata", "2",
            "-map_chapters", "2", "-c:v", "libx264", "-crf", "23", "-preset", "fast",
            "-force_key_frames", ",".join(str(n/24) for n, _ in CHAPTERS),
            "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "144k", "-c:s", "mov_text",
            "-metadata:s:s:0", "language=fra", "-disposition:s:0", "0",
            "-movflags", "+faststart", output], check=True)
    movie = probe(output)
    assert len(movie["chapters"]) == len(CHAPTERS)
    for actual, (frame, title) in zip(movie["chapters"], CHAPTERS):
        assert actual["tags"]["title"] == title
        assert abs(float(actual["start_time"]) - frame / 24) < .002
    video, audio, captions = movie["streams"][:3]
    assert video["nb_frames"] == "1248" and audio["channels"] == 2
    assert captions["tags"]["language"] == "fra"
    text = subprocess.check_output(["ffmpeg", "-v", "error", "-i", output,
                                    "-map", "0:s:0", "-f", "srt", "-"], text=True)
    assert all(line in text for _, _, line in CAPTIONS)
    subprocess.run(["ffmpeg", "-v", "error", "-xerror", "-i", output, "-f", "null", "-"], check=True)
    print(f"1248 images · {len(CHAPTERS)} chapitres · {len(CAPTIONS)} sous-titres français · stéréo")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("field", "archive", "output"):
        parser.add_argument(key, type=Path)
    args = parser.parse_args()
    make(args.field, args.archive, args.output)
