"""Match the two takes, time the local signal and check the portrait edit frame by frame."""
from pathlib import Path
import json
import subprocess
import sys

import numpy as np
from check_barrage_films import beginnings
from check_photo_films import verify_picture
from check_return_films import check_tracks
from check_takes import decode
from film_levels import whistle_offsets


def review(path, folder, external):
    rows = verify_picture(path, folder, "watch", 288, 23)
    assert all(n == i and state == "play" for i, (n, state, _, _) in enumerate(rows))
    assert [s for _, _, s, _ in rows] == [0] * 100 + [3] * 188
    assert [n for n, _ in beginnings(rows, "shot")] == [76]
    assert len(list(beginnings(rows, "salve"))) == 2
    assert len(list(beginnings(rows, "passage"))) == 1
    [(frame, whistle)] = list(beginnings(rows, "whistle"))
    distance = np.linalg.norm(whistle[4:7])
    assert frame == 100 and whistle[8] == 86
    assert (2. < distance < 5.) if external else (50. < distance < 52.)
    print(f"Signal • image {frame} • distance à la caméra {distance:.2f} m")
    check_tracks(path, 288, 76)
    for track in range(2):
        for note, (offset, confidence) in enumerate(whistle_offsets(path, track, frame), 1):
            print(f"Note {note} • piste {track+1} • écart {offset/48:+.2f} ms • corrélation {confidence:.3f}")
            if abs(offset) > 576 or confidence < .55:
                raise ValueError("Note absente ou décalée de plus de 12 ms")
    return [line for line in (folder/"run.log").read_text().splitlines()
            if line.startswith(("FRAME ", "WITNESS "))]


def strip(movie, crop=""):
    filters = crop + "scale=160:90:flags=area,format=gray"
    raw = decode(movie, "-filter_threads", "1", "-vf", filters, "-f", "rawvideo")
    return np.frombuffer(raw, dtype=np.uint8).reshape(288, 90, 160).astype(np.int16)


def check(takes, movies):
    game = movies / "Le-signal.mp4"
    film = movies / "La-sentinelle.mp4"
    portrait = movies / "Signal-mobile.mp4"
    playing = review(game, takes / "jeu", False)
    acting = review(film, takes / "film", True)
    assert len(playing) == 24 and playing == acting and "errors []" in playing[-1]
    print("Positions et gestes identiques sur les 23 images témoins des deux prises.")
    v, a = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-show_streams", "-of", "json", portrait]))["streams"]
    assert (v["width"], v["height"], v["avg_frame_rate"], a["channels"]) == (864, 1216, "24/1", 2)
    for source, y in [(game, 74), (film, 634)]:
        delta = np.abs(strip(source) - strip(portrait, f"crop=864:486:0:{y},")).mean(axis=(1, 2))
        print(f"Montage • {source.name} • 288 images • écart moyen maximal {delta.max():.2f}/255")
        if delta.max() > 4.:
            raise ValueError(f"Image à vérifier • {delta.argmax()}")
    pcm = ["-map", "0:a:0", "-f", "f32le"]
    assert decode(portrait, *pcm) == decode(game, *pcm)
    print("Stéréo du montage identique à celle de la partie.")


if __name__ == "__main__":
    check(*map(Path, sys.argv[1:]))
