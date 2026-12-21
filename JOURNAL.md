# Journal de production

## 0.1.0 • 21 décembre 2026

Première version Godot 4.7.2 pour Android ARM64, paquet fr.lignedebrume.campagne. Le dépôt SniperReal contient la licence GPLv3 du commit initial.

### Jeu

- Cinq zones ouvertes de 390 × 390 m, 25 opérations, panoramas et végétation propres à chaque région. Les villages partagent une bibliothèque de formes et plusieurs implantations.
- Introduction animée, progression locale, choix libre de la mission, pause avec carte, repli et écran de résultat.
- Visée ×6 et ×10, souffle, recul, rechargement, déplacement accroupi, course, patrouilles, alertes et couverture derrière les bâtiments principaux.
- Manette, tactile et clavier, réglage de sensibilité et mode Éco.
- Musique originale, vent, bruitages et sources audio 3D. Le montage des cinq régions dispose de pistes stéréo et 5.1. Le mixage 5.1 est issu des pistes originales car la capture multicanal directe du moteur a échoué.

### Vérification

- La commande de test du README a fait aboutir les 25 missions et vérifié 105 segments de trajet sur la grille. Boutons de manette simulés et déplacement tactile simulé. Le test a détecté et permis de corriger un bouton de transition qui interceptait le premier geste.
- Les mêmes tests ont abouti avec les données et scripts compilés extraits de l’APK. Le moteur des tests est celui de Linux. Les bibliothèques Android n’ont pas été exécutées sur téléphone.
- APK exporté en mode release avec un certificat de test local. Signatures v2 et v3 et alignement vérifiés. API minimale 24, cible 36. Aucune permission réseau requise.
- Captures dans le moteur en 1280 × 720 avec entrées programmées. Le film du bocage montre une première version avec un repli raccourci. Les Ardennes montrent la version mise à jour et les commandes tactiles. La cadence d’un film ne mesure pas celle du jeu.

### Suites prioritaires

Diversifier les tracés et les architectures des villages, renforcer les reliefs et les matériaux, améliorer l’animation des combattants et les collisions de végétation. Ajouter des défis propres à chaque opération. Tester les gâchettes et les deux sticks sur plusieurs manettes physiques. Mesurer la mémoire, les temps d’image et la chauffe sur des téléphones Android. Vérifier la restitution des positions sonores au casque et sur un système multicanal.
