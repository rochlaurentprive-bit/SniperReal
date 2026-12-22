"""Check foot contact, balance, timing and the six stems of both gameplay takes."""
from pathlib import Path
import argparse
import math

import numpy as np
from scipy.signal import correlate
from check_dispatch_films import rows
from check_photo_films import verify_picture
from check_return_films import check_tracks
from check_takes import decode
from film_surround import source, direction


def first_contacts(events):
    seen = set()
    for n, _, _, sounds in events:
        for e in sounds:
            if e[0] in seen:
                continue
            seen.add(e[0])
            if e[1].startswith("pas_"):
                yield n, e


def correlate_steps(movie, contacts):
    # Detect the texture component itself in both final, decoded AAC mixes,
    # including the correct pitch of the planted foot.
    for i in [0, 1]:
        raw = decode(movie, "-map", f"0:a:{i}", "-ar", "48000", "-ac", "1", "-f", "f32le")
        mono = np.frombuffer(raw, "<f4")
        hits = {}
        for frame, e in contacts:
            if frame < 2 or frame >= len(mono)//2000-5 or np.linalg.norm(e[4:7]) > 9:
                continue
            wave = source(e[1]).mean(axis=1)
            ref = np.interp(np.arange(6130)*e[3], np.arange(len(wave)), wave)
            at = frame*2000
            window = mono[at-1200:at+len(ref)+1200]
            corr = correlate(window, ref, "valid")
            k = int(np.argmax(corr))
            coeff = corr[k] / (np.linalg.norm(ref)*np.linalg.norm(window[k:k+len(ref)]) + 1e-12)
            if abs(k-1200) < 240 and coeff >= .13:
                hits[frame] = (abs(k-1200), coeff)
        print(f"Piste {i+1} • {len(hits)} attaques retrouvées • décalage maximal "
              f"{max((dt for dt,_ in hits.values()), default=0)/48:.2f} ms")
        assert len(hits) >= 6


def inspect(folder, movie, snow):
    count = 360 if snow else 240
    events = verify_picture(movie, folder, "piste" if snow else "garde", count, 39 if snow else 33)
    check_tracks(movie, count, 304 if snow else None)
    log = rows(folder, "piste.csv" if snow else "patrouille.csv")
    assert len(log) == count
    surfaces, arms, ids = set(), [], set()
    contacts = list(first_contacts(events))
    for n, e in contacts:
        assert len(e)==10 and e[8] == 38.
        surfaces.add(e[1].split('_')[1])
        assert e[0] not in ids
        ids.add(e[0])
        if e[7] == 7.:
            assert any(s[1]=="step" and len(s)==10 and s[3:]==e[3:] for s in events[n][3])
        if not snow:
            arms.append(direction(e)[0])
    for n, row in enumerate(log):
        assert int(row["Image"]) == n and events[n][1] == "play"
        assert int(row["Empreintes"]) == sum(t <= n for t, _ in contacts)
        stem = next(s for s in events[n][3] if s[1]=="affut")
        assert math.isclose(stem[2], float(row["Cordes"]), abs_tol=.0002)
    if snow:
        assert {"boue","neige"} <= surfaces
        assert (float(log[0]["X"]),float(log[0]["Z"]))==(0.,58.)
        assert int(log[-1]["Objectif"])==1 and int(log[-1]["Tirs"])==1
        assert max(float(r["Cordes"]) for r in log) <= -71.
    else:
        assert {"feuilles","cailloux"} <= surfaces
        assert max(float(r["Pression"]) for r in log) > .94
        assert max(float(r["Cordes"]) for r in log) > -20.
        assert all(int(r["Vue"]) and int(r["Contacts"])==0 and float(r["Vie"])==100 for r in log)
        assert all(np.max(np.asarray(arms)[:,i])>.04 for i in (0,1,4,5))
    print(len(contacts), "empreintes liées à des sons", sorted(surfaces))
    correlate_steps(movie, contacts)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path)
    parser.add_argument("movie", type=Path)
    parser.add_argument("--snow", action="store_true")
    args = parser.parse_args()
    inspect(args.folder, args.movie, args.snow)
