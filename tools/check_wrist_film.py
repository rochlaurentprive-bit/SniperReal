"""Check the continuous take before authoring the short Android copy."""
import csv
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

from check_photo_films import verify_picture
from check_return_films import check_tracks
from film_levels import cue_offset

CHAPTERS = [
    (0, "Approche", "Normandie  •  Le clocher muet"),
    (29, "Boussole", "Magasin plein  •  X ou Boussole"),
    (85, "Cap au nord", "Alignez le triangle orange sur le trait clair"),
    (127, "Visée", "X pour ranger  •  LT pour viser"),
    (176, "Tir", "RT pour tirer"),
    (206, "Recharge", "Une cartouche manque  •  X pour recharger"),
]


def verify(folder, movie):
    log = verify_picture(movie, folder, "cap", 288, 28)
    with (folder/"boussole.csv").open(encoding="utf8") as src:
        rows = list(csv.DictReader(src))
    assert len(rows) == 288 and float(rows[0]["Z"]) == 58
    cues = {}
    for i, (frame, state, _, events) in enumerate(log):
        row = rows[i]
        assert frame == i == int(row["Image"]) and state == "play"
        assert int(row["Magasin"]) == 5 - int(176 <= i < 232)
        assert int(row["Tirs"]) == int(row["Étape"]) == int(i >= 176)
        assert (float(row["Poignet"]) == 1.) == (41 <= i < 127)
        if 41 <= i < 127:
            assert abs((float(row["Azimut"])+180) % 360-180) < .1
        assert "estuaire" in {c[1] for c in events}
        for event in events:
            if len(event) == 4:
                cues.setdefault(event[1], {}).setdefault(event[0], i)
    for name, n in [("manche", 30), ("prise", 129), ("shot", 176), ("seat", 232)]:
        assert list(cues[name].values()) == [n], (name, cues[name])
    check_tracks(movie, 288, 176)
    for channel in [0, 1]:
        for key in ["manche", "prise"]:
            delay, confidence = cue_offset(movie, channel, next(iter(cues[key].values())), 1., key)
            print(f"{key} · piste {channel+1} · {delay/48:+.2f} ms · corrélation {confidence:.3f}")
            assert abs(delay) <= 576 and confidence > .12


def stamp(n):
    return f"00:00:{n//24:02d},{round(1000*(n%24)/24):03d}"


def mobile(movie, dest, chapters=CHAPTERS, title_text="La boussole", cutaway=None, ranges=()):
    meta = f";FFMETADATA1\ntitle=Ligne de brume • {title_text}\n"
    text = ""
    for j, (n, title, line) in enumerate(chapters):
        end = chapters[j+1][0] if j+1 < len(chapters) else 288
        meta += f"[CHAPTER]\nTIMEBASE=1/24\nSTART={n}\nEND={end}\ntitle={title}\n"
        text += f"{j+1}\n{stamp(n)} --> {stamp(end-1)}\n{line}\n\n"
    scale = "scale=960:540:flags=lanczos,setsar=1"
    video = ["-map", "0:v", "-vf", scale]
    if cutaway:
        enable = "+".join(f"between(n,{start},{end})" for start, end in ranges)
        layers = f"[0:v][3:v]overlay=enable='{enable}',{scale}[out]"
        video = ["-i", cutaway, "-filter_complex", layers, "-map", "[out]"]
    with TemporaryDirectory(dir=dest.parent) as tmp:
        notes = Path(tmp)/"guide.srt"
        cues = Path(tmp)/"points.ffmeta"
        notes.write_text(text, encoding="utf8")
        cues.write_text(meta, encoding="utf8")
        subprocess.run(["ffmpeg","-y","-v","error","-i",movie,"-i",cues,"-i",notes,
                        *video,"-map","0:a:0","-map","2:s","-map_metadata","1","-map_chapters","1",
                        "-c:v","libx264","-crf","22",
                        "-force_key_frames",",".join(str(n/24) for n, *_ in chapters),
                        "-threads","3","-preset","fast","-profile:v","main","-level:v","3.1",
                        "-c:a","copy","-c:s","mov_text","-metadata:s:s:0","language=fra",
                        "-disposition:s:0","0","-movflags","+faststart",dest],check=True)
    data = json.loads(subprocess.check_output(["ffprobe","-v","error","-show_chapters","-show_streams","-of","json",dest]))
    video, audio, sub = data["streams"][:3]
    assert int(video["nb_frames"]) == 288 and audio["channels"] == 2
    assert sub["tags"]["language"] == "fra" and len(data["chapters"]) == len(chapters)
    srt = subprocess.check_output(["ffmpeg","-v","error","-i",dest,"-map","0:s:0","-f","srt","-"])
    for (n, title, line), chapter in zip(chapters, data["chapters"]):
        assert line.encode() in srt and title == chapter["tags"]["title"]
        assert abs(float(chapter["start_time"])-n/24.) < .002
    subprocess.run(["ffmpeg","-v","error","-xerror","-i",dest,"-f","null","-"],check=True)
    print("Mobile · 288 images · 6 chapitres · 6 légendes françaises")


if __name__ == "__main__":
    folder, out = map(Path, sys.argv[1:])
    hd = out/"Boussole-HD.mp4"
    verify(folder, hd)
    mobile(hd, out/"Boussole.mp4")
