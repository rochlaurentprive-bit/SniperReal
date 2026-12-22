"""Check the filmed insertions, then make a stereo mobile copy with French chapters."""
import csv
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

from check_photo_films import verify_picture
from check_return_films import check_tracks
from film_levels import cue_offset

REGIONS = ["Normandie", "Provence", "Vosges", "Ardennes", "Rhénanie"]
THEMES = ["estuaire", "lavande", "sapins", "givre", "acier"]
DESCRIPTIONS = [
    "Le clocher muet · L’observateur",
    "Sous les oliviers · Le largage",
    "Lisière noire · Le poste de garde",
    "Sur le fil · La radio",
    "La rive ouest · La reconnaissance",
]


def records(folder):
    with (folder / "vallees.csv").open(encoding="utf8") as stream:
        rows = list(csv.DictReader(stream))
    assert len(rows) == 600
    for n, r in enumerate(rows):
        region, f = divmod(n, 120)
        assert int(r["Image"]) == n and int(r["Mission"]) == 5*region+1
        if not f:
            assert float(r["X"]) == 0 and float(r["Z"]) == 58
        assert int(r["Tirs"]) == (region in (0, 3) and f >= 84)
        assert int(r["Étape"]) == (f >= (84, 120, 91, 84, 99)[region])
        assert 0 < float(r["Vie"]) <= 100 and 8.99 <= float(r["Angle"]) <= 54.
    return rows


def verify(folder, movie):
    records(folder)
    log = verify_picture(movie, folder, "val", 600, 75)
    shots = {}
    for i, (frame, state, _, cues) in enumerate(log):
        assert frame == i and state == "play"
        assert THEMES[i // 120] in [c[1] for c in cues], frame
        for c in cues:
            if len(c) == 4 and c[1] == "shot":
                shots.setdefault(c[0], frame)
    assert list(shots.values()) == [84, 444], shots
    check_tracks(movie, 600, 84)
    for track in (0, 1):
        shift, corr = cue_offset(movie, track, 444, 1., "shot")
        assert abs(shift) <= 576 and corr > .25, (shift, corr)
        print(f"Radio · piste {track+1} · tir {shift/48:+.2f} ms · corrélation {corr:.3f}")


def mobile(hd, dest):
    header = ";FFMETADATA1\ntitle=Ligne de brume · La lumière des vallées\n"
    captions = ""
    for i, name in enumerate(REGIONS):
        header += (f"[CHAPTER]\nTIMEBASE=1/24\nSTART={120*i}\nEND={120*(i+1)}\n"
                   f"title={name}\n")
        captions += (f"{i+1}\n00:00:{5*i:02d},000 --> 00:00:{5*i+3:02d},500\n"
                     f"{name} · {DESCRIPTIONS[i]}\n\n")
    with TemporaryDirectory(dir=dest.parent) as tmp:
        meta, srt = Path(tmp)/"fronts.ffmeta", Path(tmp)/"regions.srt"
        meta.write_text(header, encoding="utf8")
        srt.write_text(captions, encoding="utf8")
        subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", hd, "-i", meta, "-i", srt,
                        "-map", "0:v:0", "-map", "0:a:0", "-map", "2:s",
                        "-map_metadata", "1", "-map_chapters", "1",
                        "-vf", "scale=960:540:flags=lanczos,setsar=1",
                        "-c:v", "libx264", "-threads", "3", "-preset", "fast", "-crf", "23",
                        "-force_key_frames", "0,5,10,15,20", "-profile:v", "main", "-level:v", "3.1",
                        "-pix_fmt", "yuv420p", "-c:a", "copy", "-c:s", "mov_text",
                        "-metadata:s:s:0", "language=fra", "-disposition:s:0", "0",
                        "-movflags", "+faststart", dest], check=True)
    info = json.loads(subprocess.check_output(["ffprobe","-v","error","-show_streams",
                                              "-show_chapters","-of","json",dest]))
    video, stereo, sub = info["streams"][:3]
    assert int(video["nb_frames"]) == 600 and stereo["channels"] == 2
    assert sub["tags"]["language"] == "fra"
    assert [(c["tags"]["title"], float(c["start_time"])) for c in info["chapters"]] == list(zip(REGIONS, range(0,25,5)))
    subs = subprocess.check_output(["ffmpeg", "-v", "error", "-i", dest, "-map", "0:s:0", "-f", "srt", "-"])
    assert all(label.encode() in subs for label in DESCRIPTIONS)
    for clip in (hd, dest):
        aac = subprocess.check_output(["ffmpeg","-v","error","-i",clip,"-map","0:a:0",
                                       "-c:a","copy","-f","adts","-"])
        if clip == hd:
            original = aac
        else:
            assert original == aac
    subprocess.run(["ffmpeg","-v","error","-xerror","-i",dest,"-f","null","-"],check=True)
    print("Mobile · 600 images · 5 chapitres · 5 légendes françaises · stéréo identique")


if __name__ == "__main__":
    folder, output = map(Path, sys.argv[1:])
    hd = output/"Lumiere-HD.mp4"
    verify(folder, hd)
    mobile(hd, output/"La-lumiere-des-vallees.mp4")
