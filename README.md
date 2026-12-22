# Ligne de brume • SniperReal

Jeu de précision en vue subjective sur Android, développé avec Godot 4.7.2. Les opérations sont fictives et se déroulent entre juin 1944 et mars 1945. La version 0.49.0 vise les appareils ARM64 en mode paysage, avec OpenGL ES 3 et Android 7 ou plus récent.

## Un tir manqué pendant la salve

**En Normandie, attendez le signal « Tir assourdi » et tirez juste à côté de la sentinelle.** Le garde baisse la tête, dégage sa main du fusil et se précipite vers une caisse. Vous pouvez le suivre à la lunette. Sans contact visuel, il ignore où vous êtes. Le bruit d’un autre tir, s’il est entendu, peut relancer la recherche.

| Mission 01 · Lunette du joueur | Même tir · Caméra de test |
| --- | --- |
| ![Réaction des gardes dans la lunette](docs/dispersion-tir.jpg) | ![Le garde protège sa tête de la main](docs/dispersion.jpg) |

Les gardes réagissent aux balles qui passent à moins de 2,75 m de leur torse. Les obstacles arrêtent la détection. Chacun choisit une place libre près d’un abri ou tente un écart en terrain découvert. La mention **Dispersion** signale la manœuvre. Les [essais en mode normal et Éco](docs/dispersion-0.49.0.csv) couvrent les premiers postes des cinq régions. Les images sont numérotées à partir de zéro, à 24 images par seconde.

## La boussole au poignet

**Avec cinq cartouches, hors visée, appuyez sur X, touchez Boussole ou pressez R.** Le joueur écarte le fusil de la main droite, lâche le fût de la main gauche et tourne le poignet. Le trait clair en haut du cadran donne votre cap. Alignez le triangle orange sur ce trait pour regarder vers l’objectif. Si vous avez posé un repère sur la carte, le triangle indique ce repère en priorité.

| Mission 01 · Direction de l’objectif | Mission 16 · Repère sur la carte |
| --- | --- |
| ![Lecture du cap pendant la salve en Normandie](docs/boussole.jpg) | ![Boussole dans les Ardennes avec commandes tactiles](docs/boussole-ardennes.jpg) |

Dans les Ardennes, la capture montre un cap de 120° et un repère à 328°. Le virage le plus court est de 152° vers la gauche. La distance au poignet est à vol d’oiseau. La carte permet de choisir un passage entre les obstacles.

Une seconde pression range la boussole. Elle se range aussi au bout de cinq secondes, à la visée, au tir, à la course, en se penchant ou en préparant un lancer. La lecture ne suspend pas les patrouilles. Dès qu’une cartouche manque, la même commande sert à recharger.

## La lumière des vallées

Sur la route de Normandie, regardez la lumière passer entre les arbres et le clocher. Dans les Vosges, les feuilles mortes basculent en traversant les zones d’ombre. Levez la lunette pour dégager la vue sur le poste. Sur le Rhin, les cendres montent dans la lueur des hauts fourneaux.

![Le clocher dans la brume au passage des avions](docs/lumiere-normandie.jpg)

Le relief, les bâtiments et les arbres filtrent la lumière dans les cinq régions. Le vent entraîne le pollen, la poussière, les feuilles, les cristaux de neige ou la cendre. La carte et la pause suspendent ces nouveaux mouvements. Les effets sont visuels et les gardes conservent les mêmes règles de détection.

Sur les appareils dont le débit d’images baisse, activer **Éco**. Ce réglage désactive la nouvelle brume locale et les particules associées, libère la texture 3D et conserve le brouillard de distance. Le [relevé des 50 cadrages](docs/lumiere-0.47.0.csv) compare les compteurs du moteur avec ceux de la 0.46.0. Il ne mesure pas les performances sur téléphone.

## Au ras des herbes

**Normandie, mission 01.** Depuis la route, repérez les épis à gauche du clocher. Accroupissez-vous avant de franchir la clôture par une ouverture, puis arrêtez-vous au milieu des tiges. Quand le témoin « Dissimulé » apparaît, vous pouvez lever la lunette. Surveillez la patrouille. Un garde qui vous a vu entrer peut continuer à vous suivre.

![Lumière du matin sur les épis devant le clocher de Normandie](docs/epis-normandie.jpg)

Les tiges se couchent dans le sens du passage, puis se redressent en une seconde environ. Le soleil éclaire les extrémités en contre-jour. En visée, la géométrie détaillée revient jusque dans les massifs éloignés. Ces effets sont visuels. Ils ne modifient ni les règles de détection ni les trajectoires de tir.

Le moteur écarte une partie des objets hors champ dans les cinq régions. Sur [50 vues fixes](docs/terrain-0.46.0.csv), Godot a soumis 12,38 % de primitives en moins qu’en 0.45.0, dont 19,38 % sur les dix vues depuis la route. Le coût des calculs et des transferts de données dépend de l’appareil. La fluidité sur téléphone reste à mesurer.

## La bague de la lunette

**Mission 16, Ardennes.** Suivez la route jusqu’à la première lanterne. Le poste radio se trouve derrière la patrouille. Levez la lunette, gardez un peu de paysage dans le cadre pour suivre les mouvements, puis resserrez la vue sur le cadran. Les chiffres gravés se déplacent sous le triangle doré. Le réticule reste au centre.

| Manette · Ardennes | Tactile · Vosges |
| --- | --- |
| ![Réglage à la manette sur le poste radio](docs/bague-ardennes.jpg) | ![Zoom tactile pendant le passage de la patrouille](docs/bague-vosges.jpg) |

- **Manette.** Maintenez LT, enfoncez le stick droit (R3) et inclinez-le vers le haut pour grossir ou vers le bas pour élargir la vue. Relâchez R3 et laissez le stick revenir au centre pour reprendre le contrôle du regard. Le stick gauche reste disponible.
- **Tactile.** En visée, glissez verticalement depuis le bouton Zoom. Un autre doigt peut continuer à déplacer le regard pendant le geste. La disposition pour gaucher fonctionne aussi.
- **Raccourci.** Une pression sur Y, Zoom ou F choisit ×10 en dessous de ×8 et ×6 à partir de ×8. Quitter la visée conserve la valeur pour la prochaine observation de la mission.

Le grossissement continu et le fusil M1903A4 forment un choix de jouabilité. La lunette du jeu ne reproduit pas l’équipement historique standard. Les films utilisent des commandes simulées et un cadrage assisté par des pilotes de test extérieurs à l’application.

## Sur la piste

**Dans les Ardennes, mission 16.** En quittant la route, vous entendez le bruit de la boue céder au craquement de la neige. Avancez jusqu’au bas-côté, puis reculez en regardant le sol. Chaque appui laisse une empreinte. Les bottes alternent et les marques suivent la pente. Les clôtures de Normandie et des Ardennes ont désormais des ouvertures entre les tronçons. Les poteaux et les traverses basses arrêtent le déplacement.

| Ardennes · mission 16 | Vosges · mission 11 |
| --- | --- |
| ![Traces laissées au bord de la route](docs/empreintes.jpg) | ![Passage de la patrouille au premier plan](docs/affut.jpg) |

**Dans les Vosges.** Écoutez la transition entre feuilles et gravier quand un garde traverse la route. Les pas des gardes et des agents viennent du pied qui touche le sol. La musique introduit une partie de cordes pincées quand la patrouille approche. Un pas étouffé derrière un obstacle ne déclenche pas cette entrée musicale. Si vous coupez la musique, les pas restent audibles.

Le terrain distingue cinq textures sonores avec une variante pour chaque pied. La limite route-champ est une approximation de la courbe visible. Les marques disparaissent progressivement entre 15 et 23 secondes et les plus anciennes sont recyclées au-delà de 112 appuis, ou 48 en mode Éco. Les gardes n’utilisent pas les traces pour vous suivre. Leur détection sonore conserve ses règles de distance et de posture.

## Le bureau des dépêches

Une victoire avec un message envoyé donne lieu à un nouveau plan. Après le survol ou le signal de l’agent secouru, la caméra s’approche de la carte. L’épingle indique la position du départ que vous venez d’ouvrir. Sur le pli qui annonce la mission suivante, le tampon imprime le mot « Reçu ». Vous pouvez passer la scène sans perdre le message.

| Réception après la mission 01 | Retour à la mission 16 depuis les archives |
| --- | --- |
| ![Le courrier de Bayeux sur la carte de Normandie](docs/depeche-bayeux.jpg) | ![Dépêche 20 dans les Ardennes, commandes tactiles](docs/depeche-ardennes.jpg) |

Après la première livraison, ouvrez **Dépêches** dans la campagne. Vous pouvez consulter un autre front sans quitter la mission sélectionnée. Le jeu charge le nouveau terrain quand vous confirmez **Départ bis**. Les plis de la version 0.42.0 restent consultables.

| Action | Manette | Tactile | Clavier |
| --- | --- | --- | --- |
| Ouvrir les dépêches | L3 | Dépêches | R |
| Feuilleter | Croix gauche ou droite | ‹ ou › | ← ou → |
| Revoir le tampon | Y | Revoir | R |
| Entrer en mission | A | Départ bis | Entrée |
| Fermer | B | Retour | Échap |

## Les ailes du réseau

**Mission 01, Le clocher muet.** À gauche de la route, près de la clôture, cherchez le panier aux bandes rouges et blanches. Il se trouve à 11 m du départ, dans la case C4. La carte indique sa direction avec deux ailes turquoise. Accroupissez-vous avec B, le bouton Bas ou C, baissez la lunette et regardez le panier à moins de 2,65 m. Restez immobile pendant 1,25 seconde. Le loquet s’ouvre et le pigeon prend son envol.

| Le poste dans les Ardennes | L’envol en Normandie |
| --- | --- |
| ![Jauge de l’envoi devant la cage](docs/poste-ardennes.jpg) | ![Pigeon au-dessus du clocher, extrait du jeu](docs/poste-envol.jpg) |

**Rejoignez le point de repli pour valider le message.** Une défaite ou un redémarrage avant la victoire annule l’envoi. Chaque mission comporte un poste facultatif. La récompense ouvre un autre départ dans la mission suivante de la même région. Le cinquième poste ramène à la première mission du front. Les 25 missions restent accessibles dès le départ.

Quand le rapport propose **Déployer par le passage**, touchez ce bouton, pressez le stick droit (R3) ou appuyez sur F. A conserve le lancement habituel. Si la prochaine mission proposée est différente de celle que vous venez de débloquer, retrouvez celle-ci dans le menu de campagne. Au briefing, appuyez sur le nom du départ, R3 ou F pour alterner entre les deux positions. Le jeu conserve les passages acquis. Après fermeture de l’application, le départ initial est sélectionné par défaut.

Le carnet hors ligne affiche [les 25 postes](docs/postes-0.42.0.csv) sur les cartes de la campagne. Pour chaque trajet, comparez les essais à la course et accroupi. Les deux suivent le même tracé sans combattre. En mission, adaptez votre approche aux déplacements de la patrouille. Le panier est un objet d’interaction sans collision et ne protège pas des tirs.

## Dans les hautes herbes

**En mission 01, longez la clôture à gauche de la route du clocher.** Au milieu des grands épis, appuyez sur B, Bas ou C et relâchez le stick. Après 0,65 seconde immobile, le témoin passe au vert si aucun garde ne vous voit. Vous pouvez observer à la lunette. Se pencher, se relever ou repartir annule la dissimulation. Un tir impose trois secondes d’attente avant que la jauge puisse se remplir de nouveau.

| Lisière en Rhénanie | Patrouille en recherche en Normandie |
| --- | --- |
| ![Arrivée près des épis](docs/herbes-rhin.jpg) | ![Vue du joueur accroupi dans les herbes](docs/herbes-affut.jpg) |

Un garde de passage peut distinguer votre silhouette à six mètres. En recherche active, il peut la voir à dix mètres. Si un garde vous voit déjà clairement, il peut continuer à vous suivre. Un signalement récent rend aussi les autres gardes plus attentifs. Les herbes laissent passer les sons et les tirs.

**Ouvrez la carte avec ↑, Carte ou M.** Zoomez avec RB ou +. Les épis verts apparaissent aux échelles ×2 et ×4. Posez un repère sur un épi avec A ou le bouton de placement pour calculer un chemin. Chaque région compte vingt îlots, quatre près de chaque poste. Le [relevé des emplacements](docs/ilots-0.41.0.csv) donne les distances depuis le point de départ de la première mission de chaque région.

![Repère sur un îlot en Normandie](docs/herbes-carte.jpg)

## Le temps du geste

**Appuyez une première fois sur X pour recharger, puis une seconde fois pour fermer la culasse après la cartouche en cours.** Au tactile, le bouton Recharger devient Fermer. Au clavier, utilisez R. Si le fusil est encore dans son cycle de recul, la deuxième pression annule la recharge en attente.

| Le laiton entre les doigts dans les Ardennes | Dernière cartouche avant la fermeture |
| --- | --- |
| ![Cartouche au-dessus du magasin](docs/geste-neige.jpg) | ![Fin de la recharge choisie à la manette](docs/geste-fermer.jpg) |

Le témoin au-dessus du compteur contient cinq silhouettes. Les dorées indiquent les cartouches en magasin. Les contours blancs annoncent les insertions prévues. Les emplacements gris resteront libres. Le compteur ne change que lorsque la main appuie sur la cartouche. Le tir et la visée restent bloqués jusqu’au retour de la culasse.

Après deux tirs, une recharge complète prend 2,67 secondes. Demander la fermeture pendant la première insertion ramène cette durée à 1,99 seconde. Les quatre cartouches du magasin sont utilisables et la cinquième reste en réserve. Aucune pression de tir effectuée pendant la recharge ne programme un départ de coup.

## Sous les branches

À l’approche du village en Normandie, quittez la route par la gauche. Faites quelques pas de côté près du verger. Les troncs ont désormais du volume, les racines suivent le relief et le vent déplace les cimes au-dessus des maisons. Dans les Ardennes, la neige éclaircit la base des sapins. Les cinq sites industriels de Rhénanie conservent quelques arbres au bord des décombres.

| Normandie · Mission 01 | Vosges · Mission 11 |
| --- | --- |
| ![Au soleil levant entre les arbres](docs/bois-normandie.jpg) | ![Lisière du bois dans les Vosges](docs/bois-vosges.jpg) |

Le mode Éco immobilise la végétation et réduit sa densité. Les troncs proches restent visibles. Les arbres sont décoratifs et ne protègent ni des tirs ni du regard des patrouilles. Utilisez les murs et les caisses pour vous mettre à couvert.

## Les dépôts de ravitaillement

Au début de la mission **Le clocher muet**, suivez la route vers le village. Les caisses sont à gauche avant le mirador. Accroupissez-vous près de la première pour voir le bois usé, les rivets et le marquage « LOT 44 ». Dans les Ardennes, la neige recouvre les couvercles. Depuis la route, essayez la lunette ×10 sur les sangles métalliques. La visée rétablit les ferrures en relief.

| Provence · Mission 06 | Ardennes · Mission 16 |
| --- | --- |
| ![Lot de ravitaillement au soleil](docs/depot-1.jpg) | ![Couvercle enneigé près du poste radio](docs/depot-3.jpg) |

Sur les [70 vues comparées](docs/depot-0.38.0.csv) des cinq régions, la 0.38.0 réduit de **12,35 %** le nombre total de primitives envoyées au moteur et de **5,39 %** le nombre d’appels de dessin. Les mesures portent sur les scènes entières à caméra identique sous Linux. Les performances sur smartphone restent à mesurer.

## Regarder au coin d’une maison

Restez à couvert, face à la rue. Appuyez sur **← ou →** de la croix directionnelle pour vous pencher du côté choisi. Sur l’écran, touchez l’une des deux silhouettes près du joystick. **Un deuxième appui du même côté vous redresse.** Vous pouvez aussi passer directement d’un côté à l’autre.

| Provence · Tactile en disposition gaucher | Normandie · Visée à la manette |
| --- | --- |
| ![Coup d’œil à gauche au moment du largage](docs/angle-provence.jpg) | ![Observation à droite du montant en bois](docs/angle-lunette.jpg) |

La caméra se décale de **43 cm debout** ou de **32 cm accroupi** si la place le permet. Le témoin devient orange quand un obstacle limite le mouvement. Les gardes peuvent alors vous apercevoir dès que votre tête dépasse du mur. À la lunette, le roulis diminue pour faciliter la visée. Les pieds restent en place tant que vous ne marchez pas.

Le passage de la manette au tactile ou l’inverse recentre la vue. La course, le rechargement et l’ouverture de la carte interrompent aussi le mouvement.

## Les voix du retour

**Au casque, écoutez le passage des deux avions.** En début de mission, le moteur de tête se décale d’une oreille à l’autre. L’ailier suit avec un régime légèrement plus bas. Chaque appareil a sa propre source 3D. La direction du regard change la répartition gauche-droite et la distance influe sur le niveau. Le changement de hauteur du son à l’approche puis à l’éloignement suit le mouvement de chaque avion.

![Écart de niveau entre les oreilles au passage de la formation](docs/stereo-bayeux.svg)

Les **25 fins de mission** ont désormais une phrase musicale de 6,75 secondes. Les cordes tiennent la note pendant le premier plan. Au changement de caméra, la percussion grave et le cor marquent le départ. Ramenez un agent de liaison et une seconde voix de carillon s’ajoute à la mélodie.

| Région | Instrument principal | Avec le carillon |
| --- | --- | --- |
| Normandie | Cor | 02 · Marcel |
| Provence | Harpe | 07 · André |
| Vosges | Cordes frottées | 12 · Lucien |
| Ardennes | Verre | 17 · Émile |
| Rhénanie | Cor grave | 22 · Henri |

Touchez **Musique** dans le menu ou appuyez sur **Y** pendant la sélection pour conserver uniquement les sons du monde. Au bilan, **Y** relance la scène. [Reproduire le test audio et le lecteur hors ligne](#reproduire-les-voix-du-retour).

## Les feux du repli

![Marcel lève son feu de signalisation au-dessus des haies](docs/signal-0.jpg)

Quand vous ramenez un agent au point de repli, il se tourne vers le poste et donne le signal. Le premier plan se déroule à l’endroit où il vous a rejoint. La lueur éclaire la manche et le visage, le vent emporte la fumée, puis la caméra rejoint les deux avions. Si vous partez seul, la séquence commence directement en vol.

**Voir la scène** · Pour le premier essai, lancez **Le courrier de Bayeux** en Normandie et choisissez **Guider** au départ. Attendez Marcel au repli. Touchez **Passer** pour accéder au bilan ou appuyez sur A à la manette. **Revoir** ou Y permet de reprendre la séquence du début. La victoire est enregistrée avant le premier plan.

| [Marcel • Normandie](docs/signal-0.jpg) | [André • Provence](docs/signal-1.jpg) | [Lucien • Vosges](docs/signal-2.jpg) | [Émile • Ardennes](docs/signal-3.jpg) | [Henri • Rhénanie](docs/signal-4.jpg) |
| --- | --- | --- | --- | --- |
| 02 | 07 | 12 | 17 | 22 |

Dans les réglages, **Économie** réduit le nombre de particules et coupe les tourbillons derrière les avions. La scène dure 6,75 secondes dans les deux modes. Le carnet hors ligne propose la vue du signal de chaque région dans la rubrique de fin de mission.

[Reproduire les prises et les contrôles](#reproduire-les-feux-du-repli)

## Les agents de liaison

![Marcel rejoint le joueur sur la route de Bayeux](docs/marcel.jpg)

Dans **Le courrier de Bayeux**, levez les yeux au départ. Un homme au béret et à l’écharpe rouge vous fait signe. Approchez à moins de huit mètres, en vue directe, et choisissez **Guider** sur l’écran. À la manette, utilisez **↓** sur la croix directionnelle. Au clavier, appuyez sur **E**.

- **Halte** fait accroupir l’agent sur place. Mettez-le à l’abri avant de traverser une cour surveillée. Ses pas peuvent attirer les gardes. **Suivre** le rappelle.
- La flèche turquoise et la distance permettent de le retrouver sans se retourner. Sur la carte, cherchez **L**. Si l’agent passe devant le canon, le tir est bloqué.
- Au repli, attendez son arrivée à sept mètres ou moins du point de sortie, en vue directe de ce point. Les conditions habituelles de sortie restent en vigueur. Pour partir sans lui, laissez-le en **Halte** à distance.
- Chaque escorte réussie donne un quatrième galet de diversion lors des prochains départs sur ce front. Vous pouvez rejouer la mission sans perdre la récompense. Les cinq escortes sont facultatives.

| Mission | Front | Agent |
| --- | --- | --- |
| 02 | Normandie | Marcel |
| 07 | Provence | André |
| 12 | Vosges | Lucien |
| 17 | Ardennes | Émile |
| 22 | Rhénanie | Henri |

[André répond à un ordre en Provence](docs/andre.jpg) · [Attendre Marcel au repli](docs/attente-marcel.jpg) · [Parcours mesuré de Bayeux](docs/liaison-0.34.0.csv) · [Reproduire les essais](#reproduire-les-agents-de-liaison)

## Perdre la trace

![Un garde lève le bras dans la lumière du matin](docs/ordre-patrouille.jpg)

Dans **Le clocher muet**, courez sur la route jusqu’à voir **Repéré**. Décalez-vous à droite derrière le camion. Quand **Ratissage** apparaît, accroupissez-vous et reculez à l’abri. La barre indique le temps de recherche restant. Si vous sortez trop tôt, les gardes peuvent vous repérer de nouveau.

Le dernier garde à vous avoir vu donne le signal. Un compagnon se décale du côté où vous vous dirigiez, un autre surveille le poste. Ils partent du dernier point observé. Un bruit proche peut ensuite les détourner. Les croisillons métalliques de Normandie obligent le joueur et ses poursuivants à contourner le barrage.

[Voir la route au moment du contact](docs/alerte-route.jpg) · [Suivre les positions des gardes](docs/ratissage-0.33.0.csv) · [Reproduire les deux prises](#reproduire-perdre-la-trace)

## À couvert

![Course sur la route du clocher](docs/course-normandie.jpg)

Dans **Le clocher muet**, touchez **Courir** ou maintenez **L3** à la manette, puis avancez vers le camion. Quand vous prenez de la vitesse, le personnage abaisse le fusil en travers du torse. Au freinage, la crosse remonte légèrement avant de se stabiliser. Devant le capot, le personnage ramène le fusil contre lui. Faites un pas vers la gauche pour reprendre la vue sur la route.

La course dépend du déplacement réel. Pousser le stick contre un mur ne suffit pas à la maintenir. En levant la lunette avec **LT** ou **Visée**, le fusil revient dans l’axe. Le tir reste immédiat avec la détente directe. L’animation ne change ni le rayon de tir, ni les obstacles, ni la portée des bruits de pas.

[Comparer les 30 vues de contrôle](docs/course-0.32.0.csv) ou [reproduire les films et le comparateur](#reproduire-à-couvert).

## Le vent des cinq fronts

![Survol de la route du clocher en Normandie](docs/ciel-normandie.jpg)

Au départ du **Clocher muet**, regardez la lumière traverser la route, entre les poteaux et le camion. Dans les **Vosges**, une éclaircie découvre la lisière. Chaque région possède sa propre direction de vent, sa hauteur de nuages et son éclairage. Les nuages passent devant le soleil et assombrissent le terrain. Les reflets du fusil, du camion et des vitres suivent l’orientation du panorama.

La pause et la carte suspendent le vent. Relancer une mission remet les nuages à leur position de départ. Le mode **Éco** conserve le ciel et désactive le déplacement des nuages et leur ombre sur le sol. Cette variation de lumière est visuelle. Elle ne modifie pas la détection par les patrouilles.

[Consulter les 50 mesures du rendu](docs/atmosphere-0.31.0.csv) ou [reproduire les prises et le comparateur hors ligne](#reproduire-les-ciels-de-la-0310).

## Les cinq vallées

![Un survol de la Normandie depuis la route](docs/vallees-normandie.jpg)

À courte distance, la grille du terrain garde un sommet tous les trois mètres. Plus loin, le relief rejoint progressivement une grille de six mètres. Quand vous levez la lunette, la zone détaillée s’étend avec le grossissement. Les personnages et les accessoires utilisent des silhouettes simplifiées pour les ombres. La géométrie visible de leurs vêtements, sangles et cadrans reste disponible pour les gros plans.

Sur [50 vues comparées](docs/terrain-0.30.0.csv) avec la 0.29.0, Godot soumet **11,56 % de primitives en moins** au total. La baisse atteint 13,05 % en qualité normale et 8,56 % en mode Éco. Les 50 vues utilisent les mêmes positions, orientations et champs de vision sur ordinateur. Le débit d’images et l’autonomie doivent encore être mesurés sur téléphone.

## La détente progressive

Dans **Commandes → Détente à la lunette**, choisissez **Fine 50 %** pour diviser la vitesse de visée par deux ou **Fine 25 %** pour la diviser par quatre. La lunette garde son grossissement. Les arcs verts autour du réticule indiquent quand le ralentissement agit. Le réglage **Directe** reste actif par défaut, y compris lors de la reprise d’une ancienne sauvegarde.

![Normandie, gâchette à mi-course](docs/detente-manette.jpg)

- **Manette** — Maintenez LT. À partir de 23 % de la course de RT, le stick droit permet un réglage fin. Poussez RT jusqu’à 82 % pour tirer ou relâchez pour renoncer. Ramenez RT sous 14 % avant un nouveau tir. Sur une manette à gâchette numérique, la pression passe directement au tir.
- **Tactile** — Ouvrez la lunette, maintenez **Tir** et faites glisser le pouce pour ajuster. Relevez-le pour tirer. Pour annuler, descendez jusqu’à ce que le bouton devienne orange, puis relevez le doigt. Avec **Visée** en mode **Maintien**, gardez le doigt sur **Visée** jusqu’au départ du coup.
- **Sans lunette**, le tir reste immédiat. La souris conserve sa commande habituelle. Le réglage fin agit uniquement sur la vitesse de rotation de la caméra.

[Consulter les 300 mesures de rotation](docs/detente-0.29.0.csv). À ×10, avec les sensibilités par défaut et le stick incliné à 60 % pendant une seconde, la rotation horizontale passe de 3,31° à 1,65° ou 0,83°.

## Le souffle et la pierre

![Dans les Ardennes, le repère orangé indique que le souffle touche à sa fin](docs/pouls.jpg)

Visez avec **LT** et maintenez **LB** à la manette. Sur écran tactile, utilisez **Visée** puis **Souffle**. La première pulsation fait apparaître le rythme cardiaque simulé sous la lunette. Le point qui suit la réserve de souffle bat en même temps. Le rythme accélère à mesure que la réserve diminue et en cas de blessure. Quand la jauge passe à l’orange, relâchez **LB** ou touchez à nouveau **Souffle** pour récupérer.

À l’oreille, les cordes de « Suspens » prennent le dessus sur la mélodie régionale. Après une retenue prolongée, on entend le personnage reprendre son souffle. Une fois le coup parti, les façades proches peuvent renvoyer le son de part et d’autre de la route. Tournez la tête pour situer ces retours au casque. Ces indices ne modifient ni la trajectoire du tir ni l’alerte des gardes.

## Du ciel à la route

![Les parachutistes arrivent au-dessus du clocher normand](docs/parachutistes.jpg)

Au début de la première mission, suivez le transport qui passe derrière les voiles. La caméra retrouve le guetteur puis rejoint le point de départ du joueur sur la route. Dans le Var, le moulin passe au premier plan et les parachutistes apparaissent au-delà des pales. Les personnages sous voile appartiennent à la cinématique. La caisse orange des missions de ravitaillement reste un objectif à récupérer en jeu.

Les trois autres fronts s’ouvrent sur un impact. Dans les Vosges, les oiseaux traversent le panache. Dans les Ardennes, la lumière porte jusqu’à la barrière et la neige se soulève sur le bas-côté. En Rhénanie, les projections montent près des cheminées. Le bruit de l’explosion et le mouvement de la caméra suivent la lumière avec un retard lié à la distance.

Le mode Éco réduit le nombre de parachutes de douze à six, limite la fumée à 26 particules et coupe la lumière mobile de l’impact. La durée de l’introduction reste de huit secondes. Pour passer au jeu, touchez l’écran ou utilisez **A** à la manette ou **Espace** au clavier.

## Liaison air-sol

![Les avions au-dessus du clocher de Normandie](docs/liaison.jpg)

Pendant le passage des deux avions, gardez le même appareil près du centre de la lunette pendant une demi-seconde. La barre dorée indique la progression. Si l’avion disparaît derrière une maison ou sort du centre de la lunette, reprenez le suivi. À la manette, commencez en vue libre avec le stick droit. Attendez que l’avion s’éloigne et ralentisse à l’écran, puis maintenez **LT**. Aucun tir ni déclenchement photo n’est nécessaire.

Au signal radio, touchez **Carte** ou appuyez sur **↑** de la croix directionnelle. La carte indique la position des gardes du poste au moment du message. Chaque éventail représente leur orientation approximative. Les gardes continuent de se déplacer une fois la carte fermée. Au bout de **40 secondes de jeu**, les annotations s’effacent. Vous pouvez remplacer le dernier message en suivant un autre survol. Si vous avez déjà placé un repère personnel, la carte conserve sa vue d’ensemble.

![Trois positions relevées au poste D4, zoom ×4](docs/releve.jpg)

Chaque mission propose un relevé facultatif, enregistré au retour. Dans les missions **10, 13, 15, 19, 22, 23, 24 et 25**, faites un relevé au premier poste avant de le quitter, puis attendez un nouveau survol au second. Le passage concerne le poste de l’objectif actif à l’arrivée des avions. Les deux observations peuvent être espacées de plus de 40 secondes. Consultez le décompte en pause et le bilan dans la campagne. Les 25 relevés se cumulent indépendamment des 50 distinctions et des 25 clichés.

## Le signal

![L’officier donne l’alerte, vue du joueur au départ de la première mission](docs/temoin.jpg)

En Normandie, écoutez les deux notes de sifflet après le passage des avions. Même quand le grondement couvre un tir, un garde peut découvrir son camarade au sol. Il lève le bras et s’approche. Surveillez aussi l’homme à l’arrière du poste. S’il entend le signal, il avance de quelques mètres et couvre les environs.

**Garde à terre** signale cette découverte. Le joueur peut encore rester caché. **Repéré** indique qu’un garde l’a identifié.

![Le même geste vu de la route, caméra de démonstration](docs/signal.jpg)

## À travers le verre

![Suivi à la lunette en Normandie, vue du joueur](docs/oculaire.jpg)

Pendant le survol en Normandie, levez le fusil et suivez le deuxième appareil. Passez de ×6 à ×10 avec la touche Y ou le bouton de zoom. Le bord de la lunette prend la lumière du secteur. Un mouvement rapide déplace l’ombre sur le verre. Retenir son souffle réduit son oscillation. Les fils du réticule restent alignés sur le centre de la caméra.

![Éjection après un impact sur le pare-brise du camion](docs/poignet.jpg)

En vue libre, le poignet tourne avec le levier. Le fusil réagit à la butée de la culasse et se soulève après chaque insertion. Une cartouche engagée reste acquise en cas de pause.

## Les cinq vallées

![Le clocher de Normandie et les collines du bocage depuis la route](docs/vallee.jpg)

En quittant la route, regardez le déplacement des arbres devant les collines. Trois lignes de relief se décalent à des vitesses différentes. En Normandie, la lumière traverse les bosquets au ras du sol. Les falaises claires de Provence contrastent avec les crêtes boisées des Vosges. La neige recouvre les hauteurs des Ardennes et la lumière de Rhénanie découpe les cheminées du complexe industriel.

À la lunette, la brume s’atténue. En mode Éco, elle reste immobile et la forêt est moins dense. Les lointains donnent de la profondeur aux cinq secteurs sans déplacer leurs routes ni leurs objectifs.

![Vue de contrôle en hauteur du village des Ardennes et de la forêt](docs/hauteurs.jpg)

## Suivre la formation

![Les deux avions passent dans les Ardennes au-dessus du village](docs/sillage.jpg)

Au départ de **Sur le fil** dans les Ardennes, levez légèrement les yeux au-dessus du clocher. Les deux avions débouchent à droite de la route. En qualité normale, les filets blancs à l’extrémité de leurs ailes s’incurvent quand ils virent. Le vent les décale et ils se dissipent en moins d’une seconde. La condensation est plus discrète en Provence. Les explosions lointaines couvrent brièvement le bruit du tir quand le témoin turquoise apparaît.

Pour distinguer les marquages, essayez **Le clocher muet** en Normandie. Décalez-vous vers la droite pour dégager la vue sur le ciel. Suivez le second avion, passez à la lunette ×6 puis appuyez sur Y ou sur **Zoom** pour passer au ×10. Vous pouvez suivre l’appareil sans tirer. Il ne fait pas partie des objectifs.

![Un appareil suivi depuis la route à travers la lunette](docs/aile.jpg)

Le jeu choisit le modèle de chaque avion d’après sa taille apparente. Quand vous le suivez à la lunette, les montants de la verrière et les échappements redeviennent visibles. La paire d’avions en fin de mission conserve en permanence son modèle détaillé. Le mode Éco retire la condensation et garde les modèles légers plus longtemps.

## Préparer une approche

![Carte dépliée dans les Ardennes avec le tracé du détour et le quadrillage](docs/carte.jpg)

En mission, touchez **Carte** dans le panneau en haut à gauche ou appuyez sur **Haut** à la manette. La partie se met en pause. La flèche blanche donne votre orientation, le losange doré désigne l’objectif en cours et le carré à trois traits indique la réserve de munitions. Le nord est en haut. Chaque case mesure 65 m de côté.

Dans *Lisière noire*, mission 11 des Vosges, essayez de passer à droite du camion. Centrez la carte sur vous, zoomez deux fois et posez un repère à 12 m à l’est et 32 m au nord du départ. À la reprise, suivez la flèche turquoise au bas de l’écran. Elle pointe vers le prochain virage. La distance correspond au chemin restant sur le plan. La valeur indiquée près du curseur est la distance directe.

| Action | Manette | Écran tactile | Clavier et souris |
|---|---|---|---|
| Ouvrir en jeu ou en pause | Haut | Carte ou miniature | M |
| Déplacer le curseur | Stick gauche ou croix | Toucher ou glisser | Clic ou flèches |
| Agrandir et réduire | RB et LB | Écarter ou pincer à deux doigts, boutons + et − | Molette, + et − |
| Recentrer sur soi | Y | Centrer | Début |
| Poser ou déplacer | A | Poser un repère ou Déplacer | Entrée |
| Retirer | X | Retirer | Suppr |
| Revenir à l’écran précédent | B | Retour | M ou Échap |
| Reprendre la partie | Start | Reprendre | Espace |

Un seul repère par mission est conservé localement. Il disparaît à moins de 2,5 m du point choisi ou si vous le retirez. En visant à la lunette, le guidage se masque. Écartez-vous du chemin pour que le jeu adapte la direction. Le tracé reste indicatif. Il tient compte des volumes de collision fixes, sans prédire les mouvements des gardes ni les lignes de vue. Si vous pointez un bâtiment, le jeu cherche une case libre à proximité.

## Profiter du passage des avions

![Deux avions au-dessus de la Normandie et premier éclatement](docs/salve.jpg)

Dans les cinq régions, deux avions traversent le ciel sous le feu de la défense antiaérienne. L’éclair vient avant le bruit. **Attendez le témoin turquoise « Tir assourdi »** en haut à droite. Sa barre indique le temps restant. La seconde détonation peut prolonger cet intervalle.

Dans *Sur le fil*, mission 16 des Ardennes, repérez la radio dans la neige, passez à la lunette et essayez de détruire le poste pendant le grondement. Le rayon dans lequel les gardes réagissent au départ du coup passe de 98 à 33 m. Un guetteur proche peut toujours entendre le tir. La vue, les soupçons en cours et les contacts déjà établis restent actifs.

![À la lunette, juste avant le tir dans les Ardennes](docs/assourdi.jpg)

## Retour de mission

![Survol du bocage normand après la première extraction](docs/survol.jpg)

Le point de repli atteint, le jeu enregistre la victoire avant de faire décoller la caméra. Deux avions passent au-dessus du secteur que vous venez de quitter. Un message du réseau raconte les conséquences de l’opération. Les 25 messages sont différents. Les cinq régions partagent deux plans de vol orientés en fonction du lieu de l’extraction. Quand un agent est raccompagné, le signal au sol remplace le premier plan si le terrain le permet. Les moteurs suivent les appareils en 3D.

**Passer** conduit au rapport. **Revoir** relance les 6,75 secondes de la séquence sans toucher au chronomètre ni aux distinctions. Avec **Album**, consultez vos photos avant de repartir. **Déployer** lance la prochaine mission inachevée, même si elle se trouve dans une autre région. Si les 25 sont terminées, vous pouvez rejouer la dernière opération ou choisir une autre mission dans la campagne.

![Rapport après la première mission, avant le départ pour la deuxième](docs/rapport.jpg)

## Album de reconnaissance

![Le garde quitte sa ronde en Normandie, le cadre doré indique que la photo est possible](docs/declic.jpg)

Dans **Le clocher muet**, attirez un garde du premier poste avec un galet. Suivez-le à la lunette pendant qu’il inspecte le bruit. Quand les quatre coins dorés apparaissent, touchez **Photo**, appuyez sur **A** à la manette ou sur **P** au clavier. L’obturateur ne consomme aucune cartouche. Le bruitage est réservé au joueur.

Chaque mission offre un cliché facultatif. En Provence, dans *Sous les oliviers*, il faut cadrer la caisse pendant les 5,2 secondes de descente. Dans les Vosges, photographiez la sacoche de *Un nom sur la liste* avant de la ramasser. D’autres sujets exigent de suivre une ronde, de trouver un récepteur allié, de cadrer une radio intacte ou d’observer un guetteur avant le premier contact.

Ouvrez **Album** en pause ou dans la sélection de mission pour lire l’indice. Les flèches du haut changent de région. Les vignettes du bas sélectionnent une mission. Sur manette, utilisez haut et bas pour les régions, gauche et droite pour les missions. B referme l’album. Le choix de la mission en cours reste inchangé.

![Le tirage de la première mission dans l’album de reconnaissance](docs/album.jpg)

Le premier cliché valide de chaque mission révèle une note du réseau. Il est conservé même en cas d’échec de l’opération. Les 25 photos sont indépendantes des 50 distinctions et des records. Le jeu recadre sa propre image 3D et enregistre un JPEG monochrome de 480 × 360 dans son stockage privé. La progression reste locale. Supprimer les données de l’application efface aussi l’album.

## Le galet et la sentinelle

![Mission 01, estimation du point de chute avant de lancer le galet](docs/galet.jpg)

En mission 01, avancez le long de la route du clocher. Passez en position basse avant de dépasser le camion. En vue libre, **maintenez Galet et faites glisser le doigt** pour choisir un point dans l’herbe à droite de la route. Relâchez pour lancer. Sur manette, maintenez **RB**, ajustez avec le stick droit et relâchez RB. Au clavier, utilisez **G** et la souris. Une pause annule le geste avant le lancer.

Chaque déploiement donne trois galets. Les points blancs montrent la trajectoire. Un cercle doré indique un obstacle sur le parcours. Le galet ne blesse personne et ne compte pas comme un tir. Un bruit peut attirer un garde tandis qu’un autre surveille depuis son poste. Le message **Diversion** s’affiche pendant leur réaction. Un garde qui vous voit peut toujours donner l’alerte.

![Le garde se détourne de sa ronde et inspecte le sol](docs/inspection.jpg)

## Le geste du tireur

![En Normandie, vue depuis la route du clocher](docs/fusil.jpg)

En mission 01, accroupissez-vous au départ et tirez sans viser à la lunette. À l’ouverture de la culasse, le gant droit quitte la poignée, les doigts se referment sur le levier et la cartouche suivante apparaît dans le boîtier. En tournant la tête, vous pouvez suivre la douille qui pivote et retombe. La fumée reste au point de départ du tir. Après deux tirs, rechargez pour voir le pouce et l’index accompagner chaque cartouche.

![La douille quitte le boîtier pendant le réarmement](docs/douille.jpg)

Sur le tube de la lunette, la gravure reste solidaire du métal tandis que le reflet du ciel change quand on se déplace d’un front à l’autre. Le verre utilise le panorama de la carte et l’orientation du fusil. Les objets proches ne figurent pas dans ce reflet. Les deux niveaux de détail permettent de changer de qualité en cours de geste. Les [mesures sur les cinq fronts](docs/rendu-0.16.0.csv) donnent le coût du rendu en vue libre, à la lunette, en mode Éco et en cinématique.

Par rapport à la 0.15.0, le rendu du fusil en vue libre économise douze appels de dessin par vue sur les cinq cartes. En qualité normale, le nombre de primitives de la scène augmente de 6,9 % au total. En mode Éco, il baisse de 6,5 %. Ces mesures sur ordinateur ne donnent pas la cadence réelle sur Android.

## Une fenêtre dans les Ardennes

![Mission 16. Le poste radio se trouve à droite de la maison éclairée](docs/maison.jpg)

En mission 16, approchez du village par le sud. À l’étage de la maison aux volets gris, on aperçoit une lampe derrière les rideaux. En vous déplaçant, observez le décalage entre les montants, le tissu et la lampe. La mention **OBJ.** dans la lunette donne la distance jusqu’à l’objectif de mission. Sur écran tactile, une flèche accompagne le losange quand un bouton oblige à décaler le repère.

![À la lunette, la fissure s’arrête aux montants du carreau](docs/carreau.jpg)

Un tir sur le verre éteint la pièce dans les Ardennes et en Rhénanie. La fissure reste dans les limites du carreau. L’extinction persiste à distance et en mode Éco jusqu’au prochain déploiement. Le bruit peut alerter les gardes. Les fenêtres ne font pas partie des objectifs de mission.

Les cinq cartes comptent 144 bâtiments de ce type et 2 037 fenêtres. Chaque ouverture donne sur une pièce simulée en perspective. Les façades restent fermées. Deux niveaux de détail partagent les mêmes emplacements de fenêtres et la même géométrie de détection des impacts. Le mode Éco simplifie les reliefs et les reflets plus tôt.

## Le camion de ravitaillement

![Début de la mission 01, à droite de la route du clocher](docs/convoi.jpg)

En Normandie, le premier camion attend à droite de la route du clocher. Approchez-vous pour voir les tringles des rétroviseurs, les attaches de la bâche et les boulons des roues. Dans les Ardennes, de la neige se dépose sur le capot. Les modèles des cinq fronts partagent la même géométrie et prennent la teinte et les reflets de leur région.

![Fissures visibles à la lunette après un tir sur le pare-brise](docs/fissure.jpg)

À la lunette, un tir sur une vitre dessine des fissures autour de l’impact. Les joints arrêtent la trace. Une gerbe de verre et un bruit sec suivent le tir. La vitre reste en place et le tir alerte les gardes. Le camion est un élément de couverture fixe. Le toucher compte comme un tir manqué pour la précision.

Les [mesures des 258 roues](docs/roues-0.14.0.csv) couvrent les 43 camions. La hauteur et l’inclinaison sont calculées en quatre points du relief. Les essieux restent rigides. Pour chaque roue, la valeur indique l’écart vertical estimé en millimètres entre l’enveloppe du pneu et le terrain. Une valeur négative correspond à un léger enfoncement.

## Sur les traces de la patrouille

![Mission 17 dans les Ardennes avec les commandes tactiles](docs/patrouille.jpg)

Dans *La patrouille perdue*, observez les gardes à la lunette ×6 puis ×10. Une botte reste posée sur le terrain pendant que l’autre passe devant. Les genoux fléchissent, le bassin accompagne le pas et le soldat fait plusieurs petits pas pour changer de direction. Le bruit vient du pied qui se pose. Les ombres au sol suivent la marche, même en mode Éco.

![Marche de profil comparée dans les versions 0.12.0 et 0.13.0](docs/appuis.jpg)

Les deux pieds suivent la pente de chaque triangle du terrain. Sur les [30 trajets de référence](docs/appuis-0.13.0.csv), les coordonnées horizontales du pied d’appui restent fixes à la précision mesurée. Lors d’une chute, le personnage part de sa pose actuelle, plie les genoux, lâche son arme et retombe sur le sol. L’animation dure 0,94 seconde. Elle peut traverser de petits obstacles. Le volume utilisé pour le tir reste simplifié.

## Le poste radio

![Plan rapproché du poste radio dans les Ardennes](docs/poste.jpg)

Dans *Sur le fil*, la mission 16, la caméra s’approche du cadran au deuxième plan. Le câble, le haut-parleur et les deux boutons de réglage sont aussi visibles à la lunette. Le poste d’écoute allié se reconnaît à sa bande jaune. Il faut s’en approcher pour écouter le message.

Lorsqu’un tir atteint un poste à détruire, la façade cède et une décharge éclaire le coffre. Des étincelles et des fragments retombent autour de l’appareil. La fumée se dissipe et le châssis endommagé reste visible jusqu’à la prochaine sortie. Le son de court-circuit vient du poste. La pause interrompt le son et les effets.

Le modèle de proximité comporte 5 080 triangles. Le modèle éloigné en conserve 348. En mode Éco, la décharge utilise 23 étincelles, 5 fragments et 10 volutes, sans éclairage ponctuel supplémentaire. Les [16 mesures à la lunette](docs/poste-0.12.0.csv) comparent le coût avant et après le tir avec les deux réglages graphiques.

## Matières et impacts

![Éclats au contact d’une caisse en Normandie](docs/bois.jpg)

Les caisses des 25 postes ont des planches, des sangles, des fermoirs et un marquage au pochoir. Dans les Ardennes, la neige couvre aussi les couvercles et forme des congères sur les bas-côtés. Les lampes éclairent les abords du premier poste en qualité normale.

Un tir dans le décor laisse une trace orientée sur la surface. Le bois produit des échardes, le métal des étincelles, la pierre une poussière claire, la terre des mottes, la neige des flocons et le verre des éclats. Six sons courts sont spatialisés au point d’impact. Le jeu indique brièvement la matière rencontrée et garde les 24 dernières traces jusqu’au redéploiement.

Le test de surface porte sur le terrain, les principales pièces rectangulaires fixes, la neige des Ardennes, les triangles des camions et les menuiseries des maisons. Les petits accessoires, les arbres et les cylindres ne sont pas tous couverts. Ces effets sont visuels et sonores. Les collisions de déplacement et les règles de réussite des 25 missions restent inchangées.

## À la lunette

![Le poste d’observation en Provence](docs/officier.jpg)

Les quinze soldats de chaque front disposent d’un squelette à treize articulations. En patrouille, ils balayent le terrain du regard et portent le fusil en travers du buste. Une sentinelle intriguée relève son arme. Quand elle a identifié le joueur, elle épaule et cesse de tourner la tête. Le recul et l’éclair à la bouche du canon signalent le tir. Le son part de la position de l’arme. La perception reste calculée à partir du corps et de la ligne de vue.

L’officier porte une casquette à visière, les gardes un casque à rebord. Les maillages de près conservent les traits du visage, les sangles, les poches et les plis des manches. Le matériau de l’uniforme suit les mouvements. Le modèle lointain simplifie les courbes et les accessoires. Le basculement tient compte du zoom et du cadrage. Les deux niveaux utilisent le même squelette et gardent la pose en cours.

Les missions *Le clocher muet* et *Le chant des cigales* commencent par la recherche d’un observateur. Leur deuxième plan montre maintenant le personnage de près. Pour vérifier l’animation en partie, ouvrez la mission 09 et observez le poste au bout de la route.

## Rendu sur les cinq fronts

![Approche de la radio dans les Ardennes](docs/hiver.jpg)

Le moteur regroupe les grandes séries d’objets par cellules. Les herbes et bâtiments hors champ peuvent ainsi être écartés du rendu. Les [relevés 0.9.0](docs/rendu-0.9.0.csv) montrent l’effet de cette première optimisation.

Les [20 relevés de la 0.10.0](docs/rendu-0.10.0.csv) comparent les ressources des APK 0.9.0 et 0.10.0, chargées dans Godot sur ordinateur. Les appels de dessin diminuent de 11,4 % sur l’ensemble des vues. La quantité de géométrie augmente de 9,0 % au total et de 30,2 % en vue ×10. Le coût sur GPU mobile reste à mesurer.

Les [20 cadrages de la 0.11.0](docs/rendu-0.11.0.csv) montrent le coût des ajouts par rapport à la 0.10.0. Sur l’ensemble des images, les appels de dessin augmentent de 4,2 % et le nombre de primitives de 6,0 %. Ces relevés portent sur les vues de référence, hors tirs.

Les [20 mesures de la 0.12.0](docs/rendu-0.12.0.csv) montrent une hausse de 0,3 % des appels de dessin et de 1,6 % des primitives par rapport à la 0.11.0. À la lunette ×10, la géométrie augmente de 5,8 %. La vue libre conserve le même nombre d’appels de dessin.

Les [20 cadrages de la 0.13.0](docs/rendu-0.13.0.csv) ajoutent sept appels de dessin au total, dont cinq pour les cinq vues à la lunette ×10. Le nombre de primitives augmente de 0,13 %. Les résultats des deux vitesses de marche figurent dans le [journal de production](JOURNAL.md).

Sur les [20 vues de la 0.14.0](docs/rendu-0.14.0.csv), le total passe de 4 737 à 4 615 appels de dessin et de 3 797 656 à 3 702 020 primitives. La scène initiale en Normandie contient cependant davantage de géométrie. Les camions ont trois niveaux de détail et une silhouette simplifiée pour calculer les ombres.

Les [20 mesures de la 0.15.0](docs/rendu-0.15.0.csv) couvrent la vue libre, la lunette ×10, le mode Éco et l’introduction de chaque région. Le nombre de primitives baisse de 6,5 % sur l’ensemble, avec 10 appels de dessin supplémentaires. Ce sont des compteurs de rendu sous Godot sur ordinateur. La fluidité sur téléphone reste à mesurer.

## Régler le jeu sur son téléphone

Touchez **Commandes** dans la sélection de mission ou en pause. Sur manette, appuyez sur **X** dans la sélection ou **RB** en pause. Sur ordinateur, utilisez **K**. La croix directionnelle ou les flèches permettent de choisir une ligne et de modifier sa valeur. Revenez avec B ou Échap. Les changements sont enregistrés localement.

![Réglages et test des sticks et des gâchettes](docs/detente-reglages.jpg)

- Si la caméra dérive au repos, augmentez la zone morte. Les deux disques et les jauges LT et RT permettent de vérifier la réponse de la manette. Les vibrations sont facultatives.
- Réglez séparément la vitesse générale et la sensibilité à la lunette. Le jeu réduit la vitesse de rotation selon le grossissement. L’inversion verticale concerne la caméra.
- Sur écran tactile, choisissez une des trois tailles et la disposition droitier ou gaucher. Posez un pouce du côté du déplacement et glissez avec l’autre pour regarder. Le bouton **Visée** reconnaît aussi les glissements. En mode **Maintien**, relâchez-le pour quitter la lunette.
- Si la manette active se déconnecte en jeu, la partie se met en pause. Sur Android, les commandes tactiles réapparaissent si aucune autre manette n’est connectée. Relâchez RT avant de tirer à la reprise.

![Survol du clocher en Normandie](docs/clocher.jpg)

## Avant le premier tir

Chaque opération commence par une séquence de huit secondes rendue dans le secteur de jeu. Le premier plan présente le front. Le deuxième montre le premier objectif et affiche la consigne. La caméra rejoint ensuite les yeux du joueur et le fusil monte à l’épaule. Touchez l’écran ou appuyez sur A ou Espace pour passer la scène. Les gardes et le chronomètre démarrent à la prise de contrôle, y compris pendant les missions de largage.

![Largage au-dessus du vignoble en Provence](docs/largage.jpg)

## Carnet des opérations

Les 25 missions restent accessibles dans l’ordre de votre choix. La campagne propose 50 distinctions et un meilleur temps par mission. Terminez sans blessure pour la première distinction. Le défi affiché dans le menu donne la seconde. Vous pouvez les gagner sur deux parties distinctes. La sauvegarde garde les victoires des versions précédentes sans leur attribuer de temps fictif.

| Objectif | Condition |
| --- | --- |
| Largage | Approchez de la caisse après l’atterrissage pour porter votre réserve à 35 cartouches. |
| Écoute | Restez près du récepteur à bande jaune, sans obstacle pendant 3,4 secondes. |
| Repli discret | Restez au point de repli 4 secondes sans « Soupçon » ni « Repéré ». |

Pour générer le carnet consultable hors connexion, exécutez `python3 tools/handbook.py` à la racine du dépôt puis ouvrez `build/Carnet.html` dans un navigateur. Il présente les objectifs et les défis sans lire les sauvegardes. Dans la rubrique « Liaison air-sol en trois images », les captures de la mission 01 montrent comment obtenir et lire un relevé.

Le carnet comprend une aide aux commandes Android. Pour illustrer chaque région avec une vue de jeu, placer les cinq images 1280 × 720 dans un dossier sous les noms `Normandie.png`, `Provence.png`, `Vosges.png`, `Ardennes.png` et `Rhenanie.png`. Avec Pillow et Node.js, exécuter les commandes suivantes.

```sh
python3 tools/handbook.py build/Carnet.html --fronts build/vues
node tools/check_handbook.cjs build/Carnet.html --fronts
```


![Recherche en Normandie](docs/recherche.jpg)

## Infiltration

La flèche près du réticule indique la direction de la patrouille la plus menaçante. **Soupçon** signale une détection en cours. **Repéré** indique qu’au moins un garde vous voit et vous a identifié. **Recherche** signifie que les gardes enquêtent sur un bruit ou sur une position signalée. La jauge de recherche diminue avec le temps.

Quand un garde est tombé, une sentinelle disponible du même poste peut le remarquer à 18 m ou moins. Il faut une vue dégagée et, au-delà de 1,8 m, regarder dans sa direction. Le sifflet alerte un équipier dans un rayon de 27 m, réduit à 14 m en cas d’obstacle. L’équipier reçoit la position de celui qui siffle. La réaction dure huit secondes si rien ne l’interrompt. Chaque découverte ne déclenche qu’un seul signal.

Marcher accroupi diminue la portée du bruit et de la détection visuelle. Un garde peut avertir ses voisins. Chacun doit voir le joueur avant de tirer. Les bâtiments et les véhicules peuvent couper la ligne de vue. Les haies décoratives ne masquent pas le joueur aux yeux des patrouilles.

Le bruit d’un galet porte jusqu’à 17 m au sol et 21 m contre un obstacle. Une ligne d’écoute obstruée réduit ces distances à 46 %. Parmi les gardes disponibles, un premier se rapproche de la chute et un second du même poste peut rester en observation. Les deux attendent douze secondes avant de répondre à un autre galet. Un garde qui enquête déjà sur une alerte ne se laisse pas détourner. Après un contact visuel confirmé, les bruits ordinaires ne remplacent pas la position signalée pendant trois secondes.

## Maniement

![Éjection après le tir dans les Ardennes](docs/culasse.jpg)

La main droite accompagne le mouvement de la culasse. La recharge prend 1,99 seconde pour une cartouche et 4,71 secondes pour cinq. Chaque cartouche insérée passe de la réserve au magasin, avec son propre son. Une demande de recharge pendant le recul est mémorisée jusqu’à la fin du cycle. La visée et le tir redeviennent disponibles à la fermeture.

![Passerelle et cheminées de Rhénanie](docs/rhenanie.jpg)

Les cinq régions ont chacune un éclairage, un relief, une végétation et des abords de route spécifiques. Les ombres de contact au sol restent visibles en mode Éco.

![Vue du joueur dans les Ardennes](docs/ardennes.jpg)

## Première sortie

Choisissez une région puis une mission et touchez **Déployer**. Les 25 opérations sont accessibles dès le départ. La progression et les réglages sont conservés sur l’appareil.

Dans *Le clocher muet*, repérez l’observateur au centre de la route. Utilisez la lunette, immobilisez votre souffle quelques instants et attendez que le réticule se stabilise. Après le tir, cherchez le losange du point de repli. La carte en pause indique votre position, les bâtiments et le prochain objectif.

Les missions d’observation demandent de garder le poste dans le champ de la lunette pendant 1,3 seconde. Les sacoches se ramassent automatiquement à proximité. Les postes radio sont les boîtiers munis d’une antenne. Un retour au point de départ restaure la réserve lorsqu’elle passe sous cinq cartouches.

| Front | Missions | Repère |
| --- | --- | --- |
| Normandie | 01–05 | Clocher et routes du bocage |
| Provence | 06–10 | Moulins et villages du sud |
| Vosges | 11–15 | Scieries et sapinières |
| Ardennes | 16–20 | Postes fortifiés sous la neige |
| Rhénanie | 21–25 | Secteurs industriels |

Les cinq cartes sont séparées. Chaque secteur mesure 390 m de côté et contient cinq sites reliés par des chemins. Le joueur peut s’en écarter. Les cartes réutilisent des bâtiments et des schémas de mission.

## Commandes

Associez la manette Bluetooth à Android avant de lancer le jeu. La croix directionnelle sélectionne les missions et les régions. A valide ou passe une séquence. En sélection, Y coupe la musique, LB change le mode Éco et RB la sensibilité.

| Action | Manette | Écran tactile | Ordinateur |
| --- | --- | --- | --- |
| Marcher et regarder | Sticks gauche et droit | Deux glissements indépendants | ZQSD ou WASD et souris |
| Se pencher ou se redresser | Croix ← ou → | Silhouettes près du joystick | Flèches ← ou → |
| Viser et tirer | Maintenir LT puis appuyer sur RT | Visée puis Tir | Clic droit puis gauche |
| Photographier à la lunette | A | Photo | P |
| Album en pause, en sélection ou au rapport | Select / Back | Album | P |
| Réglage progressif de ×6 à ×10 | R3 maintenu et stick droit vertical | Glisser sur Zoom | — |
| Changement rapide | Y | Toucher Zoom | F |
| Lancer un galet hors lunette | Maintenir RB et relâcher | Maintenir Galet, glisser et relâcher | Maintenir G et relâcher |
| Retenir son souffle | Maintenir LB | Souffle | Maj |
| Lire le cap avec cinq cartouches, puis ranger | X puis X | Boussole puis Ranger | R puis R |
| Recharger puis fermer après la cartouche en cours | X puis X | Recharger puis Fermer | R puis R |
| S’accroupir | B | Bas | C |
| Courir | Maintenir L3 | Courir | Ctrl |
| Pause | Start | II | Échap |
| Carte tactique | Haut | Carte | M |
| Passer le survol | A, B ou Start | Passer | Entrée, Espace ou Échap |
| Revoir le survol depuis le rapport | Y | Revoir | R |
| Partir depuis le rapport | A | Déployer | Entrée |
| Revenir à la sélection depuis le rapport | B | Campagne ou Retour à la campagne | Échap |

Le mode Éco limite la cadence à 30 images par seconde, réduit la végétation et coupe les ombres dynamiques, les deux lumières locales de la route des Ardennes et les détails de relief du sol.

## Son et infiltration

Six parties de 48 secondes tournent ensemble à 80 pulsations par minute. Le thème « Veille » accompagne un motif différent par région. Le motif s’efface quand le combat commence et revient après la phrase de fin de mission. Les cordes de « Guet » montent avec le soupçon. Les percussions et les cuivres d’« Urgence » entrent au contact, puis reculent pendant la recherche. Les cordes graves d’« Affût » suivent les appuis audibles des gardes dans un rayon de 18 m et s’effacent au contact. La lunette baisse la musique et les ambiances de 3 dB. Le départ du coup les baisse de 7 dB supplémentaires pendant un peu plus d’une demi-seconde. Le bouton **Musique** dans le menu coupe les six pistes ainsi que la musique de fin et conserve les bruitages.

| Front | Partie régionale | Deux sources placées dans la carte |
| --- | --- | --- |
| Normandie | Estuaire | Cloche du village et pinsons |
| Provence | Lavande | Moulin et cigales |
| Vosges | Sapins | Scierie et corbeaux |
| Ardennes | Givre | Groupe électrogène et rafales de vent |
| Rhénanie | Acier | Presse et vapeur |

Chaque salve comprend deux éclatements espacés de 0,63 s. Le son direct arrive à 343 m/s et chaque écho part d’un point distinct sur le versant opposé. À moins de 132 m, la couverture dure 0,84 s en terrain dégagé. Un obstacle la réduit à 0,588 s. Seul le bruit du tir du joueur est concerné. Les avions et les éclats sont des éléments de décor et ne causent aucun dégât. Le mode Éco conserve les délais et désactive la lumière locale de la salve.

Les bruits de pas des gardes suivent leurs déplacements à moins de 38 m. Les tirs adverses sont spatialisés à la bouche du canon. Un obstacle solide atténue les pas, les tirs adverses, les détonations et les ambiances locales. La direction et la distance sont calculées à partir de la caméra. Le son réel sur Android dépend du pilote et des haut-parleurs ou du casque utilisés.

![Lunette en Normandie](docs/lunette.jpg)

## Lancement et contrôle

Installer Godot 4.7.2 Standard. Les textures, modèles de végétation précalculés, polices et sons nécessaires sont dans le dépôt. Le jeu fonctionne hors connexion.

```sh
godot --headless --import
godot --headless -- test 0
godot --headless --script tools/check_flights.gd -- check 0
godot --headless --script tools/check_routes.gd -- check 0
godot
```

Le contrôle de caméra dans `check_flights.gd` suit les trois plans des 25 missions à 60 Hz. Il vérifie les obstacles solides, la visibilité du sujet du deuxième plan, la pose de la caméra à la reprise du jeu et le passage direct depuis chaque plan. Les éléments décoratifs sans collision demandent un examen visuel.

Le test de perception couvre la détection, le bruit, la transmission des alertes, la perte de contact et le retour au poste. Le script `check_routes.gd` vérifie les déplacements de 50 gardes sur cinq cartes. Le test contrôle aussi la recharge, l’éjection, la transition de visée, la pause et le redémarrage. Il simule des boutons et gestes, vérifie les transitions d’objectifs et recherche des chemins sur une grille d’un mètre. Il place le personnage aux points de contrôle pour tester les actions. Il ne mesure ni les performances du GPU mobile ni la compatibilité des pilotes de manette.

### Vérifier une mise à jour sous Linux

Utiliser un dossier temporaire vide pour le test suivant. Le premier lancement crée une sauvegarde au format antérieur et modifie huit options en gardant la sensibilité générale à 65 %. Le deuxième lancement vérifie la campagne et les réglages après redémarrage.

```sh
save_test=$(mktemp -d)
XDG_DATA_HOME="$save_test" godot --headless --script tools/check_settings.gd -- write
XDG_DATA_HOME="$save_test" godot --headless --script tools/check_settings.gd -- read
```

### Export Android

Installer les modèles d’export Godot de même version, le SDK Android et un JDK pris en charge par Godot. Configurer les chemins du SDK, de Java et du certificat de test dans les paramètres de l’éditeur. Pour une version de développement locale, exécuter les commandes suivantes.

```sh
mkdir -p build
godot --headless --export-debug Android build/Ligne-de-brume.apk
adb install -r build/Ligne-de-brume.apk
```

Pour la distribution, utiliser un certificat de production distinct et garder ses secrets hors du dépôt. Le paquet fourni pour les essais utilise une clé de test. Les mises à jour directes nécessitent la même signature.

### Contrôler le paquet et comparer les versions

Pour un APK signé exporté en mode release, installer les Android Build Tools et placer `aapt`, `apksigner` et `zipalign` dans le PATH. La commande suivante vérifie la version du projet, les permissions, les ressources, les signatures et l’alignement ZIP et ELF. L’option `--previous` contrôle aussi la continuité du certificat et la progression du code Android.

```sh
python3 tools/check_apk.py build/0.49.0.apk --previous build/0.48.0.apk
godot --headless --script tools/check_diversion.gd -- exercise 0 touch
godot --headless --script tools/check_rig.gd -- exercise 0 touch
godot --headless --script tools/check_houses.gd -- exercise 0 touch
godot --headless --script tools/check_convoy.gd -- exercise 0 touch
godot --headless --script tools/check_detail.gd -- exercise 0 touch
godot --headless --script tools/check_gait.gd -- exercise 0 touch
godot --headless --script tools/check_routes.gd -- check 0
```

### Reproduire les feux du repli

Godot 4.7.2, Python avec NumPy, SciPy et Pillow, Node.js et FFmpeg permettent de contrôler les scènes et les films. Les outils Android servent au contrôle de l’APK. Les prises utilisent un affichage OpenGL sous Linux. L’enregistrement du feu de signalisation est un son original synthétisé par `python3 tools/beacon_sound.py`. Le fichier Ogg est déjà fourni.

Utiliser un APK signé de la 0.49.0 et extraire ses ressources sans modifier les chemins ni ignorer les fichiers cachés. Les pilotes de test restent extérieurs à l’application Android.

```sh
set -eu
out="$PWD/build/0.49.0"
pack="$PWD/build/0.49.0.zip"
mkdir -p "$out/finale" "$out/dry" "$out/signaux" "$out/es" "$out/rapports"
python3 - "$pack" <<'PYTHON'
from zipfile import ZipFile
import sys
with ZipFile('build/0.49.0.apk') as apk, ZipFile(sys.argv[1], 'w') as pack:
    for key in apk.namelist():
        if key.startswith('assets/') and not key.endswith('/'):
            pack.writestr(key[7:], apk.read(key))
PYTHON
python3 tools/check_apk.py build/0.49.0.apk --previous build/0.48.0.apk --pack "$pack"
for test in beacon epilogue flights courier coda barrage
do
  godot --headless --main-pack "$pack" --script "$PWD/tools/check_$test.gd" -- exercise 0 touch
done
CAPTURE_DIR="$out/rapports" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/check_return_ui.gd" -- exercise 0 touch
CAPTURE_DIR="$out/dry" godot --headless --main-pack "$pack" --script "$PWD/tools/handoff_run.gd" -- exercise 1 dry
CAPTURE_DIR="$out/finale" godot --write-movie "$out/finale/play.avi" --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/handoff_run.gd" -- exercise 1 trace > "$out/finale/run.log" 2>&1
cmp "$out/dry/mission.csv" "$out/finale/mission.csv"
python3 tools/cut_window.py "$out/finale" "$out/Bayeux.mp4" --full-escort
python3 tools/check_signal_films.py mission "$out/finale" "$out/Bayeux.mp4"
python3 tools/escort_mobile.py "$out/finale" "$out"
python3 tools/escort_report.py "$out/finale" "$out/Bayeux.html" "$out/Bayeux-mobile.mp4"
node tools/check_escort_report.cjs "$out/Bayeux.html" "$out/Bayeux-mobile.mp4"
```

Le parcours de Bayeux commence au déploiement. Le pilote de test connaît les positions des objectifs et des gardes et commande les sticks, les gâchettes et les boutons. La caméra de jeu reste pilotée par les commandes. La prise suivante isole les cinq fins d’escorte. Elle place le joueur et l’agent au repli, vérifie que le jeu les accepte puis enregistre les plans en temps réel simulé. Pour le comparatif, il faut un pilote compatible OpenGL ES 3.0. Sous Mesa, la variable `MESA_GLES_VERSION_OVERRIDE=3.0` fixe la version utilisée pour ce test.

```sh
CAPTURE_DIR="$out/signaux" godot --write-movie "$out/signaux/play.avi" --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/signal_proof.gd" -- exercise 1 touch signals trace
python3 tools/cut_window.py "$out/signaux" "$out/Signaux.mp4" --signals
python3 tools/check_signal_films.py signaux "$out/signaux" "$out/Signaux.mp4"
CAPTURE_DIR="$out/es" MESA_GLES_VERSION_OVERRIDE=3.0 godot --rendering-driver opengl3_es --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/signal_proof.gd" -- exercise 1 touch eco
python3 tools/signal_gallery.py "$out/signaux" "$out/es" "$out/Comparatif.html"
node tools/check_signal_gallery.cjs "$out/Comparatif.html"
```

Le mixage 5.1 des deux films est reconstruit hors ligne à partir des événements et positions des sources sonores du jeu. La stéréo en est dérivée. Le lecteur de Bayeux intègre la version mobile et douze chapitres. Il peut aussi présenter 48 arrêts sur image. Les deux lecteurs HTML sont autonomes après génération. Les commandes des versions antérieures ci-dessous correspondent aux sources de leur version.

### Filmer la dispersion et vérifier les deux angles

Le son est fourni. Pour le recréer, exécuter `python3 tools/webbing.py` puis réimporter avant l’export. Reprendre `out` et `pack` de l’extraction précédente. Les scripts externes simulent la manette et assistent le stick droit. La caméra extérieure intervient après la mise à jour de la perception et du son. Le jeu conserve la vue subjective.

```sh
mkdir -p "$out/film" "$out/reverse" "$out/postes"
for check in disperse sweep diversion impacts gait
do
  godot --headless --main-pack "$pack" --script "$PWD/tools/check_$check.gd" -- exercise 0 touch
done
godot --audio-driver Dummy --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/check_footfall.gd" -- exercise 0 touch
CAPTURE_DIR="$out/postes" MESA_GLES_VERSION_OVERRIDE=3.0 godot --rendering-driver opengl3_es --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/check_scatter.gd" -- exercise 0 touch
CAPTURE_DIR="$out/film" godot --write-movie "$out/film/play.avi" --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/disperse_take.gd" -- exercise 0 touch trace
CAPTURE_DIR="$out/reverse" godot --write-movie "$out/reverse/play.avi" --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/disperse_take.gd" -- exercise 0 touch trace cutaway
cmp "$out/film/dispersion.csv" "$out/reverse/dispersion.csv"
python3 tools/cut_window.py "$out/film" "$out/Dispersion-HD.mp4" --disperse
python3 tools/cut_window.py "$out/reverse" "$out/La-patrouille-HD.mp4" --disperse
python3 tools/check_disperse_film.py "$out" "$out"
```

Les films HD proposent deux pistes, stéréo et 5.1 reconstruit hors ligne depuis les événements du jeu. La copie mobile stéréo alterne entre les deux angles et comporte six chapitres avec légendes françaises facultatives. Pour le comparatif facultatif, extraire aussi les ressources de l’APK précédent dans `build/0.48.0.zip` en suivant la même méthode.

```sh
mkdir -p "$out/old"
CAPTURE_DIR="$out/old" godot --audio-driver Dummy --fixed-fps 24 --main-pack "$PWD/build/0.48.0.zip" --script "$PWD/tools/disperse_take.gd" -- exercise 0 touch proof baseline
python3 tools/dispersion.py "$out" "$out"
node tools/check_dispersion.cjs "$out/Le-poste.html" "$out/Dispersion.mp4"
```

### Vérifier la boussole et reproduire le film

Les maillages et bruitages sont déjà fournis. Pour les régénérer après modification, utiliser `godot --headless --script tools/forge.gd -- support`, puis `python3 tools/wrist_sound.py` et `godot --headless --import` avant l’export. Pour les vérifications suivantes, utiliser les variables `out` et `pack` de l’extraction précédente.

```sh
mkdir -p "$out/poignet" "$out/caps" "$out/tactile"
for check in wrist partial rig trigger magnifier
do
  godot --headless --main-pack "$pack" --script "$PWD/tools/check_$check.gd" -- exercise 0 touch
done
CAPTURE_DIR="$out/tactile" godot --main-pack "$pack" --audio-driver Dummy --fixed-fps 24 \
  --script "$PWD/tools/check_layout.gd" -- exercise 10 touch
CAPTURE_DIR="$out/caps" godot --main-pack "$pack" --audio-driver Dummy --fixed-fps 24 \
  --script "$PWD/tools/check_bearings.gd" -- exercise 0 touch
CAPTURE_DIR="$out/poignet" godot --main-pack "$pack" --fixed-fps 24 \
  --write-movie "$out/poignet/play.avi" --script "$PWD/tools/wrist_take.gd" -- exercise 0 touch trace
python3 tools/cut_window.py "$out/poignet" "$out/Boussole-HD.mp4" --wrist
python3 tools/check_wrist_film.py "$out/poignet" "$out"
python3 tools/bearings.py "$out/caps" "$out"
node tools/check_bearings.cjs "$out/Navigation.html" "$out/Boussole.mp4"
```

Le pilote du film simule les sticks, les gâchettes et le bouton X, avec cadrage assisté. Le film HD propose la stéréo et un mixage 5.1 reconstruit hors ligne. La copie mobile comporte six chapitres et des sous-titres français facultatifs. L’exercice hors ligne utilise les dix captures avec repère personnel et embarque la copie mobile. Les [relevés de référence](docs/boussole-0.48.0.csv) viennent de Mesa en OpenGL ES 3.0. Chaque vue possède un cap différent. Les écarts mesurent la distance en pixels entre la projection prédite et le centre des pixels orange.

### Reproduire la lumière des vallées

Les cinq ressources `art/relief/light_*.res` sont fournies. Les commandes suivantes servent uniquement à refaire le calcul après une modification des hauteurs, de la direction solaire, des arbres ou des volumes de collision. Le calcul hors ligne demande NumPy et SciPy. La première étape relève la géométrie des régions dans Godot. La seconde fait progresser la lumière dans des couches horizontales de 1,25 m en tenant compte des obstacles opaques et du feuillage partiellement transparent. La dernière compacte les valeurs dans des images R8 sans perte.

```sh
mkdir -p build/volumes
CAPTURE_DIR="$PWD/build/volumes" godot --headless --script tools/valley_inputs.gd
python3 tools/bake_valley.py build/volumes
CAPTURE_DIR="$PWD/build/volumes" godot --headless --script tools/pack_valley.gd
```

Pour vérifier le paquet signé, conserver les variables `out` et `pack` du début des essais. Extraire aussi les ressources de la 0.46.0 dans `build/0.46.0.zip` en suivant la même méthode. Les outils de visibilité et de profondeur demandent un contexte graphique. Le second place temporairement une mire opaque à 70 cm de la caméra. Le test mesure séparément l’écart de couleur dû aux particules, à la brume et à sa réduction en visée. Il vérifie que les effets restent derrière la mire.

```sh
mkdir -p "$out/avant" "$out/apres" "$out/film" "$out/mesure"
godot --main-pack "$pack" --audio-driver Dummy --fixed-fps 24 --script "$PWD/tools/check_valley.gd" -- exercise 0 touch
CAPTURE_DIR="$out/mesure" godot --main-pack "$pack" --audio-driver Dummy --fixed-fps 24 --script "$PWD/tools/check_valley_depth.gd" -- exercise 0 touch
CAPTURE_DIR="$out/avant" godot --main-pack "$PWD/build/0.46.0.zip" --audio-driver Dummy --fixed-fps 24 --script "$PWD/tools/profile_landscape.gd" -- exercise 0 touch
CAPTURE_DIR="$out/apres" godot --main-pack "$pack" --audio-driver Dummy --fixed-fps 24 --script "$PWD/tools/profile_landscape.gd" -- exercise 0 touch
python3 tools/landscape_report.py "$out/avant" "$out/apres" "$out/Rendu.csv" "$out/Comparatif.html" --valley
node tools/check_landscape_report.cjs "$out/Comparatif.html"
```

Le film parcourt les cinq points de départ en vue subjective. Un pilote de test extérieur à l’application connaît les objectifs et commande les sticks et les gâchettes. Il enregistre 120 images de jeu par région en sautant les introductions. Le mixage 5.1 et la stéréo sont construits hors ligne à partir des événements du jeu. Le montage mobile comprend cinq chapitres et des légendes françaises facultatives.

```sh
CAPTURE_DIR="$out/film" godot --main-pack "$pack" --fixed-fps 24 --write-movie "$out/film/play.avi" --script "$PWD/tools/valley_take.gd" -- exercise 0 touch trace
python3 tools/cut_window.py "$out/film" "$out/Lumiere-HD.mp4" --valley
python3 tools/check_valley_film.py "$out/film" "$out"
python3 tools/valley_player.py "$out/film" "$out"
node tools/check_valley_player.cjs "$out/Projection.html" "$out/La-lumiere-des-vallees.mp4"
```

Ouvrir `Projection.html` pour passer du film aux 75 captures du moteur et retrouver la même région. Le lecteur fonctionne hors ligne. Les boutons A et X et la croix directionnelle sont utilisables si le navigateur expose une manette standard.

### Reproduire les essais des hautes herbes

Après l’extraction, conserver les variables `out` et `pack`. Utiliser dans `build/0.45.0.zip` les ressources de la version précédente extraites par la même méthode. Les essais de visibilité requièrent un affichage pour relire les transformations des instances. Le comparateur vérifie les poses, les angles, le nombre de primitives et les écarts des images originales de 1 280 × 720 pixels.

```sh
mkdir -p "$out"/{avant,apres,Course,Lent}
for test in sight_cells reeds
do
  godot --main-pack "$pack" --fixed-fps 24 --audio-driver Dummy --script "$PWD/tools/check_$test.gd" -- exercise 0 touch
done
CAPTURE_DIR="$out/avant" godot --main-pack "$PWD/build/0.45.0.zip" --fixed-fps 24 --audio-driver Dummy --script "$PWD/tools/profile_landscape.gd" -- exercise 0 touch
CAPTURE_DIR="$out/apres" godot --main-pack "$pack" --fixed-fps 24 --audio-driver Dummy --script "$PWD/tools/profile_landscape.gd" -- exercise 0 touch
python3 tools/landscape_report.py "$out/avant" "$out/apres" "$out/Rendu.csv" "$out/Comparatif.html" --field
node tools/check_landscape_report.cjs "$out/Comparatif.html"
```

Pour les deux prises, le pilote extérieur simule les sticks et les gâchettes et connaît la position de la cible. Le premier départ est celui de la mission, le second se situe à 5,8 m du centre des herbes. Les différences de détection n’isolent donc pas l’effet de la posture. Les sons des films sont mixés hors ligne à partir des événements du moteur. La version mobile conserve la stéréo.

```sh
for item in Course Lent
do
  extra=""
  if [ "$item" = Lent ]; then extra=slow; fi
  CAPTURE_DIR="$out/$item" godot --main-pack "$pack" --fixed-fps 24 --write-movie "$out/$item/play.avi" --script "$PWD/tools/meadow_take.gd" -- exercise 0 touch trace $extra
done
python3 tools/cut_window.py "$out/Course" "$out/Traversee.mp4" --meadow
python3 tools/cut_window.py "$out/Lent" "$out/Approche.mp4" --meadow
python3 tools/check_meadow_films.py "$out/Course" "$out/Lent" "$out"
python3 tools/meadow_study.py "$out/Course" "$out/Lent" "$out/Herbes.html"
node tools/check_meadow_study.cjs "$out/Herbes.html" "$out/Course/herbes.csv" "$out/Lent/herbes.csv"
```

### Reproduire les essais de grossissement

Après avoir extrait les ressources comme ci-dessus, garder les variables `out` et `pack`. Le script `tools/detent.py` permet de resynthétiser le clic avant un nouvel export. La source Ogg est déjà incluse. Les deux films combinent le rendu Godot et un mixage hors ligne des événements du moteur. Le lecteur HTML permet de parcourir des images enregistrées avec le doigt, le curseur ou une manette standard.

```sh
godot --headless --main-pack "$pack" --script "$PWD/tools/check_magnifier.gd" -- exercise 0 touch
mkdir -p "$out/layout"
CAPTURE_DIR="$out/layout" godot --audio-driver Dummy --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/check_layout.gd" -- exercise 10 touch
for item in Ardennes-16 Vosges-11
do
  mission=${item#*-}
  dir="$out/${item%-*}"
  mkdir -p "$dir"
  CAPTURE_DIR="$dir" godot --main-pack "$pack" --fixed-fps 24 --write-movie "$dir/play.avi" --script "$PWD/tools/dial_take.gd" -- exercise "$((mission-1))" touch trace
  cp "$dir/bague.csv" "$out/$item.csv"
  python3 tools/cut_window.py "$dir" "$out/$item.mp4" --dial "$mission"
  python3 tools/check_dial_films.py "$dir" "$out/$item.mp4" "$mission"
done
python3 tools/dial_view.py "$out"
node tools/check_dial_view.cjs "$out/Lunette.html"
```

### Vérifier les empreintes et reproduire les prises de son

Conserver les variables `pack` et `out` du bloc d’extraction. Utiliser un affichage OpenGL pour lire les transformations des instances. Le pilote graphique factice renvoie des transformations identité. Les fichiers Ogg sont fournis. Pour les recréer, lancer `python3 tools/footfall.py` avec NumPy, SciPy et FFmpeg. Après importation dans Godot, vérifier que seule la piste `affut.ogg` boucle parmi ces onze nouveaux sons.

```sh
godot --audio-driver Dummy --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/check_footfall.gd" -- exercise 0 touch
godot --fixed-fps 24 --write-movie "$out/pan.avi" --main-pack "$pack" --script "$PWD/tools/sole_stereo.gd" -- exercise 10 touch
python3 tools/check_sole_stereo.py "$out/pan.avi"
export CAPTURE_DIR="$out/tracks"
mkdir -p "$CAPTURE_DIR"
godot --rendering-driver opengl3_es --fixed-fps 24 --write-movie "$CAPTURE_DIR/play.avi" --main-pack "$pack" --script "$PWD/tools/tracks_take.gd" -- exercise 15 touch trace
python3 tools/cut_window.py "$CAPTURE_DIR" "$out/Dans-la-neige.mp4" --footsteps tracks
python3 tools/check_footage_steps.py "$CAPTURE_DIR" "$out/Dans-la-neige.mp4" --snow
export CAPTURE_DIR="$out/stalk"
mkdir -p "$CAPTURE_DIR"
godot --fixed-fps 24 --write-movie "$CAPTURE_DIR/play.avi" --main-pack "$pack" --script "$PWD/tools/stalk_take.gd" -- exercise 10 touch trace eco
python3 tools/cut_window.py "$CAPTURE_DIR" "$out/A-laffut.mp4" --footsteps stalk
python3 tools/check_footage_steps.py "$CAPTURE_DIR" "$out/A-laffut.mp4"
python3 tools/step_stereo.py "$out/tracks" "$out/stalk" "$out/Stereo-jeu.flac"
python3 tools/piste.py "$out/tracks" "$out/stalk" "$out"
node tools/check_piste.cjs "$out/Ecoute.html" "$out/Sur-la-piste.mp4"
```

La première prise démarre à la position normale de la mission 16 avec les sticks et gâchettes simulés. La seconde commence près de la patrouille dans les Vosges. Le pilote place la caméra et le joueur avant la première image, puis envoie des gestes tactiles. Les gardes suivent leur logique habituelle.

Les films 720p offrent le mixage 5.1 hors ligne et sa réduction stéréo. Le FLAC contient le son stéréo enregistré directement par le moteur, sans les douze images de fin technique de chaque prise. Le lecteur hors ligne permet d’écouter aussi les pas ou les cordes isolés. Il affiche les points de contact dans le repère de la caméra et le niveau musical à chaque image. Ces indications sont réservées au lecteur. Les navigateurs doivent accepter Web Audio pour changer de piste.

### Vérifier le bureau des dépêches

Reprendre les variables `pack` et `out` du bloc d’extraction. Les fac-similés et le son du cachet sont fournis. Pour les régénérer, installer DejaVu Sans Mono, puis exécuter `python3 tools/make_postroom.py` et réimporter le projet. Les coordonnées doivent rester identiques aux départs du jeu.

```sh
export CAPTURE_DIR="$out/bureau"
mkdir -p "$CAPTURE_DIR"
for test in postroom beacon
do
  godot --headless --main-pack "$pack" --script "$PWD/tools/check_$test.gd" -- exercise 0 touch
done
godot --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/post_stills.gd" -- exercise 0 touch all
for pair in 01-Normandie 06-Provence 11-Vosges 16-Ardennes 21-Rhenanie
do
  cp "$CAPTURE_DIR/pli-${pair%-*}-323.png" "$out/${pair#*-}.png"
done
python3 tools/handbook.py "$out/Carnet.html" --fronts "$out" --post "$CAPTURE_DIR"
node tools/check_handbook.cjs "$out/Carnet.html" --fronts --post

export CAPTURE_DIR="$out/tactile"
mkdir -p "$CAPTURE_DIR"
godot --fixed-fps 24 --write-movie "$CAPTURE_DIR/play.avi" --main-pack "$pack" --script "$PWD/tools/mail_take.gd" -- exercise 0 touch trace
python3 tools/cut_window.py "$CAPTURE_DIR" "$out/Archives-tactiles.mp4" --mail
python3 tools/check_post_films.py "$CAPTURE_DIR" "$out/Archives-tactiles.mp4" --mail
```

Les 25 images du carnet utilisent des fins de mission mises en place par le pilote. Le film tactile part de trois plis déjà reçus. Pour suivre un envoi de bout en bout, utiliser la prise `full` décrite dans la section suivante, puis exécuter `python3 tools/check_post_films.py "$out/full" "$out/full.mp4"`. Le pilote joue depuis le départ normal en Normandie avec une manette simulée. Les deux films ont une piste stéréo et une piste 5.1 reconstruites hors ligne à partir des événements sonores.

Pour réunir les deux prises en un film stéréo de 52 secondes, lancer la commande suivante après le rendu des deux fichiers. Le script contrôle les 1 248 images, les dix chapitres et les seize sous-titres français désactivables.

```sh
python3 tools/post_mobile.py "$out/full.mp4" "$out/Archives-tactiles.mp4" "$out/Les-depeches-mobile.mp4"
```

Pour vérifier les dépêches d’une sauvegarde antérieure, extraire aussi `build/0.43.0.zip` de l’APK correspondant. Les trois démarrages utilisent le même profil Linux temporaire.

```sh
(
export MAIL_TEST_DATA="$(mktemp -d "$out/mail-test-XXXXXX")"
export XDG_DATA_HOME="$MAIL_TEST_DATA"
for MAIL_PHASE in legacy browse reopen
do
  export MAIL_PHASE
  current="$pack"
  if test "$MAIL_PHASE" = legacy; then current="$PWD/build/0.43.0.zip"; fi
  godot --headless --fixed-fps 24 --main-pack "$current" --script "$PWD/tools/check_mail_save.gd"
done
)
```

### Vérifier les postes et filmer l’enchaînement des missions 01 et 02

Utiliser le répertoire `out` et le paquet `pack` extraits ci-dessus. Les pilotes de test restent hors de l’APK. Le premier vérifie les règles depuis des positions contrôlées. Le second suit chaque itinéraire avec les sticks simulés et les gardes actifs. Le troisième vérifie les boutons et rend les cinq fronts depuis des points de contrôle.

```sh
export CAPTURE_DIR="$out"
godot --headless --main-pack "$pack" --script "$PWD/tools/check_dispatch.gd" -- exercise 0 touch
cmp "$out/chemins.json" docs/chemins-0.44.0.json
export POST_PATHS="$out/chemins.json"
for style in fast quiet
do
  godot --headless --main-pack "$pack" --script "$PWD/tools/check_dispatch_walk.gd" -- exercise 0 touch "$style"
done
godot --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/profile_dispatch.gd" -- exercise 0 touch
python3 tools/handbook.py "$out/Carnet.html" --fronts "$out"
node tools/check_handbook.cjs "$out/Carnet.html" --fronts
```

Le test de migration Linux demande aussi les ressources extraites de la 0.41.0. Le script refuse de travailler hors du profil isolé.

```sh
(
export POST_TEST_DATA="$(mktemp -d "$out/post-test-XXXXXX")"
export XDG_DATA_HOME="$POST_TEST_DATA"
for POST_PHASE in legacy release reopen
do
  export POST_PHASE
  current="$pack"
  if test "$POST_PHASE" = legacy; then current="$PWD/build/0.41.0.zip"; fi
  godot --headless --fixed-fps 24 --main-pack "$current" --script "$PWD/tools/check_dispatch_save.gd"
done
)
```

Les trois prises commencent au départ initial en Normandie. Le pilote dirige la vue par les commandes du jeu. La version longue poursuit la même partie jusqu’à l’arrivée au départ bis de Bayeux. Les courts extraits gardent le son stéréo du moteur. Le film long utilise une réduction stéréo du mixage 5.1. Le mixage six canaux est calculé hors ligne à partir des sons et positions enregistrés à chaque image.

```sh
for style in pad touch full
do
  export CAPTURE_DIR="$out/$style"
  mkdir -p "$CAPTURE_DIR"
  pilot=dispatch_take
  controls=pad
  duration=--bolt
  audit=""
  if test "$style" = touch; then controls=eco; fi
  if test "$style" = full; then pilot=dispatch_route; duration=--dispatch; audit=--full; fi
  godot --fixed-fps 24 --write-movie "$CAPTURE_DIR/play.avi" --main-pack "$pack" --script "$PWD/tools/$pilot.gd" -- exercise 0 touch trace "$controls"
  python3 tools/cut_window.py "$CAPTURE_DIR" "$out/$style.mp4" "$duration"
  python3 tools/check_dispatch_films.py "$CAPTURE_DIR" "$out/$style.mp4" $audit
done
```

### Reproduire les essais dans les hautes herbes

Conserver les variables `out` et `pack` du bloc d’extraction. Préparer aussi `build/0.40.0.zip` avec les ressources de l’APK précédent en reprenant la même procédure. Les scénarios commencent près de la clôture de Normandie. Le pilote règle les commandes de déplacement et de visée. Les réactions des gardes, l’animation de l’arme et les objectifs sont calculés dans la boucle de jeu.

```sh
for test in reeds chart sweep diversion
do
  godot --headless --main-pack "$pack" --script "$PWD/tools/check_$test.gd" -- exercise 0 touch
done
for mode in pad touch
do
  opt=pad
  if [ "$mode" = touch ]; then opt=eco; fi
  mkdir -p "$out/$mode" "$out/old-$mode"
  CAPTURE_DIR="$out/old-$mode" godot --headless --main-pack "$PWD/build/0.40.0.zip" --script "$PWD/tools/reeds_take.gd" -- exercise 0 touch "$opt"
  CAPTURE_DIR="$out/$mode" godot --fixed-fps 24 --write-movie "$out/$mode/play.avi" --main-pack "$pack" --script "$PWD/tools/reeds_take.gd" -- exercise 0 touch trace "$opt"
  python3 tools/cut_window.py "$out/$mode" "$out/$mode.mp4" --bolt
  python3 tools/check_reeds_films.py "$out/$mode" "$out/$mode.mp4" "$out/old-$mode"
done
mkdir -p "$out/beds" "$out/beds-es"
CAPTURE_DIR="$out/beds" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/profile_reeds.gd" -- exercise 0 touch
CAPTURE_DIR="$out/beds-es" MESA_GLES_VERSION_OVERRIDE=3.0 godot --rendering-driver opengl3_es --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/profile_reeds.gd" -- exercise 0 touch
python3 tools/reeds_report.py "$out/beds" "$out/beds-es" "$out" "$out/Atlas.html"
node tools/check_reeds_report.cjs "$out/Atlas.html"
```

Les traces de l’ancienne version laissent vides les quatre champs propres aux herbes. Le comparatif vérifie la position horizontale, la posture, le nombre de tirs, le champ de vision et l’étape de mission à chaque instant. Les deux prises ne suivent pas exactement le même trajet entre elles. Comparez chaque prise à sa propre référence.

### Vérifier la recharge partielle

Conserver les variables `out` et `pack` du bloc d’extraction ci-dessus. Les deux prises commencent au point de déploiement de la mission 01. Le pilote connaît le trajet et les positions visées. Il envoie les valeurs des sticks et des gâchettes ou les événements tactiles au véritable jeu. À la manette simulée, il presse X aux images 96 et 118. Au tactile en mode Éco, il laisse le magasin se remplir.

```sh
for test in partial rig carry trigger
do
  godot --headless --main-pack "$pack" --script "$PWD/tools/check_$test.gd" -- exercise 0 touch
done
mkdir -p "$out/layout"
CAPTURE_DIR="$out/layout" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/check_layout.gd" -- exercise 10 touch
for mode in pad eco
do
  mkdir -p "$out/$mode"
  CAPTURE_DIR="$out/$mode" godot --fixed-fps 24 --write-movie "$out/$mode/play.avi" --main-pack "$pack" --script "$PWD/tools/partial_take.gd" -- exercise 0 touch trace "$mode"
  python3 tools/cut_window.py "$out/$mode" "$out/$mode.mp4" --bolt
  python3 tools/check_partial_films.py "$out/$mode" "$out/$mode.mp4"
done
```

Pour comparer [les 60 poses](docs/geste-0.40.0.csv), extraire également les ressources du précédent APK dans `build/0.39.0.zip`. Le comparateur montre une recharge complète dans les deux versions. Il vérifie que l’orientation et la position de la caméra ainsi que le contenu du magasin sont identiques pour chaque paire.

```sh
for version in 0.39.0 0.40.0
do
  mkdir -p "$out/$version"
  CAPTURE_DIR="$out/$version" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$PWD/build/$version.zip" --script "$PWD/tools/profile_reload.gd" -- exercise 0 touch
done
mkdir -p "$out/es-geste"
CAPTURE_DIR="$out/es-geste" MESA_GLES_VERSION_OVERRIDE=3.0 godot --rendering-driver opengl3_es --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/profile_reload.gd" -- exercise 0 touch
python3 tools/reload_report.py "$out/0.39.0" "$out/0.40.0" "$out/es-geste" "$out/Geste.html" "$out/Mesures.csv"
node tools/check_reload_report.cjs "$out/Geste.html"
```

### Reproduire les traversées sous les arbres

Les cinq points de départ sont choisis à l’avance. Le pilote simule les deux sticks, sans déplacer artificiellement la caméra au cours de chaque trajet. La prise réunit trois secondes de jeu de chacune des missions 01, 06, 11, 16 et 21. Son stéréo enregistré par Godot et mixage 5.1 reconstruit après la prise. Conserver les variables `out` et `pack` du bloc d’extraction ci-dessus.

```sh
mkdir -p "$out/bois" "$out/gl" "$out/es-vent"
for test in grove weather
do
  godot --headless --main-pack "$pack" --script "$PWD/tools/check_$test.gd" -- exercise 0 touch
done
CAPTURE_DIR="$out/bois" godot --fixed-fps 24 --write-movie "$out/bois/play.avi" --main-pack "$pack" --script "$PWD/tools/grove_take.gd" -- exercise 0 touch trace
python3 tools/cut_window.py "$out/bois" "$out/Sous-les-branches.mp4" --montage
python3 tools/check_grove_film.py "$out/bois" "$out/Sous-les-branches.mp4"
CAPTURE_DIR="$out/gl" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/check_gust.gd"
CAPTURE_DIR="$out/es-vent" MESA_GLES_VERSION_OVERRIDE=3.0 godot --rendering-driver opengl3_es --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/check_gust.gd"
python3 tools/check_gust.py "$out/gl" "$out/es-vent" "$out/Vent.csv"
```

Pour reproduire les [70 comparaisons](docs/arbres-0.39.0.csv), extraire les ressources des versions 0.38.0 et 0.39.0 dans les archives correspondantes. La scène de contrôle du vent utilise un éclairage unique et trois arbres sur fond uni. Les vues du comparatif montrent le jeu avec le ciel, les ombres et l’interface.

```sh
for version in 0.38.0 0.39.0
do
  mkdir -p "$out/$version"
  for profile in landscape grove
  do
    CAPTURE_DIR="$out/$version" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$PWD/build/$version.zip" --script "$PWD/tools/profile_$profile.gd" -- exercise 0 touch
  done
done
python3 tools/landscape_report.py "$out/0.38.0" "$out/0.39.0" "$out/Mesures.csv" "$out/Rendu.html" --grove
node tools/check_landscape_report.cjs "$out/Rendu.html"
```

### Reproduire les mesures des dépôts

Utiliser `out` et `pack` définis plus haut. Extraire aussi les ressources de la 0.37.0 avec le même bloc Python en adaptant la version des deux fichiers. Les deux profils écrivent dans le même dossier pour chaque APK. Une comparaison exige le même moteur, le même pilote et la même taille de fenêtre.

```sh
for test in stores impacts houses detail
do
  godot --headless --main-pack "$pack" --script "$PWD/tools/check_$test.gd" -- exercise 0 touch
done
for version in 0.37.0 0.38.0
do
  mkdir -p "$out/$version"
  for profile in landscape depots
  do
    CAPTURE_DIR="$out/$version" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$PWD/build/$version.zip" --script "$PWD/tools/profile_$profile.gd" -- exercise 0 touch
  done
done
python3 tools/landscape_report.py "$out/0.37.0" "$out/0.38.0" "$out/Mesures.csv" "$out/Rendu.html" --depots
node tools/check_landscape_report.cjs "$out/Rendu.html"
mkdir -p "$out/es-depots"
CAPTURE_DIR="$out/es-depots" MESA_GLES_VERSION_OVERRIDE=3.0 godot --rendering-driver opengl3_es --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/profile_depots.gd" -- exercise 0 touch
python3 tools/check_depot_es.py "$out/0.38.0" "$out/es-depots" "$out/Comparaison-ES.csv"
```

Les films commencent à côté des dépôts des missions 01 et 16. Le pilote place le joueur puis simule la manette avec une visée assistée. Le tir sur le bois précède celui sur une sangle. Le joueur se décale et vise ensuite l’observateur en Normandie ou le poste radio dans les Ardennes. La prise hivernale utilise le mode Éco. Les deux extraits se terminent avant l’extraction. La piste stéréo provient de Godot. Le 5.1 est reconstruit à partir des sources enregistrées.

```sh
mkdir -p "$out/film" "$out/winter"
CAPTURE_DIR="$out/film" godot --fixed-fps 24 --write-movie "$out/film/play.avi" --main-pack "$pack" --script "$PWD/tools/depot_take.gd" -- exercise 0 touch trace
CAPTURE_DIR="$out/winter" godot --fixed-fps 24 --write-movie "$out/winter/play.avi" --main-pack "$pack" --script "$PWD/tools/depot_take.gd" -- exercise 15 touch trace
python3 tools/cut_window.py "$out/film" "$out/Depot.mp4" --depot
python3 tools/cut_window.py "$out/winter" "$out/Givre.mp4"
python3 tools/check_depot_films.py "$out/film" "$out/Depot.mp4"
python3 tools/check_depot_films.py "$out/winter" "$out/Givre.mp4"
```

### Vérifier les changements d’appui et de périphérique

Utiliser les variables `pack` et `out` initialisées plus haut. Pour Bayeux, garder le fichier `run.log` avec les images. Le lecteur et les sous-titres repèrent les changements de périphérique grâce aux événements de ce journal.

```sh
mkdir -p "$out/layout" "$out/facades" "$out/touch" "$out/pad"
godot --headless --main-pack "$pack" --script "$PWD/tools/check_lean.gd" -- exercise 0 touch
CAPTURE_DIR="$out/layout" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/check_layout.gd" -- exercise 10 touch
CAPTURE_DIR="$out/facades" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/lean_fronts.gd" -- exercise 0 touch
mkdir -p "$out/es-angles"
CAPTURE_DIR="$out/es-angles" MESA_GLES_VERSION_OVERRIDE=3.0 godot --rendering-driver opengl3_es --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/lean_fronts.gd" -- exercise 0 touch
python3 tools/lean_regions.py "$out/facades" "$out/es-angles" "$out/Fronts.html"
for mode in touch pad
do
  title=Tactile
  if [ "$mode" = pad ]; then title=Manette; fi
  CAPTURE_DIR="$out/$mode" godot --write-movie "$out/$mode/play.avi" --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/lean_take.gd" -- exercise 0 touch "$mode" trace
  python3 tools/cut_window.py "$out/$mode" "$out/$title.mp4" --lean
done
python3 tools/lean_study.py "$out" "$out"
node tools/check_lean_study.cjs "$out/Angles.html"
```

Les deux prises de dix secondes démarrent à des angles de maison opposés de la mission 01. Le pilote place le joueur, connaît la position de l’observateur et simule les gestes. Le comparatif autonome suit les pieds, le roulis et la visibilité du point initialement visé sur 21 paires d’images. Dans chaque vidéo, la stéréo vient du moteur et la piste 5.1 est reconstruite à partir du journal sonore. Ces prises à cadence fixe ne mesurent pas les performances du téléphone.

### Reproduire les voix du retour

Les sons sont fournis dans le dépôt. Pour les régénérer depuis la racine, utiliser `python3 tools/coda.py` et `python3 tools/flypast.py`, puis relancer l’import dans Godot. Les sons sont synthétisés avec NumPy et SciPy et compressés avec FFmpeg. Les timbres sont des approximations instrumentales.

Après les deux prises de la section précédente, conserver les images originales et les fichiers AVI. Depuis le même terminal, utiliser les variables `out` et `pack` qui pointent vers la 0.40.0.

```sh
godot --resolution 128x72 --write-movie "$out/departs.avi" --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/departures.gd" -- exercise 0
python3 tools/departures.py "$out/departs.avi" "$out" --page
python3 tools/stereo_chart.py "$out/departs.avi" "$out/Stereo.svg"
node tools/check_departures.cjs "$out/Ecoute.html"
python3 tools/direct_flight.py "$out/finale" "$out/Survol-direct.mp4"
python3 tools/check_departure_films.py "$out" "$out"
```

**Ecoute.html** réunit huit prises isolées du mixeur stéréo Godot. Les boutons coupent ou rétablissent chaque partie. On peut aussi déplacer le curseur. Les formes d’onde représentent les canaux gauche et droit. Les extraits de sept secondes sont embarqués en PCM stéréo à 24 kHz. **Retour.m4a** assemble les cinq thèmes avec carillon et les moteurs sur six chapitres à 48 kHz. Le pilote laisse une seule piste audible pendant chaque prise. Le script mesure le décalage de l’enregistreur avant d’aligner les phrases musicales.

**Survol-direct.mp4** conserve la sortie stéréo de la partie pendant huit secondes. Le montage ajuste le niveau et le décalage global avec les images et applique une courte sortie en fondu. Le film complet **Bayeux.mp4** et le montage **Signaux.mp4** utilisent les événements du jeu pour reconstruire les six canaux et leur réduction stéréo. La sortie multicanale sur téléphone reste à tester.

### Reproduire les agents de liaison

Le modèle est fourni. Pour le régénérer, lancer `python3 tools/infantry.py`, puis `godot --headless --script tools/pack_infantry.gd -- courier`. Le premier script prépare aussi les données des gardes. L’option `courier` limite la conversion aux deux niveaux de détail du civil.

Les essais utilisent Godot 4.7.2, les outils Android, Python avec NumPy, SciPy et Pillow, Node.js et FFmpeg. L’export et les films nécessitent un affichage OpenGL. Le test de navigation et le parcours à blanc fonctionnent sans affichage. Les films sont rendus sous Linux à partir des ressources du paquet Android. Les pilotes de test restent extérieurs au jeu installé.

```sh
set -eu
out="$PWD/build/0.34.0"
pack="$PWD/build/0.34.0.zip"
mkdir -p "$out/normandie" "$out/provence" "$out/finale" "$out/dry"
python3 - "$pack" <<'PYTHON'
from zipfile import ZipFile
import sys
with ZipFile('build/0.34.0.apk') as apk, ZipFile(sys.argv[1], 'w') as pack:
    for key in apk.namelist():
        if key.startswith('assets/') and not key.endswith('/'):
            pack.writestr(key[7:], apk.read(key))
PYTHON
python3 tools/check_apk.py build/0.34.0.apk --previous build/0.33.0.apk --pack "$pack"
godot --headless --main-pack "$pack" --script "$PWD/tools/check_courier.gd" -- exercise 0 touch
CAPTURE_DIR="$out/dry" godot --headless --main-pack "$pack" --script "$PWD/tools/escort_run.gd" -- exercise 1 dry
CAPTURE_DIR="$out/normandie" godot --write-movie "$out/normandie/play.avi" --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/courier_take.gd" -- exercise 1 touch trace
CAPTURE_DIR="$out/provence" godot --write-movie "$out/provence/play.avi" --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/courier_take.gd" -- exercise 6 touch trace pad
CAPTURE_DIR="$out/finale" godot --write-movie "$out/finale/play.avi" --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/escort_run.gd" -- exercise 1 trace
cmp "$out/dry/mission.csv" "$out/finale/mission.csv"
python3 tools/cut_window.py "$out/normandie" "$out/Marcel.mp4" --courier 2
python3 tools/cut_window.py "$out/provence" "$out/Andre.mp4" --courier 7
python3 tools/cut_window.py "$out/finale" "$out/Bayeux.mp4" --full-escort
python3 tools/check_escort_films.py "$out/normandie" "$out/provence" "$out/finale" "$out"
python3 tools/escort_mobile.py "$out/finale" "$out"
python3 tools/escort_report.py "$out/finale" "$out/Bayeux.html" "$out/Bayeux-mobile.mp4"
node tools/check_escort_report.cjs "$out/Bayeux.html" "$out/Bayeux-mobile.mp4"
```

Les prises courtes gardent le son stéréo du moteur. Pour Bayeux, les deux pistes utilisent la même chronologie des sons. Le mixage 5.1 hors ligne est également réduit en stéréo pour garder les salves et les tirs synchronisés.

Le CSV commence à l’image zéro. X et Z correspondent aux coordonnées du joueur en mètres, AgentX et AgentZ à celles de Marcel. La distance est mesurée dans l’espace 3D. Le temps de mission s’arrête au début de la cinématique. Le lecteur HTML intègre le film mobile avec une carte synchronisée. En mode pas à pas, il reprend 48 images du moteur, les positions successives des deux personnages et la carte du jeu. Les commandes sont simulées. Le pilote connaît les positions des objectifs et des gardes, calcule le déplacement et oriente la visée. Ses entrées passent par les commandes du jeu. Le temps obtenu sert à vérifier la répétabilité du parcours.

#### Tester une reprise depuis la 0.33.0

Créer aussi `build/0.33.0.zip` à partir de l’ancien APK avec la boucle Python précédente. Le test suivant écrit une sauvegarde de la 0.33.0 dans un répertoire vierge, relance le moteur avec les ressources de la 0.34.0, termine la mission 02 avec Marcel et vérifie le déploiement de la mission 03 après un nouveau lancement. Il utilise les répertoires de données Linux pour isoler cette sauvegarde.

```sh
set -eu
export ESCORT_TEST_DATA="$(mktemp -d /tmp/escort-test-XXXXXX)"
export XDG_DATA_HOME="$ESCORT_TEST_DATA"
for ESCORT_PHASE in legacy rescue reopen
do
  export ESCORT_PHASE
  pack="$PWD/build/0.34.0.zip"
  if [ "$ESCORT_PHASE" = legacy ]; then pack="$PWD/build/0.33.0.zip"; fi
  godot --headless --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/check_escort_save.gd"
done
```

### Reproduire Perdre la trace

Godot 4.7.2, Python avec NumPy, SciPy et Pillow, Node.js, FFmpeg et un affichage OpenGL sont nécessaires pour produire et comparer les deux films. Le contrôle Android utilise aussi les outils du SDK. Le test des postes et celui des recherches fonctionnent sans affichage. Les pilotes de capture restent externes à l’APK.

```sh
set -eu
out="$PWD/build/0.33.0"
pack="$PWD/build/0.33.0.zip"
mkdir -p "$out/player" "$out/patrol"
python3 - "$pack" <<'PYTHON'
from zipfile import ZipFile
import sys
with ZipFile('build/0.33.0.apk') as apk, ZipFile(sys.argv[1], 'w') as pack:
    for key in apk.namelist():
        if key.startswith('assets/') and not key.endswith('/'):
            pack.writestr(key[7:], apk.read(key))
PYTHON
python3 tools/check_apk.py build/0.33.0.apk --previous build/0.32.0.apk --pack "$pack"
for test in check_sweep check_posts
do
  godot --headless --main-pack "$pack" --script "$PWD/tools/$test.gd" -- exercise 0 touch
done
CAPTURE_DIR="$out/player" godot --write-movie "$out/player/play.avi" --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/sweep_take.gd" -- exercise 0 touch trace
CAPTURE_DIR="$out/patrol" godot --write-movie "$out/patrol/play.avi" --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/sweep_take.gd" -- exercise 0 touch trace cutaway
python3 tools/cut_window.py "$out/player" "$out/Repli.mp4" --sweep
python3 tools/cut_window.py "$out/patrol" "$out/Patrouille.mp4" --sweep
python3 tools/check_sweep_films.py "$out/player" "$out/patrol" "$out/Repli.mp4" "$out/Patrouille.mp4"
python3 tools/sweep_mobile.py "$out/Repli.mp4" "$out/Patrouille.mp4" "$out/Deux-vues.mp4"
python3 tools/sweep_report.py "$out/player" "$out/patrol" "$out/Ratissage.html"
node tools/check_sweep_report.cjs "$out/Ratissage.html"
```

Le CSV compte les images à partir de zéro. X et Z sont des positions en mètres. A, B et C désignent les trois gardes du premier poste. Les rôles 0 à 3 correspondent à l’absence d’ordre, à l’avance, au débordement et au guet. Les colonnes Xvu et Zvu conservent la dernière position connue. La caméra extérieure est un outil de tournage. Les deux mixages 5.1 utilisent le point d’écoute du joueur. Le film utilise un rendu hors ligne à cadence fixe.

### Reproduire À couvert

Utiliser Godot 4.7.2, Python avec NumPy, SciPy et Pillow, Node.js et FFmpeg. Les commandes suivantes supposent les APK dans `build` et deux ZIP contenant chacun les ressources de la version correspondante. Extraire dans chaque ZIP le contenu du répertoire `assets` de l’APK à la racine, dossiers cachés compris. Les pilotes de capture sont externes au jeu. Un écran ou un serveur X virtuel est nécessaire pour les rendus.

```sh
out="$PWD/build/0.32.0"
pack="$PWD/build/0.32.0.zip"
mkdir -p "$out"/{before,run,es,film,pad-film}
python3 tools/check_apk.py build/0.32.0.apk --previous build/0.31.0.apk --pack "$pack"
godot --headless --main-pack "$pack" --script "$PWD/tools/check_carry.gd" -- exercise 0 touch
godot --headless --main-pack "$pack" --script "$PWD/tools/check_carry_cover.gd" -- exercise 0 touch
CAPTURE_DIR="$out/before" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$PWD/build/0.31.0.zip" --script "$PWD/tools/carry_take.gd" -- exercise 0 touch proof baseline
CAPTURE_DIR="$out/run" godot --write-movie "$out/run/play.avi" --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/carry_take.gd" -- exercise 0 touch trace
CAPTURE_DIR="$out/es" godot --rendering-driver opengl3_es --audio-driver Dummy --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/carry_take.gd" -- exercise 0 touch proof
python3 tools/carry_report.py "$out/before" "$out/run" "$out/es" "$out/Mouvements.html" "$out/Comparaison.csv"
node tools/check_carry_report.cjs "$out/Mouvements.html"
CAPTURE_DIR="$out/film" godot --write-movie "$out/film/play.avi" --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/barrage_take.gd" -- exercise 15 touch trace
CAPTURE_DIR="$out/pad-film" godot --write-movie "$out/pad-film/play.avi" --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/pad_run.gd" -- exercise 20 trace
python3 tools/cut_window.py "$out/run" "$out/Course.mp4" --carry
python3 tools/cut_window.py "$out/film" "$out/Ardennes.mp4" --barrage
python3 tools/cut_window.py "$out/pad-film" "$out/Manette.mp4" --pad-run
python3 tools/check_carry_films.py "$out/run" "$out/film" "$out/Course.mp4" "$out/Ardennes.mp4" "$out/pad-film" "$out/Manette.mp4"
```

Les prises des missions 01 et 16 utilisent des événements tactiles. Celle de la mission 21 simule les axes et boutons de la manette. Les pilotes du test orientent la visée pendant les prises. Le mode `proof` conserve les 240 pas de simulation et dessine les instants de contrôle avec quelques images de préparation. Les particules peuvent évoluer différemment d’un rendu continu. Vérifier dans le journal de Godot que le pilote ES a bien été utilisé. Pour demander ES 3.0 à Mesa, définir `MESA_GLES_VERSION_OVERRIDE=3.0`.

### Reproduire les ciels de la 0.31.0

Pour reproduire ce contrôle historique, utiliser les outils du commit `2303960`.

Installer Godot 4.7.2, Python avec NumPy, Pillow et SciPy, Node et FFmpeg. Déposer les APK dans `build`. Pour chaque version, extraire le contenu de `assets` à la racine d’un ZIP en conservant les chemins relatifs et les dossiers cachés. Les scripts de prise de vues sont externes à l’APK. Utiliser un écran ou un serveur X virtuel pour les prises et conserver la résolution de 1 280 × 720.

```sh
out="$PWD/build/0.31.0"
pack="$PWD/build/0.31.0.zip"
mkdir -p "$out/before" "$out/after" "$out/clouds" "$out/wind"
python3 tools/check_apk.py build/0.31.0.apk --previous build/0.30.0.apk --pack "$pack"
godot --headless --main-pack "$pack" --script "$PWD/tools/check_weather.gd" -- exercise 0 touch
CAPTURE_DIR="$out/before" godot --audio-driver Dummy --fixed-fps 24 --main-pack "$PWD/build/0.30.0.zip" --script "$PWD/tools/profile_landscape.gd" -- exercise 0 touch
CAPTURE_DIR="$out/after" godot --audio-driver Dummy --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/profile_landscape.gd" -- exercise 0 touch
CAPTURE_DIR="$out/clouds" godot --audio-driver Dummy --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/weather_take.gd" -- exercise 0 touch
python3 tools/landscape_report.py "$out/before" "$out/after" "$out/Atmosphere.csv" "$out/Ciels.html" --weather "$out/clouds"
node tools/check_landscape_report.cjs "$out/Ciels.html"
CAPTURE_DIR="$out/wind" godot --write-movie "$out/wind/play.avi" --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/wind_film.gd" -- exercise 0 touch
ffmpeg -i "$out/wind/play.avi" -t 15 -vf 'fade=out:st=14.6:d=0.4' -af 'afade=t=out:st=14.5:d=0.5' -c:v libx264 -preset fast -crf 18 -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart "$out/Ciels.mp4"
python3 tools/check_wind_film.py "$out/wind" "$out/Ciels.mp4"
```

Le curseur du comparateur sert à confronter les deux versions ou à observer 24 secondes de vent à caméra fixe. Les valeurs proviennent des images originales. Les aperçus intégrés au HTML sont compressés. Le film de 15 secondes accélère uniquement le vent par un facteur 12. Les prises de jeu classiques utilisent `tools/skyline_take.gd` et `tools/barrage_take.gd` à vitesse normale.

La texture périodique de densité peut être reconstruite avec `python3 tools/cloud_field.py`. Si vous changez la direction du soleil dans `scenery.gd`, ajustez également les angles de `tools/relief.py` puis régénérez les panoramas de relief avant l’import.

### Comparer les terrains des versions 0.29.0 et 0.30.0

Pour reproduire ce contrôle historique, utiliser les outils du commit `9dcf03a`.

Extraire le contenu du répertoire `assets` de chaque APK à la racine de son propre ZIP, en conservant les chemins relatifs et les fichiers cachés. Les exemples supposent des archives `build/0.29.0.zip` et `build/0.30.0.zip`. Employer Godot 4.7.2 avec le même pilote graphique pour les deux prises. Le rapport utilise Python, NumPy et Pillow. Le test d’interface utilise Node.js.

```sh
out="$PWD/build/0.30.0"
pack="$PWD/build/0.30.0.zip"
mkdir -p "$out/before" "$out/after" "$out/aerial" "$out/film"
python3 tools/test_apk_resources.py
python3 tools/check_apk.py build/0.30.0.apk --previous build/0.29.0.apk --pack "$pack"
godot --headless --main-pack "$pack" --script "$PWD/tools/check_landscape.gd" -- exercise 0 touch
CAPTURE_DIR="$out/before" godot --audio-driver Dummy --fixed-fps 24 --main-pack "$PWD/build/0.29.0.zip" --script "$PWD/tools/profile_landscape.gd" -- exercise 0 touch
CAPTURE_DIR="$out/after" godot --audio-driver Dummy --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/profile_landscape.gd" -- exercise 0 touch
python3 tools/landscape_report.py "$out/before" "$out/after" "$out/Terrain.csv" "$out/Vallees.html"
node tools/check_landscape_report.cjs "$out/Vallees.html"
```

Ouvrir `Vallees.html` hors ligne et déplacer la séparation sur la scène pour comparer les deux versions. Le bouton **Afficher les écarts** fait ressortir les zones où les pixels des captures originales diffèrent. Les aperçus sont compressés. Les mesures portent sur les PNG de 1 280 × 720 pixels.

Les compteurs du moteur englobent les passes d’ombre, les objets et l’interface. Les sommes couvrent une image par vue et par mode. Une baisse de ces compteurs ne permet pas de déduire directement un gain de fluidité. Les deux niveaux du sol sont conservés en mémoire.

### Filmer les cinq régions et le poste radio

```sh
CAPTURE_DIR="$out/aerial" godot --fixed-fps 24 --write-movie "$out/aerial/play.avi" --main-pack "$pack" --script "$PWD/tools/skyline_take.gd" -- exercise 0 touch trace roam
CAPTURE_DIR="$out/film" godot --fixed-fps 24 --write-movie "$out/film/play.avi" --main-pack "$pack" --script "$PWD/tools/barrage_take.gd" -- exercise 15 touch trace
python3 tools/cut_window.py "$out/aerial" "$out/Vallees.mp4" --fronts
python3 tools/cut_window.py "$out/film" "$out/Ardennes.mp4" --barrage
python3 tools/check_barrage_films.py "$out/film" "$out/aerial" "$out/Ardennes.mp4" "$out/Vallees.mp4"
```

### Vérifier les éclairs des salves

Avec les variables de la section précédente, rendre les 288 images de la partie sous OpenGL ES 3.0 et les deux prises rapides. Choisir un environnement compatible OpenGL ES. La variable Mesa est propre au poste Linux de test. Contrôler dans le journal du moteur que le pilote sélectionné est bien OpenGL ES 3.0.

```sh
mkdir -p "$out/continuous" "$out/warm" "$out/warm_es"
CAPTURE_DIR="$out/continuous" MESA_GLES_VERSION_OVERRIDE=3.0 godot --rendering-driver opengl3_es --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/barrage_take.gd" -- exercise 15 touch
CAPTURE_DIR="$out/warm" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/barrage_take.gd" -- exercise 15 touch proof
CAPTURE_DIR="$out/warm_es" MESA_GLES_VERSION_OVERRIDE=3.0 godot --rendering-driver opengl3_es --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/barrage_take.gd" -- exercise 15 touch proof
python3 tools/check_landscape_drivers.py "$out/film" "$out/continuous" "$out/warm" "$out/warm_es" "$out/Pilotes.csv"
```

Le mode `proof` simule la partie entière et ne dessine que les images nécessaires aux contrôles. Les images précédant les éclairs sont incluses pour laisser au moteur le temps d’afficher les particules. Pour mesurer l’ancienne méthode, ajouter `legacy_proof` après `proof` pour les deux prises rapides et `--legacy` à la comparaison Python.

### Mesurer la visée et refaire les prises de la 0.29.0

Extraire le contenu de `assets` de l’APK à la racine de `build/0.29.0.zip`. Utiliser Godot 4.7.2, FFmpeg, Python avec NumPy, SciPy et Pillow, ImageMagick et Node.js. Les prises et les tests d’écran nécessitent un affichage graphique. Les indices 0 et 15 correspondent aux missions 01 et 16.

```sh
out="$PWD/build/0.29.0"
pack="$PWD/build/0.29.0.zip"
mkdir -p "$out/front0" "$out/front15" "$out/layout"
godot --headless --main-pack "$pack" --script "$PWD/tools/check_trigger.gd" -- exercise 0 touch
CAPTURE_DIR="$out" godot --headless --main-pack "$pack" --script "$PWD/tools/measure_trigger.gd" -- exercise 0 touch
CAPTURE_DIR="$out/layout" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/check_layout.gd" -- exercise 10 touch
for z in 0 15
do
  CAPTURE_DIR="$out/front$z" godot --fixed-fps 24 --write-movie "$out/front$z/play.avi" --main-pack "$pack" --script "$PWD/tools/trigger_take.gd" -- exercise "$z" touch trace
  python3 tools/cut_window.py "$out/front$z" "$out/Detente-$z.mp4" --listening "$z"
done
python3 tools/check_resonance_films.py "$out" "$out" --trigger
python3 tools/trigger_guide.py "$out" "$out/Detente.html"
node tools/check_trigger_guide.cjs "$out/Detente.html"
```

Ouvrez `Detente.html` hors ligne pour essayer la gâchette avec un curseur et simuler le geste tactile sur huit captures fixes. Le graphique emploie les rotations enregistrées aux cinq cadences de simulation. Le pilote de tournage dirige automatiquement la visée par les entrées du jeu. Il est exclu du paquet Android. Les essais sur ordinateur laissent à vérifier la latence et le comportement des gâchettes sur chaque modèle de manette.

### Écouter et contrôler la 0.28.0

Extraire les fichiers du dossier `assets` de l’APK directement à la racine de `build/0.28.0.zip`. Les tests utilisent Godot 4.7.2, FFmpeg, Python avec NumPy, SciPy et Pillow, et ImageMagick pour les photos du lecteur. Les quatre sons originaux sont fournis. Pour les régénérer, lancer `python3 tools/resonance.py` puis réimporter le projet dans Godot. Seul le morceau `suspens.ogg` boucle parmi ces quatre sons.

```sh
out="$PWD/build/0.28.0"
pack="$PWD/build/0.28.0.zip"
mkdir -p "$out/front0" "$out/front15"
godot --headless --main-pack "$pack" --script "$PWD/tools/check_resonance.gd" -- exercise 0 touch
godot --write-movie "$out/probe.avi" --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/echo_probe.gd" -- exercise 0 touch
python3 tools/measure_echo.py "$out/probe.avi"
for z in 0 15
do
  CAPTURE_DIR="$out/front$z" godot --fixed-fps 24 --write-movie "$out/front$z/play.avi" --main-pack "$pack" --script "$PWD/tools/resonance_take.gd" -- exercise "$z" touch trace
  python3 tools/cut_window.py "$out/front$z" "$out/Souffle-$z.mp4" --listening "$z"
done
python3 tools/check_resonance_films.py "$out" "$out"
python3 tools/listening_room.py "$out" "$out/Ecoute.html"
```

Le lecteur HTML hors ligne contient deux scènes de douze secondes. Le bouton **Solo** isole l’une des quatre familles sonores. **Rejouer le tir** reprend la lecture juste avant le coup. Les quatre groupes sont reconstruits à partir du journal sonore des parties, ramenés en stéréo à 24 kHz et normalisés avec un gain commun. Le lecteur utilise le son Web Audio après une action de l’utilisateur. Pour écouter le son stéréo enregistré directement par le moteur, choisir la première piste du film.

Le test acoustique place un mur à environ 24 m à gauche puis à droite. Il éloigne ensuite la surface à 67 m et termine sans obstacle. La caméra est placée en hauteur dans ce test isolé. En partie, le moteur cherche au maximum deux retours sur les grands volumes de collision, dans un rayon de 9 à 98 m. Il vérifie les obstacles sur le trajet et calcule le retard avec une vitesse du son de 343 m/s. Le calcul reste une approximation de première réflexion. Il ne modélise ni la diffraction ni les réflexions multiples.

### Reproduire les ouvertures et la prise en main de la 0.27.0

Préparer les archives `build/0.26.0.zip` et `build/0.27.0.zip` avec le contenu du répertoire `assets` de chaque APK directement à la racine. Les tests des parachutes nécessitent un pilote graphique actif pour relire les transformations des instances. Le contrôle des trajectoires de caméra fonctionne aussi en mode sans affichage.

```sh
out="$PWD/build/0.27.0"
pack="$PWD/build/0.27.0.zip"
mkdir -p "$out/opening" "$out/before" "$out/dawn"
godot --audio-driver Dummy --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/check_overture.gd" -- exercise 0 touch
godot --headless --main-pack "$pack" --script "$PWD/tools/check_flights.gd" -- exercise 0 touch
CAPTURE_DIR="$out/dawn" godot --fixed-fps 24 --write-movie "$out/dawn/play.avi" --main-pack "$pack" --script "$PWD/tools/dawn_take.gd" -- exercise 0 touch trace
CAPTURE_DIR="$out/opening" godot --fixed-fps 24 --write-movie "$out/opening/play.avi" --main-pack "$pack" --script "$PWD/tools/overture_take.gd" -- exercise 0 touch trace
python3 tools/cut_window.py "$out/dawn" "$out/Du-ciel-a-la-route.mp4" --dawn
python3 tools/cut_window.py "$out/opening" "$out/Les-cinq-fronts.mp4" --montage
python3 tools/check_overture_films.py "$out" "$out"
CAPTURE_DIR="$out/before" godot --audio-driver Dummy --fixed-fps 24 --main-pack "$PWD/build/0.26.0.zip" --script "$PWD/tools/overture_take.gd" -- exercise 0 touch proof baseline
python3 tools/opening_gallery.py "$out/before" "$out/opening" "$out/Ouvertures.html"
for version in 0.26.0 0.27.0
do
  mkdir -p "$out/$version"
  CAPTURE_DIR="$out/$version" godot --audio-driver Dummy --fixed-fps 24 --main-pack "$PWD/build/$version.zip" --script "$PWD/tools/profile_opening.gd" -- exercise 0 touch
done
python3 tools/opening_cost.py "$out/0.26.0" "$out/0.27.0" "$out/Cout-rendu.csv"
# Facultatif sous Linux avec Mesa et OpenGL ES 3.0
mkdir -p "$out/gles"
MESA_GLES_VERSION_OVERRIDE=3.0 CAPTURE_DIR="$out/gles" godot --rendering-driver opengl3_es --audio-driver Dummy --fixed-fps 24 --main-pack "$pack" --script "$PWD/tools/overture_take.gd" -- exercise 0 touch proof
python3 tools/check_opening_es.py "$out/opening" "$out/gles" "$out/Rendu-ES.csv"
```

Les [compteurs de rendu](docs/cout-ouverture-0.27.0.csv) comparent un instant par région et par mode. Les voiles ajoutent un appel de dessin, les impacts en ajoutent trois. Le cadrage change en Provence. Seul un test sur appareil permettra de mesurer la fluidité.

La première prise démarre au déploiement et garde la caméra de jeu pendant le passage aux commandes. Le pilote injecte les gestes tactiles dans le moteur. Le second film réunit les trois premières secondes de chacun des cinq fronts. Le lecteur HTML compare les deux versions au même instant de la simulation. Il utilise ImageMagick pour les copies JPEG. Les films demandent FFmpeg, Python, NumPy, SciPy et Pillow.

### Tester la liaison et reproduire les films de la 0.26.0

Sous Linux, extraire le contenu de `assets` de l’APK directement à la racine de `build/0.26.0.zip`. Les commandes utilisent Godot 4.7.2, Python avec NumPy, SciPy et Pillow, et FFmpeg. La simulation de manette emploie la fonction de lecture des sticks du jeu à 30 pas par seconde. Le contrôle de sauvegarde simule la progression des objectifs principaux avant le retour et exige un répertoire utilisateur de test neuf.

```sh
out="$PWD/build/0.26.0"
pack="$PWD/build/0.26.0.zip"
mkdir -p "$out/recon" "$out/film"
CAPTURE_DIR="$out" godot --headless --main-pack "$pack" --script "$PWD/tools/check_recon.gd" -- exercise 0 touch
godot --headless --main-pack "$pack" --script "$PWD/tools/check_recon_pad.gd" -- exercise 0 touch
testdir="$(mktemp -d)"
CAPTURE_DIR="$testdir" XDG_DATA_HOME="$testdir/isolate" godot --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/check_recon_save.gd" -- touch
CAPTURE_DIR="$out/recon" godot --fixed-fps 24 --write-movie "$out/recon/play.avi" --main-pack "$pack" --script "$PWD/tools/recon_take.gd" -- exercise 0 touch trace
CAPTURE_DIR="$out/film" godot --fixed-fps 24 --write-movie "$out/film/play.avi" --main-pack "$pack" --script "$PWD/tools/barrage_take.gd" -- exercise 15 touch trace
python3 tools/cut_window.py "$out/recon" "$out/Liaison-air-sol.mp4" --recon
python3 tools/cut_window.py "$out/film" "$out/Sous-les-sapins.mp4" --barrage
python3 tools/check_recon_films.py "$out" "$out"
```

Les deux prises utilisent des gestes tactiles injectés par les pilotes de test. Le suivi automatique des pilotes reste exclu de l’APK. La piste stéréo provient du jeu. Le second mixage, en 5.1, est reconstruit à partir des sources sonores et des positions enregistrées dans le moteur.

### Reproduire la découverte et les films de la 0.25.0

Préparer `build/0.25.0.zip` en plaçant à sa racine le contenu de `assets` extrait de l’APK. Le banc de test place temporairement des obstacles pour séparer la vue de l’audition. Le relevé de la mission 01 rejoue le départ accroupi avec un tir à 1,25 s puis à 3,17 s dans un second essai. La cible marche entre ces deux instants. Le relevé donne deux exemples de partie, sans prédire le résultat de tous les tirs.

```sh
out="$PWD/build/0.25.0"
pack="$PWD/build/0.25.0.zip"
mkdir -p "$out/jeu" "$out/film"
godot --headless --main-pack "$pack" --script "$PWD/tools/check_witness.gd" -- exercise 0 touch
CAPTURE_DIR="$out" godot --headless --main-pack "$pack" --script "$PWD/tools/witness_compare.gd" -- exercise 0 touch
CAPTURE_DIR="$out/jeu" godot --fixed-fps 24 --write-movie "$out/jeu/play.avi" --main-pack "$pack" --script "$PWD/tools/witness_take.gd" -- exercise 0 touch trace
CAPTURE_DIR="$out/film" godot --fixed-fps 24 --write-movie "$out/film/play.avi" --main-pack "$pack" --script "$PWD/tools/witness_take.gd" -- exercise 0 touch trace cutaway
python3 tools/cut_window.py "$out/jeu" "$out/Le-signal.mp4" --witness
python3 tools/cut_window.py "$out/film" "$out/La-sentinelle.mp4" --witness
python3 tools/witness_mobile.py "$out/Le-signal.mp4" "$out/La-sentinelle.mp4" "$out/Signal-mobile.mp4"
python3 tools/check_witness_films.py "$out" "$out"
python3 tools/witness_report.py "$out" "$out/Patrouilles.html"
```

Le film en vue subjective emploie des gestes tactiles simulés. La prise extérieure rétablit la caméra du joueur avant chaque mise à jour de la perception. Les deux films montrent le tir couvert. Le fichier HTML compare les déplacements des six gardes de deux postes lors des deux essais, avec 23 images du tir couvert. Les deux films originaux proposent la stéréo du jeu et une piste 5.1 reconstruite hors ligne. Le montage vertical garde la stéréo de la partie.

Les outils demandent Python, NumPy, SciPy, Pillow et FFmpeg avec les filtres de texte. Le sifflet est fourni dans `sound/whistle.ogg`. Pour le synthétiser de nouveau, lancer `python3 tools/whistle.py` avant l’import Godot.

### Vérifier la lunette et reproduire les prises de la 0.24.0

Préparer deux archives dans `build` en plaçant à leur racine le contenu de `assets` des APK correspondants. Le test mécanique compare les deux représentations de la cartouche dix microsecondes de chaque côté de son insertion. Le test graphique mesure sur fond blanc l’ouverture, la position du réticule et la variation de l’ombre. Il demande un pilote graphique. Pour reprendre les essais sous Mesa, lancer Godot avec `MESA_GLES_VERSION_OVERRIDE=3.0` et `--rendering-driver opengl3_es`, puis vérifier le pilote annoncé.

```sh
out="$PWD/build/0.24.0"
pack="$PWD/build/0.24.0.zip"
mkdir -p "$out/0.23.0" "$out/0.24.0" "$out/jeu" "$out/acier" "$out/watch"
godot --headless --main-pack "$pack" --script "$PWD/tools/check_optics.gd" -- exercise 0 touch
godot --fixed-fps 24 --audio-driver Dummy --main-pack "$pack" --script "$PWD/tools/check_eyepiece.gd" -- exercise 0 touch
for v in 0.23.0 0.24.0
do
    CAPTURE_DIR="$out/$v" MESA_GLES_VERSION_OVERRIDE=3.0 godot --rendering-driver opengl3_es --fixed-fps 24 --audio-driver Dummy --main-pack "build/$v.zip" --script "$PWD/tools/bolt_take.gd" -- exercise 0 touch proof study
done
python3 tools/optics_gallery.py "$out/0.23.0" "$out/0.24.0" "$out/Oculaire.html"
```

Le comparateur utilise ImageMagick et embarque 32 paires de captures. Les deux côtés utilisent les mêmes commandes tactiles simulées. Les vues avec `proof study` ne dessinent que les instants nécessaires à la comparaison. Pour les films, rendre toutes les images avec la même version de Godot.

```sh
CAPTURE_DIR="$out/jeu" godot --fixed-fps 24 --write-movie "$out/jeu/play.avi" --main-pack "$pack" --script "$PWD/tools/bolt_take.gd" -- exercise 0 touch trace
CAPTURE_DIR="$out/acier" godot --fixed-fps 24 --write-movie "$out/acier/cut.avi" --main-pack "$pack" --script "$PWD/tools/steel.gd" -- exercise 0 touch trace
CAPTURE_DIR="$out/watch" godot --fixed-fps 24 --write-movie "$out/watch/play.avi" --main-pack "$pack" --script "$PWD/tools/air_watch.gd" -- exercise 0 touch trace
python3 tools/cut_window.py "$out/jeu" "$out/Au-clocher.mp4" --bolt
python3 tools/cut_column.py "$out/acier" "$out/Acier-et-noyer.mp4"
python3 tools/cut_window.py "$out/watch" "$out/Les-ailes-du-matin.mp4" --watch
python3 tools/check_optics_films.py "$out" "$out"
```

### Vérifier les paysages et les films de la 0.23.0

Les trois reliefs de chaque front occupent une seule texture de 4 096 × 512 pixels. Le générateur de terrain calcule le profil, l’éclairage des pentes, les zones boisées et les rochers sur une grille polaire. Les quinze profils et le bruit de brume sont fournis dans le projet. Pour les reconstruire, installer NumPy, SciPy et Pillow puis exécuter `python3 tools/relief.py` et `godot --headless --import`. La commande `python3 tools/check_relief_bake.py` recalcule les profils en mémoire et contrôle les 61 440 colonnes des silhouettes. La génération est indépendante des obstacles et du placement des personnages.

Les pentes visibles sont projetées sur trois surfaces incurvées dont les rayons de référence sont 465, 760 et 1 220 mètres. Le maillage comporte 2 304 triangles. Sa portée a nécessité de déplacer le plan de coupe lointain de 480 à 1 800 mètres. Le brouillard du fond évolue avec le temps de jeu. Il s’arrête en pause et s’éclaircit à la lunette. La lisière d’arbres fait la transition avec les derniers triangles du sol. Ces lointains sont décoratifs. Le secteur jouable conserve ses 390 mètres de côté.

Pour comparer deux versions, préparer dans `build` les fichiers `0.22.0.zip` et `0.23.0.zip` en plaçant à la racine de chaque archive le contenu du dossier `assets` de l’APK correspondant. Exécuter les deux relevés avec le même pilote et la même résolution. Le test graphique vérifie aussi la position des arbres et les dimensions des textures. Un pilote sans rendu ne permet pas ces deux contrôles. Le comparateur HTML hors ligne demande ImageMagick avec la commande `convert`.

```sh
out="$PWD/build/0.23.0"
mkdir -p "$out/0.22.0" "$out/0.23.0" "$out/film" "$out/aerial"
godot --fixed-fps 24 --audio-driver Dummy --main-pack build/0.23.0.zip --script "$PWD/tools/check_relief.gd" -- exercise 0 touch
for v in 0.22.0 0.23.0
do
  CAPTURE_DIR="$out/$v" godot --fixed-fps 24 --audio-driver Dummy --main-pack "build/$v.zip" --script "$PWD/tools/relief_views.gd" -- exercise 0 touch
done
python3 tools/compare_relief.py "$out/0.22.0" "$out/0.23.0" "$out/Comparaison.csv"
python3 tools/relief_gallery.py "$out/0.22.0" "$out/0.23.0" "$out/Comparaison.csv" "$out/Les-vallees.html"
```

Les [relevés avant](docs/horizons-0.22.0.csv) et [après](docs/horizons-0.23.0.csv) couvrent le départ de mission (0), un plan haut du village (1), la bordure nord-est (2) et le plan haut en mode Éco (3). Les trois derniers angles sont des caméras de contrôle. La [comparaison](docs/relief-0.23.0.csv) vérifie les empreintes des obstacles et de 17 689 hauteurs par carte. La variation visuelle indique la proportion de pixels des 440 premières lignes où au moins un canal change de plus de dix unités sur 255.

Pour comparer les pilotes sous Linux avec Mesa, ajouter un troisième relevé avec la même simulation et OpenGL ES 3.0. Vérifier le pilote effectif au démarrage de Godot. Les [écarts mesurés](docs/relief-es-0.23.0.csv) concernent les images sur le banc logiciel.

```sh
mkdir -p "$out/es"
CAPTURE_DIR="$out/es" MESA_GLES_VERSION_OVERRIDE=3.0 godot --rendering-driver opengl3_es --fixed-fps 24 --audio-driver Dummy --main-pack build/0.23.0.zip --script "$PWD/tools/relief_views.gd" -- exercise 0 touch
python3 tools/check_relief_es.py "$out/0.23.0" "$out/es" "$out/Rendu-ES.csv"
```

La prise des cinq vallées ajoute une marche au début et à la fin de chaque plan avec l’option `roam`. Les deux pilotes reproduisent des gestes tactiles dans le moteur. Les prises complètes nécessitent le mode d’enregistrement à 24 images par seconde pour la synchronisation audio.

```sh
CAPTURE_DIR="$out/aerial" godot --write-movie "$out/aerial/play.avi" --fixed-fps 24 --main-pack build/0.23.0.zip --script "$PWD/tools/skyline_take.gd" -- exercise 0 touch trace roam
CAPTURE_DIR="$out/film" godot --write-movie "$out/film/play.avi" --fixed-fps 24 --main-pack build/0.23.0.zip --script "$PWD/tools/barrage_take.gd" -- exercise 15 touch trace
python3 tools/cut_window.py "$out/aerial" "$out/Les-cinq-vallees.mp4" --fronts
python3 tools/cut_window.py "$out/film" "$out/Sous-les-sapins.mp4" --barrage
python3 tools/check_barrage_films.py "$out/film" "$out/aerial" "$out/Sous-les-sapins.mp4" "$out/Les-cinq-vallees.mp4"
```

### Vérifier le survol et reproduire les prises de la 0.22.0

Les trois maillages sont fournis dans le projet. Pour les reconstruire, exécuter `godot --headless --script tools/forge_plane.gd`. Le script produit 5 880, 1 512 et 584 triangles par appareil. Les seuils utilisent la taille projetée d’une envergure de 12,4 m à une hauteur de référence de 720 pixels. La montée en détail se fait à 125 puis 315 pixels. La descente se fait à 280 puis 108 pixels. Cette différence évite de changer sans cesse de modèle près d’un seuil. Le mode Éco relève ces seuils de 25 % pour le modèle lointain et de 28 % pour le modèle proche.

Les 32 [comparaisons de contours](docs/contours-0.22.0.csv) isolent le fuselage et les ailes sur fond noir dans huit directions, à quatre tailles. La dernière colonne donne la fraction de la surface commune aux deux silhouettes par rapport à leur union. Le test exclut les effets transparents, l’hélice et les variations d’éclairage.

```sh
out="$PWD/build/0.22.0"
mkdir -p "$out/film" "$out/watch" "$out/after"
godot --headless --script tools/check_wake.gd -- exercise 0 touch
godot --headless --script tools/check_barrage.gd -- exercise 0 touch
CAPTURE_DIR="$out" godot --fixed-fps 24 --audio-driver Dummy --script tools/air_outline.gd
CAPTURE_DIR="$out/after" godot --fixed-fps 24 --audio-driver Dummy --script tools/profile_barrage.gd -- exercise 0 touch
python3 tools/compare_flyover.py docs/salve-0.21.0.csv "$out/after/Barrage.csv" "$out/Comparaison.csv"
```

Pour une comparaison sur une autre machine, refaire aussi le relevé de référence avec les ressources de la 0.21.0 et le même moteur. Le script vérifie que la scène sans survol a une charge identique dans les deux relevés. Voir les [mesures de la 0.22.0](docs/salve-0.22.0.csv) et la [comparaison des 30 vues](docs/comparaison-survol-0.22.0.csv). Les compteurs portent sur les primitives et appels de dessin soumis au moteur. Ils ne mesurent ni le temps processeur, ni le coût des pixels transparents, ni la cadence sur téléphone.

Les deux pilotes emploient des événements tactiles à partir du point de départ de la mission. Le premier détruit la radio puis recharge et avance. Le second court vers la droite puis suit un avion à la lunette. Le calcul qui pilote le suivi est limité aux outils de test, exclus de l’APK.

```sh
CAPTURE_DIR="$out/film" godot --write-movie "$out/film/play.avi" --fixed-fps 24 --script tools/barrage_take.gd -- exercise 15 touch trace
CAPTURE_DIR="$out/watch" godot --write-movie "$out/watch/play.avi" --fixed-fps 24 --script tools/air_watch.gd -- exercise 0 touch trace
python3 tools/cut_window.py "$out/film" "$out/Entre-les-salves.mp4" --barrage
python3 tools/cut_window.py "$out/watch" "$out/Les-ailes-du-matin.mp4" --watch
python3 tools/check_air_films.py "$out/film" "$out/watch" "$out/Entre-les-salves.mp4" "$out/Les-ailes-du-matin.mp4"
```

Pour contrôler les mêmes plans avec le pilote OpenGL ES de Godot, garder les deux prises ci-dessus et rejouer les gestes en mode de contrôle. Les commandes suivantes visent Linux avec Mesa. Enlever la variable `MESA_GLES_VERSION_OVERRIDE` pour utiliser la version ES proposée par le pilote. Vérifier la version effectivement annoncée par Godot.

```sh
mkdir -p "$out/es-air_watch" "$out/es-barrage_take"
CAPTURE_DIR="$out/es-air_watch" MESA_GLES_VERSION_OVERRIDE=3.0 godot --rendering-driver opengl3_es --fixed-fps 24 --audio-driver Dummy --script tools/air_watch.gd -- exercise 0 touch proof
CAPTURE_DIR="$out/es-barrage_take" MESA_GLES_VERSION_OVERRIDE=3.0 godot --rendering-driver opengl3_es --fixed-fps 24 --audio-driver Dummy --script tools/barrage_take.gd -- exercise 15 touch proof
python3 tools/compare_air_drivers.py "$out" "$out/Rendu-ES.csv"
```

Les deux pilotes rejouent chaque étape de la simulation et limitent le rendu à certains instants en mode `proof`. Les effets liés au temps du moteur peuvent donc différer. Pour chacune des 40 paires, le contrôle tolère un écart absolu moyen de cinq unités par canal sur 255 et au maximum 5 % de pixels présentant un écart supérieur à 32 dans un canal. Cette vérification permet de repérer un défaut majeur de rendu sur le banc logiciel. Des essais sur GPU de téléphone restent nécessaires.

### Vérifier la carte et les deux prises de la 0.21.0

Le script de relevé lit les hauteurs, les courbes des routes, les plantations et les volumes de collision des cinq régions. Les fonds sont livrés dans le dépôt. Après un changement de terrain, les commandes suivantes les régénèrent avec NumPy, SciPy et Pillow.

```sh
survey=$(mktemp -d)
CAPTURE_DIR="$survey" godot --headless --script tools/chart_survey.gd
python3 tools/charts.py "$survey"
godot --headless --import
```

Les [mesures de rendu de la carte](docs/carte-0.21.0.csv) comparent les appels de dessin et les primitives pour la même carte avec ou sans le monde 3D en arrière-plan, puis au retour en jeu. Le pilote vérifie les trajets sur grille puis examine les segments tous les 25 cm au maximum avec les dimensions de collision du joueur. La variante graphique capture trois formats d’écran. Le dernier essai relance le jeu trois fois dans un dossier de sauvegarde isolé.

```sh
out="$PWD/build/0.21.0"
mkdir -p "$out/maps" "$out/film" "$out/trail"
godot --headless --script tools/check_chart.gd -- exercise 0 touch
CAPTURE_DIR="$out/maps" godot --fixed-fps 24 --audio-driver Dummy --script tools/check_chart.gd -- exercise 0 touch pictures
CAPTURE_DIR="$out" godot --fixed-fps 24 --audio-driver Dummy --script tools/chart_cost.gd -- exercise 0 touch
profile=$(mktemp -d)
for mode in mark clear check; do
  XDG_DATA_HOME="$profile" godot --headless --script tools/check_chart_save.gd -- "$mode"
done
```

Les pilotes injectent des gestes dans le jeu. Celui de Normandie reprend les commandes tactiles de la mission 01 et celui des Vosges simule les boutons et l’inclinaison des sticks pour suivre la flèche. Le joueur contrôle lui-même sa marche et sa visée dans l’APK. Les pilotes de test sont exclus du paquet Android.

```sh
CAPTURE_DIR="$out/film" godot --write-movie "$out/film/play.avi" --fixed-fps 24 --script tools/chart_take.gd -- exercise 0 touch trace
CAPTURE_DIR="$out/trail" godot --write-movie "$out/trail/play.avi" --fixed-fps 24 --script tools/wayfarer.gd -- exercise 10 trace
python3 tools/cut_window.py "$out/film" "$out/Le-repere.mp4" --chart
python3 tools/cut_window.py "$out/trail" "$out/Le-detour.mp4" --trail
python3 tools/check_chart_films.py "$out/film" "$out/trail" "$out/Le-repere.mp4" "$out/Le-detour.mp4"
```

Pour employer les ressources du paquet signé, extraire son répertoire `assets/`, créer un ZIP dont la racine contient directement `project.binary`, puis ajouter `--main-pack chemin/vers/assets.zip` aux commandes Godot de validation et de prise, avec le chemin absolu vers chaque script. Il s’agit d’une exécution sur ordinateur. La compatibilité du pilote de manette Android et les performances sur appareil restent à vérifier.

### Reproduire les salves et la musique en 0.20.0

Sous Linux avec Godot 4.7.2, OpenGL, zip, unzip, FFmpeg, Python 3.10+, NumPy, SciPy et Pillow. Utiliser une copie locale du paquet signé. Le test de logique vérifie les deux niveaux de détail et la propagation pour un auditeur immobile. Les deux films emploient des événements tactiles simulés. Dans le premier, le pilote suit la radio à partir de la position de déploiement de la mission 16. Le second enchaîne cinq départs de mission. La visée automatique de ces essais appartient uniquement aux scripts de capture.

```sh
out="$PWD/build/0.20.0"
mkdir -p "$out/film" "$out/aerial" "$out/music"
unzip -qo "$out.apk" 'assets/*' -d "$out"
(cd "$out/assets" && zip -q -0 -r "$out/pack.zip" .)
godot --headless --main-pack "$out/pack.zip" --script "$PWD/tools/check_barrage.gd" -- exercise 0 touch
CAPTURE_DIR="$out" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$out/pack.zip" --script "$PWD/tools/profile_barrage.gd" -- exercise 0 touch
CAPTURE_DIR="$out/film" godot --write-movie "$out/film/play.avi" --fixed-fps 24 --main-pack "$out/pack.zip" --script "$PWD/tools/barrage_take.gd" -- exercise 15 touch trace
CAPTURE_DIR="$out/aerial" godot --write-movie "$out/aerial/play.avi" --fixed-fps 24 --main-pack "$out/pack.zip" --script "$PWD/tools/skyline_take.gd" -- exercise 0 touch trace
python3 tools/cut_window.py "$out/film" "$out/Sous-la-salve.mp4" --barrage
python3 tools/cut_window.py "$out/aerial" "$out/Partitions.mp4" --fronts
python3 tools/check_barrage_films.py "$out/film" "$out/aerial" "$out/Sous-la-salve.mp4" "$out/Partitions.mp4"
godot --resolution 160x90 --write-movie "$out/music/play.avi" --fixed-fps 12 --main-pack "$out/pack.zip" --script "$PWD/tools/listen.gd" -- exercise 0 touch
python3 tools/music_suite.py "$out/music/play.avi" "$out/Cinq-fronts.m4a"
```

Le fichier musical isole le mixeur de Godot et fait défiler des états de patrouille simulés. Ses cinq chapitres de 48 secondes passent de l’introduction au calme, puis au soupçon, au contact, à la recherche et au retour. Le générateur des nouvelles parties et des deux sons de la salve est dans `tools/fronts.py`. Les fichiers Ogg sont inclus dans le dépôt. Le mixage 5.1 des films utilise les positions exportées par le moteur. La stéréo vient de l’enregistrement du jeu, avec ajustement du niveau et de la synchronisation.

Consulter les [20 vues de référence](docs/rendu-0.20.0.csv) et les [30 mesures pendant les salves](docs/salve-0.20.0.csv). La seconde série compare la même scène avec la formation et ses effets visibles, puis masqués.

### Reproduire les survols et la transition en 0.19.0

Avec Godot 4.7.2 sur ordinateur, un affichage OpenGL, zip, unzip, FFmpeg et les dépendances Python indiquées ci-dessous, partir du paquet Android local. Le premier pilote envoie les gestes tactiles depuis le départ de la mission 01. Le deuxième place le joueur au dernier objectif des missions 01, 08, 12, 18 et 24 et prélève deux passages de 36 images par région. Le mixage 5.1 des films est calculé hors ligne à partir des positions des sources. L’APK ne contient ni ces films ni les pilotes de test.

```sh
out="$PWD/build/0.19.0"
mkdir -p "$out/ui" "$out/film" "$out/aerial" "$out/photos"
unzip -qo "$out.apk" 'assets/*' -d "$out"
(cd "$out/assets" && zip -q -0 -r "$out/pack.zip" .)
godot --headless --main-pack "$out/pack.zip" --script "$PWD/tools/check_epilogue.gd" -- exercise 0 touch
CAPTURE_DIR="$out/ui" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$out/pack.zip" --script "$PWD/tools/check_return_ui.gd" -- exercise 5 touch
CAPTURE_DIR="$out" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$out/pack.zip" --script "$PWD/tools/flight_stills.gd" -- exercise 0 touch counts
save_test=$(mktemp -d)
XDG_DATA_HOME="$save_test" godot --headless --main-pack "$out/pack.zip" --script "$PWD/tools/check_return_save.gd" -- leave
XDG_DATA_HOME="$save_test" godot --headless --main-pack "$out/pack.zip" --script "$PWD/tools/check_return_save.gd" -- resume
CAPTURE_DIR="$out/film" godot --write-movie "$out/film/play.avi" --fixed-fps 24 --main-pack "$out/pack.zip" --script "$PWD/tools/return_take.gd" -- exercise 0 touch trace
CAPTURE_DIR="$out/aerial" godot --write-movie "$out/aerial/play.avi" --fixed-fps 24 --main-pack "$out/pack.zip" --script "$PWD/tools/five_flights.gd" -- exercise 0 touch trace
python3 tools/cut_window.py "$out/film" "$out/Retour-de-mission.mp4" --return-flight
python3 tools/cut_window.py "$out/aerial" "$out/Les-cinq-fronts.mp4" --montage
python3 tools/check_return_films.py "$out/film" "$out/aerial" "$out/Retour-de-mission.mp4" "$out/Les-cinq-fronts.mp4"
CAPTURE_DIR="$out/photos" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$out/pack.zip" --script "$PWD/tools/check_album.gd" -- exercise 0 touch
python3 tools/handbook.py "$out/Carnet.html" --prints "$out/photos"
```

Le générateur du monoplan se trouve dans `tools/forge_plane.gd`, celui des champs dans `tools/parcels.py` et celui du bruit de moteur dans `tools/flypast.py`. Les ressources précalculées font partie des sources. Les champs et les sillons modifient l’apparence du sol sans changer les abris ni les voies de circulation. Voir les [mesures de rendu sur vingt cadrages](docs/rendu-0.19.0.csv) et les [quarante mesures des séquences de fin](docs/survols-0.19.0.csv).

### Reproduire l’album et les deux missions filmées en 0.18.0

Ces essais utilisent Godot 4.7.2 sur ordinateur avec un affichage OpenGL, les ressources extraites du paquet signé, FFmpeg, Python 3.10 ou plus récent, NumPy, SciPy et Pillow. Le contrôle des 25 photos place la caméra près des sujets. Les prises de Normandie et de Provence partent du déploiement normal et utilisent les événements tactiles du jeu. Le suivi automatique de la cible appartient uniquement aux pilotes de test.

```sh
out="$PWD/build/0.18.0"
mkdir -p "$out/photos" "$out/ui" "$out/largages" "$out/route" "$out/colis"
unzip -qo "$out.apk" 'assets/*' -d "$out"
(cd "$out/assets" && zip -q -0 -r "$out/pack.zip" .)
CAPTURE_DIR="$out/photos" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$out/pack.zip" --script "$PWD/tools/check_album.gd" -- exercise 0 touch
CAPTURE_DIR="$out/ui" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$out/pack.zip" --script "$PWD/tools/check_roll_ui.gd" -- exercise 5 touch
CAPTURE_DIR="$out/largages" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$out/pack.zip" --script "$PWD/tools/check_air_photos.gd" -- exercise 3 touch
python3 tools/handbook.py "$out/Carnet.html" --prints "$out/photos"
CAPTURE_DIR="$out/route" godot --fixed-fps 24 --write-movie "$out/route/play.avi" --main-pack "$out/pack.zip" --script "$PWD/tools/photo_take.gd" -- exercise 0 touch trace
CAPTURE_DIR="$out/colis" godot --fixed-fps 24 --write-movie "$out/colis/play.avi" --main-pack "$out/pack.zip" --script "$PWD/tools/air_photo.gd" -- exercise 5 touch trace
python3 tools/cut_window.py "$out/route" "$out/Reconnaissance.mp4" --diversion
python3 tools/cut_window.py "$out/colis" "$out/Le-largage.mp4" --airdrop
python3 tools/check_photo_films.py "$out/route" "$out/colis" "$out/Reconnaissance.mp4" "$out/Le-largage.mp4"
```

Pour vérifier sous Linux qu’un tirage survit au redémarrage, utiliser un répertoire neuf. Le premier processus déclenche l’obturateur. Le second relit le cliché et capture la page de l’album. Le pilote vérifie que le dossier de données est isolé avant d’écrire.

```sh
essai=$(mktemp -d)
mkdir -p "$essai/data"
for etape in expose restore; do
    XDG_DATA_HOME="$essai/data" CAPTURE_DIR="$essai" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$out/pack.zip" --script "$PWD/tools/air_photo.gd" -- "$etape" 5 touch proof
done
```

### Reproduire la diversion et ses deux films en 0.17.0

Utiliser Godot 4.7.2 avec un affichage OpenGL, FFmpeg, Python 3.10 ou plus récent, NumPy, SciPy et Pillow. Le premier film enregistre 18 secondes de jeu en exercice, depuis le point de départ. Le second place la caméra près de la sentinelle pendant neuf secondes. Les acteurs suivent leurs décisions dans la simulation. Ce film de présentation n’est pas une caméra jouable. La stéréo est enregistrée dans le moteur et la piste 5.1 est construite hors ligne.

```sh
out="$PWD/build/0.17.0"
mkdir -p "$out/jeu" "$out/gardes"
unzip -qo "$out.apk" 'assets/*' -d "$out"
(cd "$out/assets" && zip -q -0 -r "$out/pack.zip" .)
godot --headless --main-pack "$out/pack.zip" --script "$PWD/tools/check_diversion.gd" -- exercise 0 touch
CAPTURE_DIR="$out/jeu" godot --fixed-fps 24 --write-movie "$out/jeu/play.avi" --main-pack "$out/pack.zip" --script "$PWD/tools/diversion_take.gd" -- exercise 0 touch trace
python3 tools/cut_window.py "$out/jeu" "$out/Galet.mp4" --diversion
CAPTURE_DIR="$out/gardes" godot --fixed-fps 24 --write-movie "$out/gardes/play.avi" --main-pack "$out/pack.zip" --script "$PWD/tools/watch_take.gd" -- exercise 0 touch trace
python3 tools/cut_window.py "$out/gardes" "$out/Sentinelles.mp4" --patrol
python3 tools/check_decoy_films.py "$out/jeu" "$out/gardes" "$out/Galet.mp4" "$out/Sentinelles.mp4"
CAPTURE_DIR="$out" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$out/pack.zip" --script "$PWD/tools/diversion_map.gd" -- exercise 0 touch
python3 tools/diversion_report.py "$out" "$out/jeu" "$out/Trajectoires.html"
```

Ouvrir le rapport hors ligne dans un navigateur. Le trait doré retrace la réaction du garde. Le cercle blanc indique sa position dans une seconde simulation sans lancer. Les deux simulations utilisent les mêmes mouvements du joueur et les mêmes angles de caméra. Ce plan de contrôle reste extérieur à l’application. Pour régénérer les trois sons du galet, lancer `python3 tools/pebbles.py` puis réimporter le projet.

### Comparer deux versions du fusil

Pour reproduire les mesures, utiliser les deux APK locaux de confiance, Godot 4.7.2 avec un affichage OpenGL, Python 3, zip, unzip et FFmpeg. La boucle charge les ressources de chaque APK dans le même moteur de bureau à résolution identique. Elle ne lance pas l’activité Android.

```sh
for version in 0.15.0 0.16.0; do
    out="$PWD/build/$version"
    mkdir -p "$out"
    unzip -qo "$out.apk" 'assets/*' -d "$out"
    (cd "$out/assets" && zip -q -0 -r "$out/pack.zip" .)
    CAPTURE_DIR="$out" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$out/pack.zip" --script "$PWD/tools/profile_fronts.gd" -- exercise 0 touch
    CAPTURE_DIR="$out" godot --headless --main-pack "$out/pack.zip" --script "$PWD/tools/layout_audit.gd" -- exercise 0 touch
    mkdir -p "$out/fusil"
    CAPTURE_DIR="$out/fusil" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$out/pack.zip" --script "$PWD/tools/bolt_take.gd" -- exercise 0 touch proof
done
cmp build/0.15.0/layout.bin build/0.16.0/layout.bin
python3 tools/compare_fronts.py build/0.15.0 build/0.16.0 build/Comparatif.html --versions 0.15.0 0.16.0 --bolt build/0.15.0/fusil build/0.16.0/fusil
```

Le rapport hors ligne réunit 30 paires d’images du même geste et 20 paires de vues des cinq cartes. Choisir le moment de la séquence puis faire glisser la séparation sur le gant ou la lunette. Les compteurs sont relevés après trois images au même point de vue. Dans `profile.json`, chaque ligne contient le cadrage, les appels de dessin, les primitives, les objets rendus et les nœuds présents dans la scène.

### Reproduire les prises de la 0.16.0

« Clocher » part du point de départ de la mission 01 en exercice. Après le déploiement, le pilote simule les touches et les glissements d’un joueur. « Acier et noyer » met en scène l’arme sur les cinq cartes avec des caméras et des gestes dirigés pour le film. Ces deux prises utilisent les ressources du paquet préparé ci-dessus. Installer NumPy, SciPy et Pillow. Le montage compare le début des détonations stéréo aux événements du jeu et corrige une éventuelle avance du son quand les attaques sont nettes. Le dernier test compare les MP4 à 43 images du moteur et vérifie que les trois tirs coïncident avec les deux pistes à 12 ms près. Les films proposent la stéréo et une piste 5.1 mixée hors ligne.

```sh
out="$PWD/build/0.16.0"
mkdir -p "$out/jeu" "$out/acier"
CAPTURE_DIR="$out/jeu" godot --fixed-fps 24 --write-movie "$out/jeu/play.avi" --main-pack "$out/pack.zip" --script "$PWD/tools/bolt_take.gd" -- exercise 0 touch trace
python3 tools/cut_window.py "$out/jeu" "$out/Clocher.mp4" --bolt
CAPTURE_DIR="$out/acier" godot --fixed-fps 24 --write-movie "$out/acier/cut.avi" --main-pack "$out/pack.zip" --script "$PWD/tools/steel.gd" -- exercise 0 touch trace
python3 tools/cut_column.py "$out/acier" "$out/Acier-et-noyer.mp4"
python3 tools/check_takes.py "$out/jeu" "$out/acier" "$out/Clocher.mp4" "$out/Acier-et-noyer.mp4"
```

### Modifier le modèle du fusil

Les maillages prêts à charger sont dans `art/weapon`. La régénération est facultative. Installer NumPy, SciPy et Pillow, puis lancer les commandes depuis la racine. Le premier script produit le veinage, les marques d’usinage, le grain du cuir et les inscriptions dans quatre canaux d’une image. Le second regroupe les pièces définies dans `armory.gd` en sept maillages par niveau de détail. Les coordonnées UV codent les poids de flexion des doigts, UV2 identifie la finition et le doigt.

```sh
python3 tools/patina.py
godot --headless --script tools/forge.gd
godot --headless --script tools/check_rig.gd -- exercise 0 touch
```

### Tester les vitrages et reproduire les films de la 0.15.0

Le test de luminosité compare la même fenêtre à sa voisine avant et après extinction, lors du changement de détail, puis à la remise à zéro. Il a besoin d’un affichage OpenGL. Le film de la mission 16 commence à un point choisi pour cadrer la maison. Après ce placement, le pilote envoie uniquement des événements tactiles. Le deuxième film suit cinq travellings sur les cartes du jeu. Le son du moteur est stéréo. La piste 5.1 des films est mixée hors ligne à partir des événements enregistrés.

```sh
out="$PWD/build/0.15.0"
mkdir -p "$out/lumiere" "$out/mission16" "$out/rues"
godot --headless --main-pack "$out/pack.zip" --script "$PWD/tools/check_houses.gd" -- exercise 0 touch
CAPTURE_DIR="$out/lumiere" godot --fixed-fps 24 --audio-driver Dummy --main-pack "$out/pack.zip" --script "$PWD/tools/check_blackout.gd" -- exercise 15 touch
CAPTURE_DIR="$out/mission16" godot --fixed-fps 24 --write-movie "$out/mission16/play.avi" --main-pack "$out/pack.zip" --script "$PWD/tools/window_take.gd" -- exercise 15 touch trace
python3 tools/cut_window.py "$out/mission16" "$out/Mission-16.mp4"
CAPTURE_DIR="$out/rues" godot --fixed-fps 24 --write-movie "$out/rues/cut.avi" --main-pack "$out/pack.zip" --script "$PWD/tools/villages.gd" -- exercise 0 touch trace
python3 tools/cut_column.py "$out/rues" "$out/Cinq-villages.mp4"
```

### Refaire les camions et le verre

Les ressources sont incluses dans le dépôt. Pour les reconstruire, utiliser NumPy, SciPy, FFmpeg et Godot 4.7.2. Le générateur dessine la carrosserie en mètres, calcule l’occlusion de proximité et enregistre les trois maillages intermédiaires dans `build/`. Le second script les convertit au format Godot. Les impacts utilisent le modèle détaillé quelle que soit la distance.

```sh
python3 tools/lorry.py
godot --headless --script tools/pack_lorry.gd
python3 tools/splinter.py
godot --headless --import
CAPTURE_DIR="$PWD/build" godot --headless --script tools/check_convoy.gd -- exercise 0 touch
```

### Filmer le pare-brise et les cinq fronts

La première prise part de la mission 01 et reproduit les entrées tactiles. La seconde utilise une caméra de tournage au voisinage de cinq véhicules déjà en place. Les commandes suivantes utilisent le paquet extrait plus haut. Chaque vidéo propose la stéréo du jeu et une piste 5.1 calculée hors ligne.

```sh
out="$PWD/build/0.14.0"
mkdir -p "$out/verre" "$out/colonne"
CAPTURE_DIR="$out/verre" godot --fixed-fps 24 --write-movie "$out/verre/play.avi" --main-pack "$out/pack.zip" --script "$PWD/tools/road_take.gd" -- exercise 0 touch trace
python3 tools/film_surround.py "$out/verre/sound.jsonl" "$out/verre/surround.wav"
ffmpeg -i "$out/verre/play.avi" -i "$out/verre/surround.wav" -map 0:v -map 0:a -map 1:a -t 9 -vf fade=out:st=8.58:d=0.42 -af afade=t=out:st=8.58:d=0.42,volume=-4.2dB -c:v libx264 -crf 18 -pix_fmt yuv420p -c:a aac -b:a:0 192k -b:a:1 448k "$out/Pare-brise.mp4"
CAPTURE_DIR="$out/colonne" godot --fixed-fps 24 --write-movie "$out/colonne/cut.avi" --main-pack "$out/pack.zip" --script "$PWD/tools/column.gd" -- exercise 0 touch trace
python3 tools/cut_column.py "$out/colonne" "$out/Cinq-fronts.mp4"
```

### Filmer la mission 17

Le script place le joueur accroupi à 27 mètres de la patrouille, suit un garde, utilise la lunette puis tire. Il vérifie le chargeur, la chute et la survie du joueur. Cette prise couvre une partie de la mission. Pour lire les deux bandes son du film, choisir la piste stéréo du jeu ou le mixage 5.1 reconstruit hors ligne. Ce dernier nécessite NumPy et SciPy pour sa génération.

```sh
out="$PWD/build/0.13.0"
CAPTURE_DIR="$out" godot --fixed-fps 24 --write-movie "$out/play.avi" --main-pack "$out/pack.zip" --script "$PWD/tools/patrol_take.gd" -- exercise 16 touch trace
python3 tools/film_surround.py "$out/sound.jsonl" "$out/surround.wav"
ffmpeg -i "$out/play.avi" -i "$out/surround.wav" -map 0:v -map 0:a -map 1:a -t 8 -vf fade=out:st=7.58:d=0.42 -af afade=t=out:st=7.58:d=0.42,volume=-3dB -c:v libx264 -crf 18 -pix_fmt yuv420p -c:a aac -b:a:0 192k -b:a:1 448k "$out/Patrouille.mp4"
```

Pour refaire le plan d’étude de profil, remplacer `--audio-driver Dummy` dans la commande de `stride_view.gd` par `--write-movie "$out/marche/profil.avi"` et retirer `proof`. Le script impose le même déplacement aux deux squelettes pendant 72 images puis déclenche la chute. Les 112 premières images constituent la séquence. Le son de l’équipement se régénère avec `python3 tools/kit.py`, NumPy, SciPy et FFmpeg.

### Refaire les maillages des gardes

Les quatre ressources de la patrouille sont déjà incluses dans `art/`. Pour les régénérer après modification des formes, installer NumPy et lancer ces commandes depuis le dépôt. Le générateur calcule les courbes et les couleurs des pièces en millimètres, puis le convertisseur écrit les sommets en mètres et leurs liens avec les articulations de `sentry.gd`. Les fichiers intermédiaires restent dans `build/`.

```sh
python3 tools/infantry.py
godot --headless --script tools/pack_infantry.gd
godot --headless --import
godot --headless --script tools/check_detail.gd -- exercise 0 touch
```

### Valider et filmer le poste radio

Les commandes suivantes vérifient les cinq régions puis rendent le poste dans les Ardennes. Le gros plan de six secondes utilise une caméra de test, sans interface. La simulation passe par le même tir et la même validation d’objectif qu’en jeu. Pour reproduire le film avec le joueur et l’interface, voir *Examiner les impacts et filmer la mission 16*.

```sh
godot --headless --script tools/check_radio.gd -- exercise 0 touch
godot --fixed-fps 24 --audio-driver Dummy --script tools/check_radio.gd -- exercise 0 touch
mkdir -p build/poste
CAPTURE_DIR="$PWD/build/poste" godot --fixed-fps 24 --audio-driver Dummy --script tools/profile_radio.gd -- exercise 15 touch
CAPTURE_DIR="$PWD/build/poste" godot --fixed-fps 24 --write-movie "$PWD/build/poste/plan.avi" --script tools/radio_take.gd -- exercise 15 touch trace
ffmpeg -i build/poste/plan.avi -t 6 -vf 'fade=out:st=5.64:d=0.36' -af 'volume=-3dB,afade=t=out:st=5.64:d=0.36' -c:v libx264 -crf 17 -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart build/Court-circuit.mp4
```

Pour comparer deux prises de *Sur le fil* de 406 images chacune, à 24 images par seconde, placer chaque film dans le dossier de sa version. Le lecteur hors ligne réunit six paires d’images et un extrait du son de panne.

```sh
python3 tools/relay_review.py build/0.11.0/Sur-le-fil.mp4 build/0.12.0/Sur-le-fil.mp4 build/Avant-apres.html
```

Les textures et le son sont déjà fournis. Pour les régénérer, installer NumPy, SciPy, Pillow et FFmpeg, lancer `python3 tools/relay.py` à la racine du projet puis `godot --headless --import`. Le modèle est un appareil fictif. Les fragments sont décoratifs et le rebond suppose un sol localement plat.

### Examiner les impacts et filmer la mission 16

Les tests simulent les tirs depuis des positions fixes et contrôlent les surfaces touchées. La galerie compare quatre instants par matière. Son lecteur permet d’écouter le son mono isolé. Le générateur des cinq sons demande NumPy et FFmpeg. Les sons sont déjà dans le dépôt.

```sh
godot --headless --script tools/check_impacts.gd -- exercise 0 touch
mkdir -p build/surfaces build/impacts build/mission
CAPTURE_DIR="$PWD/build/surfaces" godot --fixed-fps 24 --audio-driver Dummy --script tools/surfaces.gd -- exercise 0 touch
python3 tools/surfaces.py build/surfaces build/Matieres.html
CAPTURE_DIR="$PWD/build/impacts" godot --write-movie "$PWD/build/impacts/essai.avi" --fixed-fps 24 --script tools/impact_run.gd -- exercise 15 touch trace
CAPTURE_DIR="$PWD/build/mission" godot --write-movie "$PWD/build/mission/scene.avi" --fixed-fps 24 --script tools/touch_run.gd -- exercise 15 touch cinema trace
python3 tools/film_surround.py build/mission/sound.jsonl build/mission/mix.wav
ffmpeg -i build/mission/scene.avi -i build/mission/mix.wav -map 0:v -map 0:a -map 1:a -t 16.91667 -c:v libx264 -crf 18 -pix_fmt yuv420p -c:a aac -b:a:0 192k -b:a:1 448k -movflags +faststart build/Sur-le-fil.mp4
```

Le premier film commence à proximité du poste. La caméra de test vise le bois, le métal puis la neige sur 180 images. Le second suit le départ normal de *Sur le fil*. Après 190 images d’introduction, le pilote reproduit des gestes tactiles sur les commandes du jeu pendant 216 images. Les pilotes de capture sont exclus de l’APK. Le 5.1 est un mixage pour le film à partir des événements audio. Le rendu mobile reste stéréo.

### Filmer la patrouille en Provence

Le premier essai reproduit 167 événements tactiles sur 14,5 secondes. Le pilote de test calcule ses glissements à partir de la position de l’objectif. Le second démarre le joueur à environ 15 m de l’officier pour observer les états Soupçon et Repéré, puis la riposte. Ce point de départ appartient uniquement à l’essai. L’IA normale décide du tir. Les deux scripts sont exclus du paquet Android.

```sh
mkdir -p build
CAPTURE_DIR="$PWD/build" godot --write-movie "$PWD/build/cigales.avi" --fixed-fps 24 --script tools/touch_run.gd -- exercise 8 touch trace
python3 tools/film_surround.py build/sound.jsonl build/cigales.wav
ffmpeg -i build/cigales.avi -t 14.5 -vf 'fade=out:st=14.12:d=0.38' -af 'volume=-2dB,afade=t=out:st=14.12:d=0.38' -c:v libx264 -crf 18 -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart build/Cigales.mp4
ffmpeg -i build/Cigales.mp4 -i build/cigales.wav -map 0:v -map 1:a -t 14.5 -c:v copy -af volume=-2dB -c:a aac -b:a 448k -movflags +faststart build/Cigales-5.1.mp4
godot --write-movie "$PWD/build/contact.avi" --fixed-fps 24 --script tools/contact.gd -- exercise 8
ffmpeg -i build/contact.avi -t 5.5 -vf 'fade=out:st=5.2:d=0.3' -af 'volume=-2dB,afade=t=out:st=5.2:d=0.3' -c:v libx264 -crf 18 -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart build/Contact.mp4
```

### Essais tactiles dans les Ardennes et les Vosges

Pour filmer *Sur le fil* dans les Ardennes, utilisez `exercise 15 touch trace` et nommez les fichiers de sortie `hiver` dans les commandes ci-dessous. Le test vérifie la destruction du poste radio, le passage à la sacoche et le retour à cinq cartouches. Le parcours suivant reste disponible dans les Vosges.

Avec un affichage OpenGL, le premier script vérifie les zones tactiles sur trois formats, en vue libre et à la lunette. Le deuxième joue le début de *Lisière noire*. Il simule des doigts sur les boutons et calcule ses glissements à partir de la position de la cible. Cette automatisation reste dans le script de test, exclu de l’APK. Le mode `exercise` utilise les réglages par défaut et laisse la sauvegarde intacte.

```sh
mkdir -p build
CAPTURE_DIR="$PWD/build" godot --fixed-fps 24 --audio-driver Dummy --script tools/check_layout.gd -- exercise 10 touch
CAPTURE_DIR="$PWD/build" godot --write-movie "$PWD/build/vosges.avi" --fixed-fps 24 --script tools/touch_run.gd -- exercise 10 touch trace
python3 tools/film_surround.py build/sound.jsonl build/vosges.wav
ffmpeg -i build/vosges.avi -t 11 -vf 'fade=out:st=10.62:d=0.38' -af 'volume=-2dB,afade=t=out:st=10.62:d=0.38' -c:v libx264 -crf 18 -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart build/Vosges.mp4
ffmpeg -i build/Vosges.mp4 -i build/vosges.wav -map 0:v -map 1:a -t 11 -c:v copy -af volume=-2dB -c:a aac -b:a 448k -movflags +faststart build/Vosges-5.1.mp4
```

Le premier MP4 conserve le son stéréo du moteur. Le second emploie le mixage 5.1 calculé après capture. Chaque enregistrement avec `trace` remplace le fichier `sound.jsonl` dans le dossier de sortie.

### Captures reproductibles

Dans une session avec affichage OpenGL, ces commandes produisent les plans du moteur. L’index commence à zéro. Le scénario de prise de vue est distinct des commandes du joueur.

```sh
mkdir -p build
CAPTURE_DIR="$PWD/build" godot --fixed-fps 30 -- stills 15 touch
CAPTURE_DIR="$PWD/build" godot --audio-driver Dummy --fixed-fps 24 --script tools/survey.gd -- survey 0 touch
CAPTURE_DIR="$PWD/build" godot --audio-driver Dummy --fixed-fps 24 --script tools/check_handover.gd -- touch
CAPTURE_DIR="$PWD/build" godot --audio-driver Dummy --fixed-fps 24 --script tools/storyboard.gd -- board 0 touch
godot --write-movie "$PWD/build/provence.avi" --fixed-fps 24 -- film 5 touch
CAPTURE_DIR="$PWD/build" godot --write-movie "$PWD/build/couverture.avi" --fixed-fps 24 -- film 0 cover touch trace
python3 tools/film_surround.py build/sound.jsonl build/scene.wav
ffmpeg -i build/couverture.avi -i build/scene.wav -map 0:v -map 1:a -t 16.5 -vf 'fade=out:st=16.12:d=0.38' -c:v libx264 -crf 18 -pix_fmt yuv420p -c:a aac -b:a 448k -movflags +faststart build/Normandie-5.1.mp4
godot --write-movie "$PWD/build/normandie.avi" --fixed-fps 24 -- film 0
godot --write-movie "$PWD/build/rhenanie.avi" --fixed-fps 24 -- film 20 touch
godot --write-movie "$PWD/build/ardennes.avi" --fixed-fps 24 -- film 15 touch
godot --write-movie "$PWD/build/fronts.avi" --fixed-fps 24 -- trailer 0
python tools/mix.py build/fronts.wav
ffmpeg -i build/fronts.avi -i build/fronts.wav -map 0:v -map 1:a -vf "select='lt(mod(n,79),78)',setpts=N/(24*TB)" -t 16.25 -c:v libx264 -crf 18 -pix_fmt yuv420p -c:a aac -b:a 448k -movflags +faststart build/fronts.mp4
```

### Contrôle du son

Les outils audio facultatifs nécessitent NumPy, SciPy et FFmpeg. Le scénario suivant joue le même pas à gauche, à droite et derrière un obstacle. Le test vérifie la séparation des canaux, la perte de niveau et la réduction des aigus.

```sh
mkdir -p build
godot --write-movie "$PWD/build/pas.avi" --fixed-fps 24 --script tools/stereo.gd -- measure 0
python3 tools/measure_stereo.py build/pas.avi
```

Le film « Normandie » conserve le son stéréo du moteur. Sa variante 5.1 est un mixage réalisé après la capture. L’option `trace` consigne à chaque image les sons, les gains, les vitesses de lecture, les positions relatives et les obstacles dans `sound.jsonl`. Le script `tools/film_surround.py` replace les sons dans les canaux avant et arrière, puis ajoute les réflexions et un canal de graves. Cette piste est réservée au film.

Les deux pistes additionnelles et les dix boucles mono sont générées par `tools/adaptive.py`. Conserver le réglage de boucle des fichiers Ogg lors de l’importation dans Godot.

Le thème original et les bruitages sont générés par `tools/score.py`. Les sons mécaniques individuels sont produits par `tools/foley.py` et les impacts par `tools/impacts.py`. Le survol, le largage et le signal radio sont générés par `tools/airlift.py`. Le script `tools/mix.py` produit les six canaux du court métrage. Il lit la durée du premier plan dans `cinema.gd`. La commande de montage remplace le son de la capture par cette piste et coupe les images fixes de fin. À 24 images par seconde avec Godot 4.7.2, le filtre garde 78 images par front en retirant le doublon noir entre deux cartes. Le test `check_handover.gd` simule les événements tactiles, puis le bouton A et la barre d’espace sur les trois plans de chaque front. La planche de contrôle `storyboard.gd` enregistre 95 images isolées pour vérifier les cadrages. Utiliser le film pour examiner les animations et la neige en mouvement.

## État et crédits

Prototype 0.49.0. Les visages restent stylisés, les collisions simplifiées et les patrouilles relient des points prédéfinis et recalculent leurs chemins de recherche sur une grille. Le tir emploie une intersection instantanée. Les doigts du gant droit suivent une animation procédurale. La douille et la fumée sont des effets visuels sans collision avec le décor. Une validation sur appareils physiques reste nécessaire. Voir [le journal de production](JOURNAL.md), [les crédits](NOTICE.txt) et [la licence](LICENSE).
