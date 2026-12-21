# Journal de production

## 0.4.0 • 21 décembre 2026

### Patrouilles et infiltration

Les quinze gardes de chaque région ont désormais une mémoire individuelle. La détection dépend de l’orientation du garde, de la ligne de vue, de la distance, du déplacement et de la posture du joueur. Les bruits de pas et les tirs attirent les gardes à portée. Les obstacles atténuent la portée du bruit. Une alerte transmise aux voisins déclenche une recherche, mais le garde doit voir le joueur pour tirer.

La jauge de soupçon donne au joueur le temps de se cacher. Après la perte de contact, les gardes se dirigent vers la dernière zone connue puis regagnent leur poste. Les chemins sont calculés sur une grille d’un mètre, avec un contrôle supplémentaire des collisions à chaque pas. La première route de Normandie accueille un camion de ravitaillement utilisable comme couverture.

### Vérifications

- Les simulations à 10, 24, 30 et 60 images par seconde contrôlent le champ de vision, les pas, la posture, les alertes locales, la riposte, la rupture de contact derrière le camion et le retour au poste. Le trajet de contrôle contourne le camion sur 13,76 m.
- Le contrôle indépendant des 50 circuits mobiles sur les cinq cartes a échantillonné 15 000 pas de simulation. Aucun saut, point dans un volume solide ou circuit incomplet détecté. Les 1 150 positions des caméras d’introduction restent libres.
- Les sources et les scripts extraits du paquet Android passent les contrôles de perception, les 96 cas de recharge, les 25 simulations de missions et les 105 segments de trajet. L’APK ARM64 version 4 conserve le certificat de test. Signatures v2 et v3 et alignement 16 Kio vérifiés.
- Le film « À couvert » reproduit la mission 1 avec la commande `film 0 cover` sous Linux. Au passage derrière le camion, le statut change de « Repéré » à « Recherche » et le joueur conserve ses 100 points de vie. Le scénario rejoué avec les données du paquet confirme la progression au deuxième objectif. Le premier essai accéléré du scénario distinct `film 0` sans affichage a signalé des ressources encore en mémoire à la fermeture. Le second essai accéléré et la lecture à vitesse réelle se sont terminés sans cet avertissement.

### Limites et prochaine priorité

La végétation décorative ne coupe pas la vision. La recherche suit une estimation du bruit ou la dernière position aperçue, avec des circuits de garde prédéfinis. Les gardes ne s’évitent pas mutuellement. Les tests ne valident ni la fluidité sur téléphone ni les manettes physiques. La prochaine étape concerne la variété et la progression des 25 opérations.

## 0.3.0 • 21 décembre 2026

### Fusil et animations en vue subjective

Le modèle comporte une crosse profilée, une culasse mobile, une lunette à molettes graduées et une lentille teintée. Le reflet du verre est calculé par un shader. Le déplacement, la rotation de la caméra et le recul modifient la pose. L’arme rejoint progressivement l’axe de visée en 0,23 seconde. La reconnaissance commence lorsque le réticule de la lunette apparaît.

La main droite quitte la poignée, accompagne le levier et revient en position. Après le tir, la douille tourne et retombe. Une demande de recharge pendant le cycle est mémorisée. Le joueur voit ensuite chaque cartouche passer de la réserve au magasin et entend les sons d’ouverture, d’insertion et de fermeture. Une cartouche demande 1,99 seconde, cinq demandent 4,71 secondes. Ces durées sont des choix de jeu.

### Vérifications

- Les tests sur les sources puis sur les ressources et scripts compilés extraits de l’APK valident les 25 missions, les 105 segments de trajet et les entrées simulées. Le contrôle indépendant des introductions couvre 1 150 positions de caméra.
- Le test `check_weapon.gd` vérifie 96 cas de recharge en combinant six niveaux de magasin, quatre niveaux de réserve et quatre cadences simulées (10, 24, 30 et 60 images par seconde). Il contrôle aussi l’éjection unique, le suivi du levier par le gant, le blocage du double tir, la visée, la pause et la réinitialisation.
- APK Android ARM64, version 3, API minimale 24 et cible 36. Signatures v2 et v3, alignement 16 Kio et continuité du certificat de test vérifiés.
- Le film de la mission 1 a été enregistré dans Godot sous Linux. Le scénario automatisé valide le premier objectif et termine sur le trajet de repli avec cinq cartouches dans le magasin et 29 en réserve. Les vues tactiles de la mission 16 ont été rendues sous Linux avec les données extraites du paquet Android.

### Coût du rendu

Les pièces fixes de chaque ensemble mobile sont regroupées par matériau. Les maillages de vue subjective ne projettent plus d’ombres dans le décor. Sur les cinq vues de départ de `tools/survey.gd`, dans les mêmes conditions que la version 0.2.0, le nombre moyen d’appels de rendu passe de 832,2 à 621,2 (−25,4 %). Le nombre moyen de primitives passe de 352 879 à 350 055. Le test est effectué sur Mesa sous Linux et ne mesure pas la fluidité sur Android.

### Limites et suite

Les doigts sont préformés, la douille n’interagit pas avec le terrain et certaines poses peuvent se traverser. Les matériaux et le modèle sont des interprétations visuelles. La vidéo est stéréo. Aucune validation sur téléphone ou manette physique. La prochaine priorité est la perception des patrouilles, la recherche après une alerte et les possibilités d’infiltration.

## 0.2.0 • 21 décembre 2026

### Décors et éclairage

- La Normandie reçoit des haies, des vergers et des façades à colombages. En Provence, les rangs de vignes bordent les pistes claires. Les maisons ont des toits à faible pente et des volets verts.
- Dans les Vosges, des troncs et des piles de grumes encadrent la route. La caméra d’introduction suit désormais l’axe d’arrivée pour éviter de traverser le nouveau rideau de sapins.
- Dans les Ardennes, des lanternes éclairent la neige et les façades au crépuscule. En Rhénanie, la route passe sous des passerelles métalliques entre les cheminées. Les piles de bois, les piliers et les fûts ajoutés ont des volumes de collision simples.
- Le relief extérieur, l’orientation du soleil, la lumière ambiante et la brume varient par région. Les chemins reçoivent des traces de roues, des reflets irréguliers et des normales de surface. Une texture calculée à la création de la région assombrit le sol sous les structures et les arbres.
- La visée ajuste progressivement le contraste pour mieux distinguer les silhouettes dans la brume. La sortie de la lunette restaure les réglages de la région.

### Vérifications

Les tests sur les sources puis sur les données extraites de l’APK ont validé les 25 opérations, 105 segments de trajet et les commandes simulées. Ils contrôlent aussi les deux réglages graphiques, la génération des ombres au sol et la visibilité initiale des postes d’observation des missions 6, 11 et 21. Ce dernier contrôle utilise les volumes de collision et le relief.

Le contrôle des trajectoires d’introduction a échantillonné 1 150 positions de caméra sur les 25 missions. Aucun passage dans le sol ou dans un volume solide n’a été détecté. Le contrôle ne couvre pas les plans de végétation.

Le paquet Android ARM64 version 2 est signé avec le certificat de test de la 0.1.0. Signatures v2 et v3 et alignement 16 Kio contrôlés. Aucun matériel Android ou contrôleur physique n’a été utilisé.

### Comparaison des rendus

Le terrain est divisé en 25 morceaux pour que le moteur écarte les sections hors champ. Les cylindres fixes partagent leurs géométries par profil et par matériau. Le tableau reprend les compteurs Godot de la scène complète, au troisième rendu après l’entrée en jeu, avec interface tactile, mode normal et résolution de 1 280 × 720. Les valeurs de référence proviennent du commit bb2861b. Le script de mesure est dans `tools/survey.gd`.

| Région | Appels 0.1 | Appels 0.2 | Primitives 0.1 | Primitives 0.2 |
| --- | ---: | ---: | ---: | ---: |
| Normandie | 927 | 872 | 454 961 | 323 559 |
| Provence | 934 | 769 | 431 335 | 302 063 |
| Vosges | 1 052 | 880 | 458 695 | 396 935 |
| Ardennes | 829 | 770 | 438 819 | 310 099 |
| Rhénanie | 995 | 870 | 532 489 | 431 739 |

En moyenne sur ces cinq vues, les appels de rendu diminuent de 12,2 % et les primitives de 23,8 %. La capture utilise le rendu logiciel Mesa sous Linux. Le temps GPU, les images par seconde, la mémoire et la consommation doivent encore être mesurés sur smartphone. Les plantes utilisent toujours des plans texturés et la végétation décorative reste traversable.

### Prochaine priorité

Reprendre le fusil, les mains, la culasse et les transitions de visée, puis vérifier leur lisibilité en mouvement avec une manette.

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
