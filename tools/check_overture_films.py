"""Verify Godot frames, handover, local shot, three impacts, echoes and scores."""
from pathlib import Path
import sys

from check_barrage_films import beginnings, check_attacks, THEMES
from check_photo_films import verify_picture
from check_return_films import check_tracks


def score(rows, region):
    for _, _, _, cues in rows:
        assert [e[1] for e in cues if e[1] in THEMES] == [THEMES[region]]


def check(takes, films):
    road = films / "Du-ciel-a-la-route.mp4"
    rows = verify_picture(road, takes / "dawn", "dawn", 336, 33)
    score(rows, 0)
    start = next(n for n, state, _, _ in rows if state == "play")
    assert start in (191, 192)
    assert all(state == ("intro" if n < start else "play") for n, state, _, _ in rows)
    assert [n for n, e in beginnings(rows, "shot") if len(e) == 4] == [start + 77]
    assert [n for n, _ in beginnings(rows, "passage")] == [start + 1]
    assert len(list(beginnings(rows, "salve"))) == 2
    assert list(beginnings(rows, "transport"))
    assert not any(e[1] == "transport" for row in rows[78:] for e in row[-1])
    check_tracks(road, 336, start + 77)
    check_attacks(road, rows)
    print(f"Retour aux commandes à l’image {start}, tir du joueur à l’image {start+77}.")

    reel = films / "Les-cinq-fronts.mp4"
    rows = verify_picture(reel, takes / "opening", "opening", 360, 50)
    for region, launch in enumerate((None, None, .62, 1.12, .91)):
        section = rows[region*72:(region+1)*72]
        assert all(state == "intro" for _, state, _, _ in section)
        score(section, region)
        salvos = list(beginnings(section, "salve"))
        echoes = list(beginnings(section, "revers"))
        if not launch:
            assert not salvos and not echoes
            continue
        assert len(salvos) == len(echoes) == 1
        frame, event = salvos[0]
        echo, _ = echoes[0]
        delay = (frame - section[0][0] + 1) / 24 - launch
        distance = sum(x*x for x in event[4:7]) ** .5
        assert -.001 <= delay - distance/343 < .046
        assert 8 <= echo - frame <= 11
        print(f"{THEMES[region]} • {distance:.1f} m • son {delay*1000:.0f} ms • écho {echo-frame} images plus tard")
    check_tracks(reel, 360)
    check_attacks(reel, rows)
    print("Cinq fronts, cinq thèmes et deux pistes sonores vérifiés.")


if __name__ == "__main__":
    check(*map(Path, sys.argv[1:]))
