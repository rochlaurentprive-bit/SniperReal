"""Encode a field recording with stereo and 5.1 tracks. Reuse the picture when mastering an existing take."""
import argparse
from pathlib import Path
import subprocess

import film_surround
from film_levels import mix


def encode(folder, output, picture, bolt=False, diversion=False, patrol=False, airdrop=False, return_flight=False, montage=False, barrage=False, fronts=False, chart=False, trail=False, watch=False, witness=False, recon=False, dawn=False, listening=None, pad_run=False, sweep=False, courier=None, full_escort=False, signals=False, dispatch=False, mail=False, footsteps=None, dial=None, meadow=False, valley=False, wrist=False, disperse=False):
    trace = folder / "sound.jsonl"
    duration, mission = (10, "01") if bolt else (9, "16")
    if listening is not None:
        duration, mission = 12, f"{listening + 1:02d}"
    if recon or dawn:
        duration, mission = 14, "01"
    if pad_run:
        duration, mission = 7, "21"
    if mail:
        duration, mission = 16, "16"
    if dispatch:
        duration, mission = 36, "01–02"
    if full_escort:
        duration, mission = 33, "02"
    if courier is not None:
        duration, mission = 12, f"{courier:02d}"
    if witness or sweep or meadow or wrist or disperse:
        duration, mission = 12, "01"
    if watch:
        duration, mission = 7, "01"
    if trail:
        duration, mission = 14, "11"
    if chart:
        duration, mission = 15, "01"
    if barrage:
        duration, mission = 12, "16"
    if fronts:
        duration, mission = 20, None
    if montage or signals:
        duration, mission = 15, None
    if return_flight:
        duration, mission = 20, "01"
    if airdrop:
        duration, mission = 9, "06"
    if diversion or patrol:
        duration, mission = (18 if diversion else 9), "01"
    if footsteps:
        duration, mission = (15,"16") if footsteps == "tracks" else (10,"11")
    if dial:
        duration, mission = 10, dial
    if valley:
        duration, mission = 25, None
    if len(trace.read_text().splitlines()) != duration * 24:
        raise ValueError(f"La prise doit comprendre {duration * 24} images.")
    stereo = folder / "play.avi"
    surround = folder / "surround.wav"
    film_surround.main(trace, surround)
    video = ["-c:v", "copy"] if picture else [
        "-vf", f"fade=out:st={duration - .42:.2f}:d=0.42", "-c:v", "libx264", "-preset", "fast",
        "-crf", "18", "-pix_fmt", "yuv420p"
    ]
    fold = full_escort or signals or dispatch or mail or bool(footsteps) or bool(dial) or meadow or valley or wrist or disperse
    paths = ["-i", picture] if picture else []
    subprocess.run([
        "ffmpeg", "-v", "error", "-y", "-i", stereo, "-i", surround, *paths,
        "-map", "2:v" if picture else "0:v", "-map", "1:a" if fold else "0:a", "-map", "1:a",
        "-t", str(duration), *video, *mix(stereo, surround, duration, .42, radio=recon, listening=listening is not None, fold=fold),
        "-c:a", "aac", "-b:a:0", "192k", "-b:a:1", "448k",
        "-metadata:s:a:0", "title=Stéréo issue du mixage 5.1" if fold else "title=Jeu stéréo", "-metadata:s:a:1", "title=Mixage 5.1",
        "-metadata", "title=Ligne de brume • Les cinq fronts" if montage or fronts or signals or valley else f"title=Ligne de brume • Mission {mission}", "-movflags", "+faststart", output,
    ], check=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--picture", type=Path, help="Already encoded picture with fade")
    take = parser.add_mutually_exclusive_group()
    take.add_argument("--listening", type=int, choices=(0, 15), help="12-second hold and shot, zero-based mission")
    take.add_argument("--dawn", action="store_true", help="14-second first mission from the opening to the road")
    take.add_argument("--recon", action="store_true", help="14-second aircraft, map and shot")
    take.add_argument("--signals", action="store_true", help="15-second signal montage")
    take.add_argument("--full-escort", action="store_true", help="33-second complete mission 02")
    take.add_argument("--courier", type=int, choices=[2, 7, 12, 17, 22], help="12-second courier mission")
    take.add_argument("--sweep", action="store_true", help="12-second break of contact in Normandy")
    take.add_argument("--witness", action="store_true", help="12-second patrol response to a masked shot")
    take.add_argument("--pad-run", action="store_true", help="7-second gamepad run in the Rhineland")
    take.add_argument("--watch", action="store_true", help="7-second aircraft tracking with two scope settings")
    take.add_argument("--trail", action="store_true", help="14-second simulated controller detour")
    take.add_argument("--chart", action="store_true", help="15-second touch map and extraction")
    take.add_argument("--barrage", action="store_true", help="12-second masked shot in the Ardennes")
    take.add_argument("--fronts", action="store_true", help="Five 4-second deployments with regional score")
    take.add_argument("--montage", action="store_true", help="15-second montage of the five fronts")
    take.add_argument("--return-flight", action="store_true", help="20-second mission and flypast")
    take.add_argument("--airdrop", action="store_true", help="9-second photo run in Provence")
    take.add_argument("--diversion", action="store_true", help="18-second stealth run")
    take.add_argument("--patrol", action="store_true", help="9-second patrol tracking shot")
    take.add_argument("--mail", action="store_true", help="16-second archive and alternate start with simulated touch")
    take.add_argument("--dispatch", action="store_true", help="36-second carrier run from mission 01 through the next insertion")
    take.add_argument("--bolt", "--carry", "--lean", "--depot", action="store_true", help="10-second take from mission 01")
    take.add_argument("--footsteps", choices=("tracks","stalk"), help="Ardennes controller walk or Vosges touch patrol")
    take.add_argument("--dial", choices=("11","16"), help="10-second variable magnification, touch or controller")
    take.add_argument("--valley", action="store_true", help="25-second gameplay across five regions")
    take.add_argument("--disperse", action="store_true", help="12-second reaction to a near miss in Normandy")
    take.add_argument("--wrist", action="store_true", help="12-second navigation, shot and reload in Normandy")
    take.add_argument("--meadow", action="store_true", help="12-second flight or stealth approach in Normandy")
    args = parser.parse_args()
    encode(args.folder, args.output, args.picture, args.bolt, args.diversion, args.patrol, args.airdrop, args.return_flight, args.montage, args.barrage, args.fronts, args.chart, args.trail, args.watch, args.witness, args.recon, args.dawn, args.listening, args.pad_run, args.sweep, args.courier, args.full_escort, args.signals, args.dispatch, args.mail, args.footsteps, args.dial, args.meadow, args.valley, args.wrist, args.disperse)
