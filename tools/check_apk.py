"""Static checks for the signed, offline ARM64 Godot package. Requires Android Build Tools."""
import argparse
import configparser
import hashlib
from pathlib import Path
import re
import struct
import subprocess
import zipfile


def require(ok, message):
    if not ok:
        raise SystemExit("Échec du contrôle • " + message)


def output(*cmd):
    return subprocess.check_output(cmd, text=True)


def signatures(apk):
    log = output("apksigner", "verify", "--verbose", "--print-certs", apk)
    for version in [2, 3]:
        require(re.search(rf"Verified using v{version} scheme .*: true", log),
                f"signature v{version}")
    keys = re.findall(r"certificate SHA-256 digest: ([0-9a-f]+)", log)
    require(len(keys) == 1, "certificat unique")
    return keys[0]


def native(data):
    # ELF64 little endian. Check actual load segments, including congruence,
    # even when the installer will extract a compressed library from the ZIP.
    require(data[:6] == b"\x7fELF\x02\x01" and struct.unpack_from("<H", data, 18)[0] == 183,
            "bibliothèque AArch64")
    start = struct.unpack_from("<Q", data, 32)[0]
    stride, count = struct.unpack_from("<HH", data, 54)
    require(stride >= 56 and start + count * stride <= len(data), "table ELF")
    loads = 0
    for i in range(count):
        kind, flags, offset, addr, _, length, size, alignment = struct.unpack_from(
            "<II6Q", data, start + stride * i)
        if kind != 1:
            continue
        require(alignment >= 16384 and alignment & (alignment - 1) == 0
                and (addr - offset) % alignment == 0, "alignement ELF de 16 Kio")
        require(offset + length <= len(data) and length <= size, "taille du segment")
        loads += 1
    require(loads > 0, "segments ELF")
    return loads


def package(apk):
    info = output("aapt", "dump", "badging", apk)
    match = re.search(r"package: name='([^']+)' versionCode='(\d+)' versionName='([^']+)'", info)
    require(match, "identité du paquet")
    name, code, version = match.groups()
    return name, int(code), version, info


def resource_links(z, files):
    # Godot ships .remap and .import indirections in the Android assets.
    # Examine only the exported destinations, never the build-time sources.
    assets = {item[7:] for item in files if item.startswith("assets/") and not item.endswith("/")}
    for item in assets:
        require("\\" not in item and not {"", ".", ".."}.intersection(item.split("/")),
                "chemin de ressource ambigu")
    links = 0
    referenced = set()
    for item in sorted(assets):
        if not item.endswith((".import", ".remap")):
            continue
        text = z.read("assets/" + item).decode("utf8").split("[deps]")[0]
        require(text.startswith("[remap]"), f"en-tête de {item}")
        paths = re.findall(r'^path(?:\.[\w.-]+)?="([^"]+)"', text, re.MULTILINE)
        require(paths, f"renvoi absent dans {item}")
        for path in paths:
            target = path.removeprefix("res://")
            require(path.startswith("res://") and target in assets, f"ressource absente pour {item}")
            require(not target.endswith((".import", ".remap")), f"renvoi en chaîne pour {item}")
            if item.endswith(".gd.remap"):
                require(target == item[:-len(".remap")] + "c", f"script incorrect pour {item}")
            require(z.getinfo("assets/" + target).file_size > 0, f"ressource vide pour {item}")
            referenced.add(target)
            links += 1
    for item in assets:
        if item.endswith((".gdc", ".scn", ".ctex", ".oggvorbisstr", ".fontdata")):
            require(item in referenced, f"ressource sans renvoi pour {item}")
    return assets, links


def compare_pack(z, assets, pack):
    with zipfile.ZipFile(pack) as desktop:
        names = [n for n in desktop.namelist() if not n.endswith("/")]
        require(len(names) == len(assets) and set(names) == assets,
                "inventaire du paquet de test différent de l’APK")
        for name in sorted(names):
            require(desktop.read(name) == z.read("assets/" + name), f"contenu différent pour {name}")
        print(f"{len(names)} ressources du paquet de test identiques octet pour octet à celles de l’APK")


def run(apk, previous, pack=None):
    config = configparser.ConfigParser()
    config.read(Path(__file__).resolve().parents[1] / "export_presets.cfg")
    preset = config["preset.0.options"]
    name, code, version, info = package(apk)
    require(name == preset["package/unique_name"].strip('"')
            and code == int(preset["version/code"])
            and version == preset["version/name"].strip('"'), "version et nom Android")
    for field in ["sdkVersion:'24'", "targetSdkVersion:'36'", "native-code: 'arm64-v8a'",
                  "application-label:'Ligne de brume'", "android.hardware.screen.landscape"]:
        require(field in info, field)
    manifest = output("aapt", "dump", "xmltree", apk, "AndroidManifest.xml")
    require("android.intent.action.MAIN" in manifest and "android.intent.category.LAUNCHER" in manifest,
            "activité de lancement")
    require("uses-permission" not in manifest, "permission Android inattendue")
    require("application-debuggable" not in info, "paquet de débogage")
    print(f"Ligne de brume {version} • code {code} • {name}")
    print("Android API 24 à l’installation • cible 36 • paysage • aucune permission demandée")
    signer = signatures(apk)
    if previous:
        old_name, old_code, old_version, _ = package(previous)
        require(old_name == name and old_code < code and signatures(previous) == signer,
                "continuité de la signature et du code de version")
        print(f"Certificat identique à la version {old_version} • code supérieur")
    output("zipalign", "-c", "-P", "16", "4", apk)
    print("Signatures v2 et v3 vérifiées • alignement ZIP contrôlé")
    with zipfile.ZipFile(apk) as z:
        files = set(z.namelist())
        require(len(files) == len(z.infolist()) and z.testzip() is None, "intégrité ZIP")
        require({"assets/project.binary", "assets/main.tscn.remap", "classes.dex",
                 "assets/sound/guet.ogg.import", "assets/sound/urgence.ogg.import",
                 "assets/art/courier_near.res", "assets/art/courier_far.res", "assets/art/parcels.png.import", "assets/art/liaison.res", "assets/alloy.gdshader", "assets/propeller.gdshader", "assets/terrain.gdshader", "assets/uniform.gdshader", "assets/contact.gdshader"} <= files, "ressources principales")
        for script in ["main", "campaign", "assemblies", "landscape", "models", "scenery", "world",
                       "beacon", "courier", "sweep", "carry", "lean", "controls", "magnifier", "sight_cells", "trigger", "chart", "reconnaissance", "service_record", "patrol", "satchel", "archive", "diversion", "barrage", "wing_wake", "epilogue", "cinema", "overture", "resonance", "soundscape", "armory", "sentry", "impacts",
                       "field_radio", "short_circuit", "gait", "contact", "transport", "fracture"]:
            require(f"assets/{script}.gdc" in files, script)
        require({"assets/art/liaison_mid.res", "assets/art/liaison_far.res",
                 "assets/wing_wake.gdshader"} <= files, "niveaux de détail du survol")
        require({"assets/relief.gdc", "assets/relief.gdshader"} <= files, "relief")
        require({"assets/weather.gdc", "assets/vault.gdshader",
                 "assets/panorama.gdshaderinc", "assets/cloud_layer.gdshaderinc"} <= files, "ciel dynamique")
        for name in ["haze", "stratus"] + [f"front_{zone}" for zone in range(5)]:
            path = f"assets/art/relief/{name}.png.import"
            require(path in files, path)
            images = re.findall(rb'path[^=]*="res://([^"]+\.ctex)"', z.read(path))
            require(any("assets/" + item.decode() in files for item in images), name)
        require({"assets/wrist.gdc", "assets/wrist.gdshader", "assets/art/post/dial.jpg.import",
                 "assets/art/weapon/support.res", "assets/art/weapon/eco_support.res"} <= files, "boussole et main gauche")
        require({"assets/valley_light.gdc", "assets/valley_light.gdshader",
                 "assets/airborne.gdshader"} <= files, "lumière locale")
        for zone in range(5):
            name = f"assets/art/relief/light_{zone}.res"
            require(name in files and z.getinfo(name).file_size > 200000, name)
        print("Cinq volumes de lumière et matériaux de brume et de particules présents")
        print("Cinq reliefs régionaux, brume et ciel dynamique présents")
        print("Trois maillages d’avion et rendu des tourbillons présents")
        for zone in range(5):
            path = f"assets/art/charts/{zone}.jpg.import"
            require(path in files, path)
            sheet = re.search(rb'path="res://([^"]+)"', z.read(path))
            require(sheet and "assets/" + sheet[1].decode() in files, path)
        print("Cinq cartes topographiques et ressources importées présentes")
        for surface in ("wood", "steel", "stone", "soil", "snow", "glass"):
            path = f"assets/sound/impact_{surface}.ogg.import"
            require(path in files, path)
            clip = re.search(rb'path="res://([^"]+)"', z.read(path))
            require(clip and "assets/" + clip[1].decode() in files, surface)
        kit = re.search(rb'path="res://([^"]+)"', z.read("assets/sound/kit.ogg.import"))
        require(kit and "assets/" + kit[1].decode() in files, "bruitage de chute")
        print("Six sons d’impact et leurs ressources importées présents")
        require({"assets/grove.gdc", "assets/leaves.gdshader", "assets/bark.gdshader"} <= files, "arbres et vent")
        print("Gestion des troncs et matériaux du vent et de l’écorce présents")
        require({"assets/" + n for n in ("postroom.gdc","post_album.gdc","post_points.gdc",
                                         "postroom.gdshader","postdial.gdshader")} <= files,
                "bureau de réception")
        for prop in ["stamp.png", "dial.jpg"] + [f"{i:02}.jpg" for i in range(1,26)]:
            path = f"assets/art/post/{prop}.import"
            require(path in files, path)
            refs = re.findall(rb'path(?:\.[a-z0-9_]+)?="res://([^"]+)"', z.read(path))
            require(any("assets/"+ref.decode() in files for ref in refs), prop)
        print("Bureau, boussole, tampon et 25 dépêches présents")
        require({"assets/dispatch.gdc", "assets/pigeon.gdc"} <= files, "postes de liaison")
        print("Postes de liaison et pigeons présents")
        require({"assets/reeds.gdc", "assets/reeds.gdshader"} <= files, "hautes herbes")
        print("Dissimulation et matériau des hautes herbes présents")
        require({"assets/stores.gdc", "assets/stores.gdshader"} <= files, "dépôts et ferrures")
        require("assets/beacon.gdshader" in files, "feu de signalisation")
        require("assets/sound/detent.ogg.import" in files, "bague de zoom")
        require({"assets/footfall.gdc","assets/sole.gdshader"} <= files, "empreintes")
        steps = [f"pas_{m}_{side}" for m in ("boue","herbe","feuilles","neige","cailloux") for side in range(2)]
        require("assets/disperse.gdc" in files,"réflexe de protection")
        for name in steps + ["sangle", "manche", "prise", "affut", "cachet", "plumes", "ailier", "coda_estuaire", "coda_lavande", "coda_sapins", "coda_givre", "coda_acier", "coda_courrier", "beacon", "pouls", "reprise", "facade", "suspens", "whistle", "swing", "gravel", "clack", "shutter", "passage", "estuaire", "lavande", "sapins", "givre", "acier", "salve", "revers"]:
            path = f"assets/sound/{name}.ogg.import"
            require(path in files, path)
            clip = re.search(rb'path="res://([^"]+)"', z.read(path))
            require(clip and "assets/" + clip[1].decode() in files, name)
        print("Dix sons de pas, empreintes et sixième piste musicale présents")
        print("Deux moteurs distincts, cinq fins musicales et contrechant des escortes présents")
        print("Cordes de visée, pouls, reprise de souffle et écho de façade présents")
        print("Cinq thèmes régionaux, sifflet, détonation, écho, survol, obturateur, lancer et contacts présents")
        for name in ["panel.jpg", "dial.png", "flare.png", "soot.png", "arc.ogg"]:
            folder = "sound" if name.endswith(".ogg") else "art/relay"
            path = f"assets/{folder}/{name}.import"
            require(path in files, path)
            resources = re.findall(rb'path(?:\.\w+)?="res://([^"]+)"', z.read(path))
            require(any("assets/" + x.decode() in files for x in resources), name)
        print("Façade, cadran, textures d’effets et son du poste radio présents")
        require({"assets/rifle.gdc", "assets/lens.gdshader", "assets/eyepiece.gdshader",
                 "assets/smoke.gdshader"} <= files,
                "animation du fusil")
        for part in ("barrel", "support", "action", "grip", "cuff", "round", "spent", "patina"):
            require(f"assets/art/weapon/{part}.res" in files, part)
            if part != "patina":
                require(f"assets/art/weapon/eco_{part}.res" in files, part + " Éco")
        print("Sept maillages du fusil en deux résolutions, grain, optique 3D, oculaire et fumée présents")
        require({"assets/architecture.gdc", "assets/joinery.gdc", "assets/joinery.gdshader"} <= files, "façades et intérieurs")
        print("Maillages procéduraux et matériau des fenêtres présents")
        require({"assets/coachwork.gdshader", "assets/art/lorry_near.res",
                 "assets/art/lorry_middle.res", "assets/art/lorry_far.res"} <= files, "camion et matériaux")
        print("Maillages et matériau du camion présents")
        for actor in ["guard", "officer"]:
            for level in ["near", "far"]:
                require(f"assets/art/{actor}_{level}.res" in files, "maillage de patrouille")
        print("Quatre maillages de patrouille et matériaux présents")
        print("Signal de repli, matériau animé et son présents")
        print("Deux maillages de liaison et script d’escorte présents")
        for item in files:
            require(not item.startswith(("assets/tools/", "assets/build/")) and
                    not item.lower().endswith((".keystore", ".jks", ".pem", ".p12", ".idsig", ".gd")),
                    "fichier inattendu dans le paquet")
        assets, links = resource_links(z, files)
        print(f"{links} renvois Godot vérifiés vers des ressources embarquées")
        if pack:
            compare_pack(z, assets, pack)
        so = sorted(item for item in files if item.endswith(".so"))
        require("lib/arm64-v8a/libgodot_android.so" in so, "bibliothèque Godot")
        for item in so:
            require(item.startswith("lib/arm64-v8a/"), "architecture native")
            print(f"{Path(item).name} • {native(z.read(item))} segments ELF compatibles 16 Kio")
    print("SHA-256", hashlib.sha256(apk.read_bytes()).hexdigest())
    print("Contrôle statique terminé. L’installation et les essais matériels restent à faire.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("apk", type=Path)
    parser.add_argument("--previous", type=Path)
    parser.add_argument("--pack", type=Path, help="Compare the Android assets with the tested Godot ZIP")
    args = parser.parse_args()
    run(args.apk, args.previous, args.pack)
