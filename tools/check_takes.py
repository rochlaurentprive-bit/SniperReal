"""Check the encoded Clocher and Acier et noyer films against their in-engine takes."""
import argparse
from pathlib import Path
import subprocess

import numpy as np
from PIL import Image


def decode(path, *args):
    return subprocess.check_output([
        "ffmpeg", "-v", "error", "-xerror", "-threads", "2", "-i", path, *args, "-"
    ])


def check_frames(movie, stills, frame_count=240):
    raw = decode(movie, "-filter_threads", "1", "-vf", "scale=320:180:flags=area,format=gray",
                 "-f", "rawvideo")
    frames = np.frombuffer(raw, dtype=np.uint8).reshape(frame_count, 180, 320)
    errors = []
    for number, path in stills:
        with Image.open(path) as img:
            reference = img.convert("L").resize((320, 180), Image.Resampling.BOX)
        # The card with the front and date occupies the lower strip of the film.
        region = frames[number - 2:number + 3, :150].astype(float)
        delta = np.abs(region - np.asarray(reference)[:150]).mean(axis=(1, 2))
        if delta.argmin() != 2 or delta[2] > 2:
            raise ValueError(f"Décalage ou image différente pour {path.name} • {delta}")
        errors.append(delta[2])
    print(f"{movie.name} • {len(stills)} images • erreur moyenne maximale {max(errors):.2f}/255")


def check_sound(movie, shots):
    for i, channels in enumerate([2, 6]):
        raw = decode(movie, "-map", f"0:a:{i}", "-ar", "48000", "-f", "f32le")
        pcm = np.frombuffer(raw, dtype="<f4").reshape(-1, channels)
        if not (np.isfinite(pcm).all() and np.all(pcm.std(axis=0) > .001)):
            raise ValueError("Canal silencieux ou échantillon invalide")
        offsets = []
        for frame in shots:
            # Compare the leading edge of the decoded sound to the rendered flash.
            start = frame * 2000
            section = pcm[start - 4320:start + 1920].reshape(130, 48, channels)
            rms = np.sqrt(np.mean(section ** 2, axis=(1, 2)))
            loud = rms > max(3 * np.median(rms[:25]), .30 * rms.max())
            edges = np.flatnonzero(loud[:-2] & loud[1:-1] & loud[2:])
            if not len(edges) or abs(edges[0] - 90) > 12:
                raise ValueError(f"{movie.name} piste {i}, tir à l’image {frame}, départs {edges[:3] - 90} ms")
            offsets.append(int(edges[0]) - 90)
        print(f"{channels} canaux • décalage des tirs en ms {offsets}")


def check(game, cinema, first, second):
    stills = [(int(p.stem.split("-")[1]), p) for p in sorted(game.glob("bolt-???.png"))]
    if len(stills) != 30:
        raise ValueError("Il faut les trente captures de la mission 01.")
    check_frames(first, stills)
    check_sound(first, [32, 68])
    # Skip the first and last reference images since the film fades in and out.
    scenes = [(r * 48 + n, cinema / f"region-{r}-{n:02d}.png")
              for r in range(5) for n in (0, 23, 47)]
    check_frames(second, scenes[1:-1])
    check_sound(second, [105])


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ["game", "cinema", "first", "second"]:
        parser.add_argument(name, type=Path)
    options = parser.parse_args()
    check(options.game, options.cinema, options.first, options.second)
