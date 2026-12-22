"""Build a standalone mobile viewer comparing the first three seconds on each front."""
from pathlib import Path
import sys

from optics_gallery import comparison
from relief_gallery import jpg


FRONTS = [
    ("Normandie", 7, "Les voiles descendent derrière le village. Suivez la silhouette suspendue au premier plan et le transport qui passe près du clocher."),
    ("Provence", 6, "La caméra regarde plus haut pour suivre le largage au-delà des ailes du moulin. Les deux plans diffèrent aussi par leur cadrage."),
    ("Vosges", 2, "Un panache de terre se lève derrière le village au passage des oiseaux. Le bruit arrive après la lumière."),
    ("Ardennes", 5, "À droite de la route enneigée, la lueur éclaire la barrière. Le nuage de poudreuse reste près du sol."),
    ("Rhénanie", 5, "Observez les étincelles à droite des cheminées. La fumée se décale avec le vent."),
]


def build(before, after, output):
    groups = []
    for zone, (name, first, note) in enumerate(FRONTS):
        images = []
        for frame in (8, 16, 21, 24, 28, 31, 36, 40, 48, 60):
            path = f"opening-{zone*72 + frame:03d}.png"
            # The first captured gameplay frame follows one simulation step.
            images.append(dict(n=frame+1, old=jpg(before / path), now=jpg(after / path)))
        groups.append(dict(title=name, images=images, first=first, note=note))
    comparison(output, groups, "Les cinq ouvertures", "1944 – 1945", "0.26.0", "0.27.0",
               "Utilisez les flèches pour parcourir dix instants de chaque ouverture. "
               "Les deux versions ont été rendues avec les ressources des APK dans Godot sur ordinateur. "
               "Les particules et les ombres peuvent varier entre deux prises.", 0, FRONTS[0][1])


if __name__ == "__main__":
    build(*map(Path, sys.argv[1:]))
