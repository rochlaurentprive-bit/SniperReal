"""Small stereo film and a self-contained French listening player."""
from collections import defaultdict
from pathlib import Path
from tempfile import TemporaryDirectory
import argparse
import base64
import json
import subprocess
import wave
import io

import numpy as np
from film_surround import SR, BLOCK, render

SCRIPT = Path(__file__).resolve().parent
CHAPTERS = [(0, "Sur le fil"), (66, "Dans la neige"), (151, "La route"),
            (252, "L’émetteur"), (360, "À l’affût"), (428, "La patrouille"),
            (503, "Les feuilles")]


def compact(snow, guard, output, *, chapters=CHAPTERS, title="Sur la piste", first=15, second=10):
    frames = (first + second) * 24
    with TemporaryDirectory() as tmp:
        meta = Path(tmp)/"chapters.ffmeta"
        text = f";FFMETADATA1\ntitle=Ligne de brume · {title}\n"
        ends = [n for n, _ in chapters[1:]] + [frames]
        for (frame, name), stop in zip(chapters, ends):
            text += f"[CHAPTER]\nTIMEBASE=1/24\nSTART={frame}\nEND={stop}\ntitle={name}\n"
        meta.write_text(text, encoding="utf8")
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", snow, "-i", guard, "-i", meta,
                        "-filter_complex", f"[0:a:0]atrim=end={first}[a];[1:a:0]atrim=end={second}[b];"
                        "[0:v][a][1:v][b]concat=n=2:v=1:a=1[v][s];[v]scale=854:480,setsar=1[p]",
                        "-map", "[p]", "-map", "[s]", "-map_metadata", "2", "-map_chapters", "2",
                        "-c:v", "libx264", "-crf", "22", "-preset", "fast", "-pix_fmt", "yuv420p",
                        "-force_key_frames", ",".join(str(n/24) for n, _ in chapters),
                        "-c:a", "aac", "-b:a", "160k", "-movflags", "+faststart", output], check=True)
    info = json.loads(subprocess.check_output(["ffprobe", "-v", "error", "-show_streams",
                                               "-show_chapters", "-of", "json", output]))
    video, audio = info["streams"][:2]
    assert int(video["nb_frames"]) == frames and audio["channels"] == 2
    assert [c["tags"]["title"] for c in info["chapters"]] == [t for _, t in chapters]
    subprocess.run(["ffmpeg","-v","error","-xerror","-i",output,"-f","null","-"], check=True)


def isolate(folder):
    rows = list(map(json.loads, (folder/"sound.jsonl").read_text().splitlines()))
    groups = defaultdict(list)
    footprints = []
    db = []
    for n, state, _, events in rows:
        assert state == "play"
        db.append(round(next(e[2] for e in events if e[1] == "affut"), 1))
        for e in events:
            if e[1] not in ("step", "affut") and not e[1].startswith("pas_"):
                continue
            log = groups[e[0], e[1]]
            if not log and e[1].startswith("pas_"):
                _, surface, side = e[1].split("_")
                footprints.append([n, surface, int(side), round(e[4],3), round(e[6],3),
                                   round(float(np.linalg.norm(e[4:7])),2), e[-1], e[7]<2])
            log.append((n, e))
    stems = [np.zeros((len(rows)*BLOCK,6)) for _ in range(2)]
    for (_,key), cues in groups.items():
        render(stems[int(key=="affut")], key, cues)
    tracks = []
    for wave in stems:
        # Same equal-power speaker geometry, without the added room returns.
        pair = wave[:, :2]+.707*(wave[:,4:]+wave[:,2:3])
        pair[-9600:] *= np.linspace(1, 0, 9600)[:,None]
        tracks.append(pair)
    return footprints, db, tracks


def encode(pcm):
    stream = (.76*pcm/max(.001,np.abs(pcm).max())).astype("<f4").tobytes()
    # WAV keeps exact sample offsets across browsers and requires no decoder plug-in.
    raw = subprocess.check_output(["ffmpeg","-v","error","-f","f32le","-ar",str(SR),"-ac","2",
                                   "-i","-","-ar","32000","-ac","2","-f","s16le","-"],input=stream)
    assert len(raw) == 25*32000*4
    output = io.BytesIO()
    with wave.open(output,"wb") as w:
        w.setparams((2,2,32000,0,"NONE","not compressed"))
        w.writeframes(raw)
    return base64.b64encode(output.getvalue()).decode()


def build(snow_dir, guard_dir, delivery):
    video = delivery/"Sur-la-piste.mp4"
    compact(delivery/"Dans-la-neige.mp4", delivery/"A-laffut.mp4", video)
    a, level1, x = isolate(snow_dir)
    b, level2, y = isolate(guard_dir)
    for row in b:
        row[0] += 360
    assert len(level1) == 360 and len(level2) == 240
    assert x[1].std() < .0001 and y[1].std() > .003
    data = {"steps":a+b, "db":level1+level2, "clips":[encode(np.concatenate(pair)) for pair in zip(x,y)],
            "frames":len(level1)+len(level2)}
    raw = subprocess.check_output(["ffmpeg","-v","error","-i",delivery/"Stereo-jeu.flac",
                                   "-ar","32000","-ac","2","-f","s16le","-"])
    assert len(raw)==3200000
    memory=io.BytesIO()
    with wave.open(memory,"wb") as wav:
        wav.setparams((2,2,32000,0,"NONE","not compressed"))
        wav.writeframes(raw)
    data["clips"].append(base64.b64encode(memory.getvalue()).decode())
    template = (SCRIPT/"piste.html").read_text()
    page = template.replace("/*DATA*/null",json.dumps(data,separators=(",",":")))
    page = page.replace("VIDEO_BASE64",base64.b64encode(video.read_bytes()).decode())
    (delivery/"Ecoute.html").write_text(page,encoding="utf8")
    print("600 images, 7 chapitres,",len(a)+len(b),"appuis, deux pistes isolées et stéréo du moteur")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for option in ("snow","guard","delivery"):
        parser.add_argument(option,type=Path)
    options = parser.parse_args()
    build(options.snow,options.guard,options.delivery)
