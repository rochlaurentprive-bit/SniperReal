# Journal de production
## 0.49.0 • 22 décembre 2026

### La patrouille se disperse

Un tir manqué pendant la salve de la mission 01 offre désormais une occasion de se déplacer. Le premier garde protège sa tête, court vers les caisses à gauche, puis se baisse pour guetter la route. Son voisin cherche sa propre place. La lunette permet de suivre le mouvement. La mention « Dispersion » disparaît quand la patrouille reprend sa ronde.

![La sentinelle fléchit et protège sa tête, vue depuis la caméra de test](docs/dispersion.jpg)

**Perception.** Une balle manquée doit passer à moins de 2,75 m du torse avant de toucher le décor. Le réflexe dure 0,68 s et le délai de réactivation atteint 7,2 s. La sentinelle peut garder en mémoire un bruit déjà entendu ou reprendre une recherche en cours. Quand l’artillerie masque le départ, le garde ne connaît que le passage de la balle à proximité. Un contact visuel ultérieur prime sur le repli.

**Déplacement et animation.** Les gardes évaluent les obstacles à deux hauteurs et réservent des places distinctes. Ils essaient jusqu’à quatre trajets vers un abri à moins de neuf mètres de marche. Sans abri accessible, ils tentent de s’écarter. Le bras libre se lève, l’autre poignet garde le contact avec la crosse et la hauteur de cible suit le mouvement. Au démarrage, un bruitage original de sangle et de gourde se fait entendre depuis chaque garde en mouvement.

**Vérifications.** Les 250 essais contrôlés couvrent cinq régions, cinq postes, cinq fréquences de simulation et deux positions du joueur hors de vue. Les gardes ont tous atteint un abri et le déplacement du joueur invisible n’a changé aucun de leurs trajets. Au [premier poste de chaque région](docs/dispersion-0.49.0.csv), le tir à l’image 76 entraîne un départ à l’image 93 et une arrivée à l’image 129. Les relevés sont identiques dans les deux modes graphiques et entre la simulation sans affichage et Mesa OpenGL ES 3.0. Les tests de campagne sur sources et ressources Android ont terminé les 25 missions, vérifié 50 distinctions et 120 chemins. Les contrôles ont aussi porté sur la recherche en groupe, la diversion, les témoins, les impacts, la marche, les empreintes, la boussole et 36 configurations tactiles.

**Prise.** Le test rejoue le même tir en 0.48.0 et 0.49.0. La première sentinelle restait immobile dans la version précédente. Elle se déplace maintenant de 4,97 m vers la gauche. Les deux prises de la 0.49.0 ont les mêmes positions, hauteurs de cible et données de détection sur leurs 288 images. La caméra extérieure est réservée à la démonstration. Prises Godot à 24 images par seconde en temps simulé sur PC avec manette simulée et cadrage assisté. Les films HD proposent un mixage 5.1 reconstruit hors ligne et une piste stéréo.

**Android.** Version 49, ARM64, API minimale 24 et cible 36. Signatures v2 et v3 et continuité du certificat vérifiées. Les 496 ressources du paquet de test correspondent octet pour octet à celles de l’APK. SHA-256 `c52dddcd71485a80499351851164e32907390ee702cec72552db2be687ea4d83`.

**Limites.** La couverture est estimée depuis la direction horizontale du tir et des volumes de collision simples. Elle peut rester partielle. Les trajectoires sont instantanées et le réflexe ne concerne que les tirs manqués. Les positions d’essai ne couvrent pas toutes les configurations possibles. L’installation, le débit d’images sur téléphone, la manette physique et la sortie multicanale sur appareil restent à vérifier.

## 0.48.0 • 22 décembre 2026

### La boussole au poignet

Dans les cinq régions, avec un magasin plein et la lunette baissée, X, R ou le bouton tactile Boussole permettent de lire le cap. Le triangle orange suit le repère personnel ou, en son absence, l’objectif de mission. La distance est horizontale et directe. La carte reste utile pour déterminer un trajet praticable.

![Le poignet levé en Normandie pendant la salve](docs/boussole.jpg)

**Animation.** Le gant gauche lâche le fût, le fusil bascule, puis le poignet pivote vers le regard. Les deux maillages du gant portent un masque qui sépare le cuir mobile de la manche. Les renforts des articulations suivent la main. La couture du bracelet, le boîtier, la lunette crantée et le verre partagent une seule surface. La rose des vents du bureau tourne sous un index fixe. Deux nouveaux sons stéréo accompagnent le froissement de la manche et le retour sur le bois.

**Lecture.** La levée prend 0,54 s. La pause et la carte suspendent le décompte. Le joueur peut ranger l’instrument avant la limite de cinq secondes. La visée et le tir interrompent le geste sans attendre la fin de l’animation. L’inventaire et la recharge partielle conservent leurs règles.

**Contrôles.** Sur les sources puis sur les ressources de l’APK, 25 missions automatisées, 50 distinctions, 120 chemins, 3 430 vérifications de la boussole et 325 scénarios de recharge partielle. Les 36 configurations d’écran incluent 18 ouvertures et fermetures tactiles. Sur les [dix vues OpenGL ES 3.0](docs/boussole-0.48.0.csv), avec un repère posé sur la carte en modes normal et Éco, le centre du triangle orange se trouve à moins d’un pixel de la position attendue.

**Film et exercice.** Une prise continue en Normandie, manette simulée et cadrage assisté. Les 288 images à 24 i/s couvrent l’approche, la consultation, le tir et la recharge. L’écart moyen maximal par rapport aux 28 témoins réduits en niveaux de gris est de 0,71 sur 255. Les deux mixages sont reconstruits à partir des événements du jeu. La version mobile et les dix vues tactiles sont réunies dans un exercice hors ligne.

**Android.** Code 48, ARM64, 95 921 919 octets. Même certificat que la 0.47.0, signatures v2 et v3, alignement et 492 ressources vérifiés. SHA-256 `4c2a19540d287822683b093d40d273cdf253f145f7c7779eb4215076a5bc4cdb`. Essais sous Godot 4.7.2 sur Linux avec rendu logiciel. Aucun appareil connecté. Installation, latence, chauffe, manette et performances mobiles restent à vérifier. Le gant et le reflet du verre restent stylisés.

## 0.47.0 • 22 décembre 2026

### La lumière des vallées

En Normandie, la lumière se glisse entre le clocher et les arbres au passage de l’escadrille. En Provence, la poussière traverse la route du moulin. Les feuilles mortes tournoient dans les Vosges, de fins cristaux accompagnent la neige dans les Ardennes et les cendres montent dans le ciel de Rhénanie.

| Normandie • Le clocher muet | Vosges • Lisière noire |
| --- | --- |
| ![Passage des avions sur la route du clocher](docs/lumiere-normandie.jpg) | ![Feuilles dans la lumière du sous-bois](docs/lumiere-vosges.jpg) |

**Lumière et mouvement.** Le calcul hors ligne utilise les hauteurs du terrain, les volumes des bâtiments et une approximation des couronnes des arbres. Une seule région occupe la texture 3D active, soit 384 × 384 × 24 valeurs sur un octet chacune. La caméra échantillonne cette lumière jusqu’à la première surface opaque ou 87 m. La couverture nuageuse et le vent modulent la brume. Les trajectoires des particules se répètent après 256 s. Le temps des nouveaux effets s’arrête en pause et à l’ouverture de la carte. Les gardes et les véhicules mobiles ne projettent pas d’ombres dans ce volume précalculé.

**Lecture à travers la lunette.** Une scène figée par région permet de mesurer le changement moyen des canaux RVB dû à la brume. En isolant le réglage de visée maximale, cette contribution diminue de 90,5 à 92,1 % dans les dix essais OpenGL et OpenGL ES 3.0. Sur la mire opaque à 70 cm, les images entières avec et sans les effets sont identiques. Le test utilise une mire non éclairée pour exclure le brouillard global du moteur. Il vérifie aussi le retour du paramètre de visée à zéro après chaque cycle.

**Coût du rendu.** Sur [50 vues comparées](docs/lumiere-0.47.0.csv) aux mêmes positions que la 0.46.0, le mode normal ajoute deux appels de dessin par vue et 0,49 % de primitives cumulées. En Éco, les compteurs des 25 vues sont inchangés et la texture est libérée. Le nombre de primitives ne mesure pas le coût de lecture de la profondeur ou des dix échantillons par rayon. La consommation et la cadence sur Android restent inconnues.

**Contrôles.** Les sources et les ressources extraites de l’APK passent les 25 missions automatisées, les 50 distinctions et les 120 chemins. Les cinq régions passent les contrôles de chargement, lecture des couches de la texture, libération, pause et reprise. Les essais de commandes couvrent 36 configurations tactiles. La mission d’escorte reproduit le relevé de référence. Les cinq parcours du film partent des insertions normales. Le pilote de test externe connaît les objectifs et simule la manette. Les cinq séquences de cinq secondes ne représentent pas des missions complètes. Les deux tirs sont enregistrés aux images 84 et 444. La stéréo et le 5.1 du film HD ont été mixés hors ligne à partir des événements sonores du jeu.

**Android.** Code 47, ARM64, 95 835 307 octets. Signatures v2 et v3, même certificat que la 0.46.0, alignement et 485 ressources vérifiés. SHA-256 `07f46ef83610e60ef3cf70cfb6de7dc152ed4428892b88dc6a9074a419299931`. Essais Godot 4.7.2 sur PC Linux avec Mesa. Aucun appareil Android connecté. L’installation, la compatibilité des pilotes mobiles, la manette physique et la sortie audio restent à tester.

## 0.46.0 • 22 décembre 2026

### Au ras des herbes

Sur le bas-côté, les tiges se couchent dans le sens du mouvement puis reprennent leur place. Six positions espacées de 180 ms donnent la trace du passage. Elle s’efface au redéploiement. Les épis prennent la couleur du soleil en contre-jour.

![Mission 01, dissimulation au bord de la route](docs/epis-normandie.jpg)

**Les cinq régions.** Chaque touffe utilise un maillage de 112, 64 ou 20 triangles selon la distance et la focale. Des seuils de retour distincts évitent les changements répétés au rythme de la respiration. Les racines et la graine de génération restent identiques. Pour les objets statiques sans ombre portée et les plaques d’herbe, les groupes sont subdivisés par secteurs de 29 et 22 m. Le moteur ne renvoie les transformations que si la sélection change. Les marges tiennent compte du vent, de la rotation et des petits déplacements. Les collisions et les règles de dissimulation sont conservées.

**Mesures sur les deux paquets.** Les [50 cadrages](docs/terrain-0.46.0.csv) couvrent le survol, la route, le flanc et les visées ×6 et ×10, en modes normal et Éco. Les primitives cumulées passent de 7 264 086 à 6 364 472, soit une baisse de 12,38 %. Sur les dix vues de la route, la baisse atteint 19,38 %. Les appels de dessin passent de 9 884 à 9 830. L’écart moyen par canal des images originales vaut 0,131 sur 255. Le comparateur hors ligne présente les images et leurs écarts. Ces résultats ne mesurent ni la cadence sur téléphone ni le coût complet de la sélection sur son processeur.

**Vérifications.** Sur les sources et sur les ressources extraites, 25 victoires automatisées, 50 distinctions et 120 chemins. Les contrôles de visibilité couvrent 630 poses et 76 123 instances. Ceux de la végétation couvrent 100 massifs, 14 400 racines et 200 essais de dissimulation. La mission 02 reproduit son relevé de référence. Les 36 configurations tactiles couvrent notamment 54 gestes de zoom et 144 inclinaisons. Le banc graphique attend désormais quatre images entre deux changements de région. Avec un changement par image, Mesa signalait deux textures encore allouées à la fermeture sur les deux versions. Les essais espacés se terminent sans cette alerte. La consommation sur une longue partie reste à mesurer.

**Prises de vue.** En Normandie, la course commence au déploiement et l’approche accroupie à 5,8 m du centre du massif. Dans le second parcours, le témoin de dissimulation reste actif des images 107 à 187. Les deux départs diffèrent. Le pilote de test connaît la cible et simule la manette. Chaque parcours reproduit le relevé obtenu sur les ressources de la 0.45.0. Les films HD durent douze secondes chacun et proposent une piste 5.1 reconstituée hors ligne et une réduction stéréo. Le montage mobile comporte six chapitres. Le [guide de reproduction](README.md#reproduire-les-essais-des-hautes-herbes) inclut la comparaison interactive de 39 paires d’images.

**Android.** Code 46, ARM64, 92 123 669 octets. Signatures v2 et v3, même certificat que la 0.45.0, alignement et 476 ressources vérifiés. SHA-256 `6a55b1a9d67fb8fa309f56fb8174467f54e942f2dae53590715401be75038859`. Essais sur PC Linux avec Godot et Mesa, dont OpenGL ES 3.0. L’installation, les performances, la sortie audio et la manette sur téléphone restent à valider.

## 0.45.0 • 22 décembre 2026

### La bague de la lunette

Depuis la route des Ardennes, le joueur peut garder les sentinelles du poste dans son champ de vision, puis resserrer le cadre sur l’émetteur. Dans les Vosges, un doigt règle la lunette et un autre suit la patrouille. Le repère doré reste fixe. Les graduations, les stries et les marques d’usure se déplacent au rythme du champ de vision. Un petit ressort synthétisé ponctue les changements de cran. Une vibration courte accompagne le geste sur manette compatible si l’option est activée.

| Ardennes, mission 16 | Vosges, mission 11 |
| --- | --- |
| ![L’émetteur à travers la lunette](docs/bague-ardennes.jpg) | ![Réglage du grossissement au doigt](docs/bague-vosges.jpg) |

Maintenir LT et R3, puis incliner le stick droit vers le haut ou le bas. Au relâchement de R3, le jeu attend que le stick revienne au centre avant de rétablir la rotation de la caméra. En visée tactile, glisser sur Zoom. Un geste annulé par le système retrouve sa valeur initiale. Une pression brève sur Zoom, Y ou F conserve le changement rapide. Le réglage de ×6 à ×10 est une liberté de conception par rapport au M1903A4 historique.

**Contrôles effectués.** Sur les sources et les ressources extraites de l’APK, 25 victoires automatisées, 50 distinctions et 120 trajets. Les 1 907 contrôles du grossissement couvrent notamment cinq cadences de 24 à 120 Hz et cinq réglages de zone morte. Dans le rendu, 36 configurations d’interface, 54 gestes de zoom, 72 de détente et 144 d’inclinaison ont été vérifiés. Le parcours d’escorte de la mission 02 reproduit son relevé de référence. La séquence tactile a aussi été rejouée en rendu économique OpenGL ES 3.0 sur Mesa.

**Images et son.** Deux prises de dix secondes, cadrage assisté et entrées simulées depuis le départ normal. Les deux films proposent une piste 5.1 reconstruite à partir des événements sonores et sa réduction stéréo. Le montage léger rassemble les deux scènes. L’exercice HTML hors ligne permet de parcourir les images extraites de la montée en grossissement. Les scripts de reproduction figurent dans le [guide](README.md#reproduire-les-essais-de-grossissement).

**Paquet Android.** Code 45, ARM64, 92 115 336 octets. Continuité de signature avec la 0.44.0, signatures v2 et v3, alignement et 474 fichiers de ressources vérifiés. SHA-256 `6d099fceb2a2cb15fa2f602d5d7b357c76f6a048a06f8ae6857b50a320336777`.

**Limites.** Godot 4.7.2 sur Linux, commandes simulées, films rendus hors temps réel. Installation, latence, température, vibration et performances sur téléphone restent à mesurer. Les cinq secteurs sont séparés. Le rendu reste celui d’un prototype stylisé.

## 0.44.0 • 22 décembre 2026

### Sur la piste

Dans les Ardennes, le joueur quitte la route et recule dans la neige. Les traces de ses bottes restent visibles pendant qu’il relève son fusil. Dans les Vosges, on entend le passage d’un garde sur le gravier avant de le voir s’éloigner. Les cordes pincées entrent à l’approche de la patrouille et laissent la place à la musique de combat en cas de contact.

| L’empreinte dans la neige | Le garde au bord du chemin |
| --- | --- |
| ![Mission 16, image 104](docs/empreintes.jpg) | ![Mission 11, image 30](docs/affut.jpg) |

Dix enregistrements synthétisés pour le jeu complètent l’impact du talon. La neige, la boue, les feuilles, les cailloux et l’herbe ont chacun un son par pied. Pour les gardes et l’agent, l’origine suit le contact de la semelle animée. Les obstacles filtrent les appuis. Le système conserve la détection précédente et limite les marques à un seul lot de 112 instances, ou 48 en mode Éco. Les empreintes restent des indices visuels. Le jeu ne simule pas la déformation du sol.

« Affût » est une sixième piste originale de 48 secondes à 80 pulsations par minute. Elle réagit aux appuis des gardes dans un rayon de 18 m. Les pas du joueur, de l’agent et les pas filtrés par un obstacle ne la déclenchent pas.

Lors du premier tournage, une clôture traversait l’image en position accroupie. Les tronçons en Normandie et dans les Ardennes suivent maintenant la pente, les poteaux et le bas des traverses arrêtent le joueur et des ouvertures permettent de passer. La mission 19 emprunte un tracé actualisé dans le carnet.

**Vérifications sur la version livrée**

- 25 missions, 50 distinctions et 120 parcours validés sur les sources et sur les ressources extraites de l’APK. Sur les parcours vers les paniers, les 50 essais rapides ont abouti. La marche accroupie sans riposte a réussi 47 fois sur 50. Les trois échecs sont des interceptions par les gardes.
- 7 981 contrôles des sons et du placement sous OpenGL, dont 1 520 empreintes, 40 contacts et 80 essais de traversée. Écart maximal de 8,45 mm entre le centre des marques et le plan local. Les 36 dispositions tactiles et les trois démarrages de migration depuis la 0.43.0 ont été contrôlés.
- Deux prises du jeu de 15 et 10 secondes, la première depuis le départ normal de la mission 16 à la manette simulée, la seconde depuis un point de contrôle de la mission 11 en mode Éco au tactile simulé. Le montage mobile contient 600 images, sept chapitres et 63 appuis. Les 73 images témoins restent alignées après réduction.
- Le FLAC stéréo conserve les échantillons du moteur. La corrélation du signal entier retrouve 44 des 45 pas proches. Un second contrôle dans les aigus retrouve les 45. Sur les 16 appuis latéraux mesurés dans les Vosges, un pas près du centre ressort plus fort du côté opposé dans le mélange complet. Isolé à sa position d’origine, il ressort bien à droite de 0,55 dB. Le test derrière un mur mesure 7,96 dB d’atténuation. Les pistes 5.1 des deux films sont reconstruites hors ligne.
- Le lecteur hors ligne compare les deux mixages, les pas seuls et les cordes seules. Les commandes sont testées par simulation. Android, le casque et la manette physiques restent à valider. Le rendu vidéo à pas fixe sur Linux ne mesure pas les performances mobiles.

APK ARM64 de test de 92 102 710 octets, code 44, API minimale 24 et cible 36. Même certificat que la version précédente, signatures v2 et v3, 470 ressources vérifiées octet pour octet. SHA-256 `06a693403c663f3a7c0686d1d583a53e41ae9ac470bceeeb201b8f498b7ba1fa`.

## 0.43.0 • 22 décembre 2026

### Le bureau des dépêches

Le pilote de la mission 01 s’accroupit près de la clôture. Le pigeon s’envole à l’image 101. L’observateur est neutralisé d’un seul tir, puis le joueur rejoint son point de repli. À la victoire, la caméra survole la Normandie avant de descendre sur une carte et une dépêche. À l’image 526, le tampon marque le pli qui ouvre le passage vers Bayeux. Une pression sur R3 à l’image 633 lance la seconde opération. Le joueur reprend la main à l’image 824. Les 864 images de cette prise ont été rendues à pas fixe avec une manette simulée. Les positions et les événements correspondent aux traces du même trajet sans affichage.

![Image 544 de la prise de Normandie](docs/depeche-bayeux.jpg)

**Les archives sont jouables.** Dans la campagne, Dépêches, L3 ou R ouvre les plis acquis. Les flèches changent de front sans charger le terrain. Revoir relance la réception. Départ bis envoie le joueur sur la position indiquée par l’épingle. La seconde prise, de 16 secondes, utilise des gestes tactiles simulés et trois plis préparés. Elle montre le passage de la dépêche 20 à la mission 16, puis la visée depuis les Ardennes en mode Éco.

Le bureau est une scène 3D indépendante. La boussole à aiguille mobile, la capsule, le crayon, l’épingle et le tampon entourent les 25 fac-similés datés. Le choc du tampon déclenche le bruitage original, l’empreinte et une vibration de la caméra. Les ombres dynamiques de la lampe sont désactivées en mode Éco. Un repli sans envoi conserve le montage précédent. Le signal de l’agent sauvé garde son plan avant la réception du message.

**Contrôles de cette version**

- La campagne automatisée a validé les 25 victoires, 50 distinctions et 120 trajets sur les sources et sur les ressources extraites de l’APK. Le test du bureau a vérifié 4 280 positions de caméra, 75 interruptions et 25 départs bis. Les 25 fins illustrant le carnet ont été rendues depuis des états de victoire préparés, sous OpenGL ES 3.0 logiciel.
- Les dix essais associant une escorte et un envoi ont contrôlé la transition entre les scènes, la restitution de la caméra et les récompenses après relecture. Les profils isolés de la version 0.42.0 ont conservé leurs plis après consultation et redémarrage.
- Les tests tactiles ont couvert 36 dispositions. Les 25 boutons de destination du carnet hors ligne mènent au départ bis attendu, y compris le retour au début de chaque région.
- Les deux films en 720p correspondent à 123 images témoins. Les sons du loquet, du tir et du cachet sont synchronisés avec les actions sur les deux pistes. La version mobile en 480p réunit les prises sans coupure interne. Elle comporte dix chapitres et seize sous-titres français facultatifs. Les 123 images de référence y restent alignées après conversion.
- APK ARM64 de test de 91 461 204 octets, code 43, API minimale 24, API cible 36, signatures v2 et v3, même certificat de test que la 0.42.0. Les 445 ressources du paquet de validation correspondent octet pour octet à celles de l’APK. SHA-256 `4fd3bd49b0f3ecf5245ff9825acdb9dc92a00c4b6186ed4824f3a1d7d21828e0`.

Les deux prises utilisent Godot 4.7.2 sur Linux avec rendu logiciel à 24 images par seconde de simulation. La stéréo des films est dérivée du mixage 5.1 calculé hors ligne. Aucun appareil Android connecté pour contrôler l’installation, les performances, les manettes physiques ou la restitution multicanale. Le jeu reste un prototype.

## 0.42.0 • 22 décembre 2026

### Les ailes du réseau

Chaque opération possède un panier numéroté. En Normandie, celui de la mission 01 se trouve près de la clôture, à 11 m du départ initial. Le joueur s’accroupit face au panier et tient la position 1,25 seconde sans lunette. La trappe bascule, l’oiseau replie ses pattes et prend son envol. Un son original suit le déplacement du pigeon. Le message est enregistré à la victoire, après vérification des conditions de repli et d’escorte.

![Envol en Normandie, image 124 de la prise à la manette simulée](docs/poste-envol.jpg)

Un message ouvre le départ bis de la mission suivante sur le même front. La cinquième mission de chaque région ouvre un autre accès à la première. On choisit son départ au briefing ou directement dans le rapport avec le bouton tactile, R3 ou F. Le jeu garde les 25 accès en sauvegarde et revient au départ initial à la réouverture. La progression existante reste intacte.

### Vérifications

- Les [25 postes](docs/postes-0.42.0.csv) ont fait l’objet de deux séries de 21 332 contrôles, sur les sources puis sur les ressources de l’APK. Chaque série couvre 75 chemins et 6 470 pas d’animation à cinq cadences. Le premier essai a détecté un obstacle dans le couloir de vol de la mission 02. Le placement vérifie désormais la courbe de montée avec une marge pour les ailes.
- Le carnet affiche [les itinéraires](docs/chemins-0.42.0.json) vers chaque poste depuis les deux départs. Le pilote à la manette simulée a parcouru ces 50 trajets à deux allures avec les patrouilles en activité. [En courant](docs/course-0.42.0.csv), il a envoyé les 50 messages et a été détecté sur 43 trajets. [Accroupi](docs/discret-0.42.0.csv), il a envoyé 47 messages et a été détecté sur 7 trajets. Les départs bis des missions 10, 17 et 18 ont conduit à un échec en restant accroupi sur ce tracé. Chaque essai s’arrête à l’envoi ou à la défaite. Ces mesures décrivent un parcours donné, sans combat.
- Trois lancements isolés vérifient la migration depuis la 0.41.0, l’absence de récompense avant le repli et la persistance après victoire. Les missions, escortes, relevés et réglages précédents sont conservés.
- Les tests de campagne depuis des points de contrôle valident 25 victoires et 120 trajets par série. Le parcours complet de Bayeux depuis le départ initial reproduit la trace de 792 images de la 0.34.0. Les contrôles des patrouilles couvrent 50 rondes et 15 000 pas. Les tests tactiles couvrent 36 configurations et les vérifications de l’interface des postes comptent 129 contrôles sous OpenGL ES 3.0.
- Deux extraits de 10 secondes montrent l’envol en vue subjective avec la manette et en mode Éco tactile. La prise longue de 36 secondes suit sans coupe le départ initial, l’envoi, le tir, la fuite, le rapport, la pression sur R3 et l’arrivée par le nouveau passage à Bayeux. Les pilotes de capture connaissent la position des objectifs et utilisent les commandes du jeu. Les films comportent une piste stéréo et un mixage 5.1 calculé hors ligne depuis les événements du moteur.

### Android et limites

APK ARM64 de test signé, code 42, API minimale 24 et cible 36, aucune permission demandée. Même certificat que la 0.41.0, signatures v2 et v3 vérifiées. Les 381 ressources de simulation sont identiques à celles de l’APK. SHA-256 `f9d72d0174d883843da2180aef0c979ee3dd380bb7c1bec299457a52db5f9df5`.

Godot 4.7.2 sous Linux, Mesa llvmpipe. Le rendu hors temps réel ne mesure pas les performances mobiles. L’installation, la chauffe, les commandes Bluetooth et la spatialisation sur appareil physique restent à tester. Les paniers sont traversables. Les oiseaux sont procéduraux et leur animation suit une trajectoire prédéfinie. La finition visuelle reste celle d’un prototype.

## 0.41.0 • 22 décembre 2026

### Dans les hautes herbes

Près de la clôture en Normandie, le joueur peut laisser passer un garde ou le voir revenir vers sa dernière position connue. Il faut s’accroupir au centre des épis et s’immobiliser pendant 0,65 seconde. Le témoin devient vert lorsque le joueur est dissimulé. Une silhouette entrevue peut déclencher une recherche. En cas de détection confirmée, les gardes conservent le contact tant qu’ils voient le joueur.

![En approche du poste en Rhénanie](docs/herbes-rhin.jpg)

La carte tactique indique [100 îlots](docs/ilots-0.41.0.csv) aux zooms ×2 et ×4. Chaque poste en possède quatre. Les brins courbes et les épis en relief suivent le vent régional et s’écartent à l’approche de la caméra. Un même maillage de 112 triangles est répété 144 fois par îlot, 72 en mode Éco. Les deux modes utilisent le même rayon de dissimulation de 1,65 m.

Un garde de passage peut voir le joueur à six mètres, un garde en recherche active à dix mètres. Les gardes prévenus d’un contact récent vérifient la zone. La végétation laisse passer les sons et les projectiles. Se déplacer, se pencher ou se relever interrompt la dissimulation. Un tir impose trois secondes de délai avant le retour de la jauge.

### Deux approches rejouées sur les ressources des APK

| Mission 01 à 24 images/s | Premier contact en 0.40.0 | Premier contact en 0.41.0 | Délai gagné |
| --- | ---: | ---: | ---: |
| Manette, le joueur reste baissé | 5,25 s | 8,42 s | 3,17 s |
| Tactile Éco, le joueur se relève | 5,29 s | 8,67 s | 3,38 s |

Chaque prise a son propre parcours de référence, depuis une position de test près de la clôture. Pour chaque paire, les 240 positions horizontales, postures, champs de vision, nombres de tirs et étapes concordent. Les écarts de temps dépendent de la trajectoire et des gardes. Dans la prise à la manette, le joueur valide le premier objectif. Dans la prise tactile, il se relève après 7,46 s et se fait repérer.

- Sur les sources puis sur les ressources embarquées, 86 145 contrôles de dissimulation par série, 14 400 racines, 200 scénarios répartis sur cinq fréquences et deux qualités. L’outil calcule un itinéraire vers chacun des 100 îlots.
- Le ratissage valide 51 735 contrôles sur 12 740 pas. La carte valide 150 parcours, dont 91 détours. Les 25 missions, 50 distinctions et 120 chemins passent les simulations de campagne. La trace d’escorte à Bayeux est inchangée.
- L’interface passe 36 configurations tactiles. La migration de sauvegarde depuis la 0.40.0 et les 34 248 contrôles de recharge passent également.
- Les deux films de dix secondes sont comparés à 34 images du moteur chacun. Le plus grand écart moyen des miniatures en niveaux de gris atteint 0,76 sur 255. Les pistes stéréo et 5.1 sont présentes, la seconde est reconstruite hors ligne.
- Comparaison de 25 vues sous OpenGL et OpenGL ES 3.0 avec Mesa. Le cadrage de l’approche en Rhénanie a été déplacé pour éviter un obstacle. Les cinq régions sont parcourues dans le même ordre pour conserver la phase du balancement de la caméra.

APK ARM64 de test, code 41, Android 7 minimum, cible 36. Signatures v2 et v3 et alignement ZIP vérifiés. Les 375 ressources Android correspondent au paquet de simulation. SHA-256 `cc54ec00f05cfca02d36fde55d07369b708b331f22f8602821822b4044c0d184`.

Les vues et les films proviennent de Godot 4.7.2 sous Linux. Les commandes et la visée sont simulées. Les zones de dissimulation reposent sur des distances, sans calcul feuille par feuille. Installation, performances et manette physique sur Android restent à vérifier.

## 0.40.0 • 22 décembre 2026

### Le temps du geste

Après deux tirs, le joueur peut choisir de repartir avec quatre cartouches au lieu de cinq. Une seconde pression sur X, R ou le bouton tactile Fermer termine l’insertion en cours, puis referme la culasse. Le fusil redevient disponible en 1,99 s au lieu de 2,67 s. Tant que le recul retarde le début de la recharge, la seconde pression annule la demande sans prélever de munition.

![Insertion dans les Ardennes](docs/geste-neige.jpg)

La douille accompagne maintenant le recul de la culasse avant de partir en vol libre. La cartouche suivante remonte dans le magasin. Le fusil s’incline pour laisser voir le geste de la main. Les cinq silhouettes au-dessus du compteur distinguent les cartouches en place, les insertions prévues et les emplacements qui resteront libres. La réserve ne diminue qu’à chaque insertion effective.

### Essais sur les cinq fronts

- Sur les sources puis sur les ressources de l’APK, 325 scénarios et 34 248 contrôles de recharge par série, de 10 à 120 Hz. La campagne automatisée valide les 25 missions, les 50 distinctions et 120 itinéraires dans les deux cas.
- Les essais d’interface couvrent 36 configurations tactiles, dont 18 fermetures anticipées, en modes droitier et gaucher. La simulation ne remplace pas une prise en main physique.
- Les [60 paires de vues](docs/geste-0.40.0.csv) comparent une recharge complète en 0.39 et en 0.40 aux mêmes positions, orientations, focales et comptes de munitions. En 0.40, la plus grande différence moyenne entre les rendus OpenGL et OpenGL ES 3.0 atteint 0,3263 sur 255 après arrondi supérieur. Les deux pilotes utilisent Mesa sur CPU.
- Deux prises continues de dix secondes en Normandie à 24 images/s montrent la fermeture anticipée à la manette simulée et la recharge complète au tactile simulé en mode Éco. La première prise reprend la visée et valide le premier objectif. Chaque encodage est comparé à 41 images du moteur. Sur les deux pistes, les tirs, insertions et fermetures contrôlés présentent au plus 6,25 ms d’écart avec leurs événements. Le seuil de fermeture est vérifié sur deux relevés consécutifs pour tenir compte de l’arrondi des temps.
- APK ARM64 de test, code 40, Android 7 minimum, cible 36, signé avec le même certificat que la 0.39. Les 372 ressources relues correspondent au paquet exécuté sous Godot 4.7.2 sur Linux. SHA-256 `a42e6579a87ad4edff0410bf23fb79325cd8c933b872cc12601bb26f457f72d1`.

La prise de cartouche reste une animation procédurale. Les doigts ne simulent pas des contacts physiques. Le mixage 5.1 des films est reconstruit hors ligne. Installation, performances, son multicanal et manette Bluetooth sur téléphone restent à valider.

## 0.39.0 • 22 décembre 2026

### Sous les branches

En longeant le verger de Normandie, le joueur peut maintenant tourner la tête sans voir toute la rangée d’arbres pivoter en bloc. Les racines restent au sol. Le vent déplace les cimes, les haies et l’herbe à des amplitudes différentes. Les Vosges et les Ardennes ont des sous-bois plus denses. Vingt arbres marquent les abords des cinq sites industriels de Rhénanie.

| À la manette en Normandie | Avec les commandes tactiles dans les Vosges |
| --- | --- |
| ![Verger normand](docs/bois-normandie.jpg) | ![Sapins et brume](docs/bois-vosges.jpg) |

Les cinq régions comptent 4 447 emplacements de troncs. Un modèle partagé de 112 triangles forme le pied, le tronc et deux branches cassées. Le moteur ne charge les instances détaillées qu’autour du point de vue. Leur rayon diminue progressivement entre 16,64 et 26 mètres. La végétation en mode Éco conserve des troncs sur les arbres affichés et s’immobilise. La pause et la carte figent aussi le vent.

Les essais ont révélé deux défauts corrigés dans cette version. L’étirement vertical des sapins déformait leurs racines et leurs branches. L’inversion de la géométrie pour varier les cimes mettait une partie des arbres dans l’ombre. La symétrie passe désormais par la texture.

### Coût du rendu

Les [70 cadrages comparés](docs/arbres-0.39.0.csv) utilisent les mêmes positions, orientations et champs de vision sur les ressources des deux APK. Aux 50 vues de référence s’ajoutent 20 gros plans de troncs et de cimes. Les vues de référence seules demandent 0,92 % de primitives supplémentaires.

| Mesure sur les 70 vues | 0.38.0 | 0.39.0 | Variation |
| --- | ---: | ---: | ---: |
| Primitives en mode normal | 4 920 229 | 4 935 537 | +0,31 % |
| Primitives en mode Éco | 2 729 021 | 2 798 887 | +2,56 % |
| Primitives au total | 7 649 250 | 7 734 424 | +1,11 % |
| Appels de dessin au total | 11 337 | 11 387 | +0,44 % |

Le comparateur hors ligne permet de déplacer la séparation entre les deux versions et d’afficher une carte des écarts. Dans une scène séparée sans ciel ni particules, 25 paires d’images ont été comparées sous Mesa OpenGL et OpenGL ES 3.0. L’écart moyen maximal atteint 0,000892 sur 255. Sur chaque pilote, les deux images en pause sont identiques pixel par pixel, comme les deux images en mode Éco.

### Essais et livrables

- Godot 4.7.2 sur Linux. Sur les sources puis avec les 372 ressources extraites de l’APK, 25 victoires préparées, 50 distinctions, 120 trajets, 98 121 contrôles sur les arbres et 525 sur la météo. Les 105 relevés vérifient les transitions en bordure de cellule, le changement de qualité et les téléportations.
- Les 792 relevés de l’escorte de Bayeux correspondent à la référence. Les réglages et la progression ont été repris depuis la 0.38.0. Les tests de 50 patrouilles et des 25 missions avec les gâchettes simulées passent. Le carnet hors ligne contient une aide aux commandes et peut afficher un panorama de chaque région.
- Les cinq traversées durent trois secondes chacune. La caméra suit le déplacement de la manette simulée depuis cinq positions de départ prédéfinies. Le second film suit la première mission au dépôt, avec visée assistée par le pilote de test. Les deux extraits sont rendus à cadence fixe en 1 280 × 720. La piste stéréo vient du moteur. Le mixage 5.1 est reconstruit hors ligne.
- APK ARM64 de test, code 39, Android 7 minimum, cible 36, signatures v2 et v3 vérifiées, même certificat que la 0.38.0. Aucune permission demandée. Les 372 ressources ont été comparées octet par octet avec le paquet testé.

Les cimes restent des images détourées qui s’orientent vers l’observateur. Les troncs ne bloquent ni les déplacements ni les tirs ni la vue des patrouilles. Le jeu reste un prototype. L’installation, la cadence, la chauffe, le tactile et la manette Bluetooth restent à vérifier sur smartphone.

## 0.38.0 • 22 décembre 2026

### Les dépôts de ravitaillement

Chaque village partage désormais un seul lot de cinq caisses pour le rendu en couleur. Les 125 caisses des cinq régions portent des ferrures, des rivets en relief, des planches teintées et le pochoir « LOT 44 ». Le bois s’assombrit à la base et la brillance du métal varie selon la région. Au loin, le modèle passe de 756 à 60 triangles. La lunette rappelle les reliefs en fonction de la taille projetée. Deux seuils distincts évitent les changements répétés de modèle à la limite.

Les volumes d’impact du bois et de l’acier restent indépendants du niveau de détail. Pour les ombres, les éléments fixes de forme cubique sont désormais regroupés par secteur de 56 m. Chaque caisse projette une silhouette simplifiée commune aux deux niveaux. Le mode Éco conserve son seuil de détail plus proche et ses ombres dynamiques désactivées.

### Mesures des deux APK

[Les 70 paires de vues](docs/depot-0.38.0.csv) reprennent les mêmes positions, orientations et angles de champ sur les ressources des versions 0.37.0 et 0.38.0. Chaque région compte sept cadrages dans chaque mode. Les deux derniers cadrages montrent le dépôt accroupi et à la lunette ×10. Le comparateur hors ligne permet de déplacer la séparation et de repérer les écarts de couleur.

| Mode | Vues | Appels avant → après | Primitives avant → après | Baisse des primitives |
| --- | ---: | ---: | ---: | ---: |
| Normal | 35 | 7 745 → 7 138 | 5 861 663 → 4 917 195 | 16,11 % |
| Éco | 35 | 5 890 → 5 762 | 2 972 873 → 2 825 949 | 4,94 % |
| Ensemble | 70 | 13 635 → 12 900 | 8 834 536 → 7 743 144 | 12,35 % |

Les deux compteurs diminuent sur chacune des 70 vues. Les appels de dessin baissent de 5,39 % au total. Les 50 cadrages historiques donnent 12,42 % de primitives en moins. Sur les 20 vues centrées sur les caisses de la 0.38.0, l’écart moyen maximal entre OpenGL et OpenGL ES 3.0 vaut 0,035 sur 255, après arrondi. Mesures en 1 280 × 720 avec Godot 4.7.2 et Mesa llvmpipe sur Linux. Les compteurs de géométrie ne mesurent ni le coût par pixel du matériau ni le débit sur GPU mobile.

### Contrôles et prises de jeu

- 32 312 vérifications des maillages, des 119 secteurs d’ombre et de 750 poses, puis 927 contrôles des impacts, sur les sources et sur le paquet extrait. Les essais des 144 maisons et des niveaux de détail passent aussi.
- 25 missions validées par des scénarios préparés, 50 récompenses, 120 chemins. Le parcours automatisé de Bayeux conserve ses 792 relevés de référence. Les préférences et la reprise de sauvegarde depuis la 0.37.0 sont vérifiées.
- Normandie en mode normal, 10 secondes. Ardennes en mode Éco, 9 secondes. Le pilote place le joueur, simule la manette et assiste la visée. Deux impacts distincts précèdent le premier objectif de chaque mission. Les 45 captures témoins concordent avec les deux vidéos. Le plus grand écart mesuré sur les six tirs du joueur est inférieur à 6 ms. Stéréo du jeu et mixage 5.1 reconstruit hors ligne. Les extraits à 24 images par seconde simulées s’arrêtent avant l’extraction.

APK ARM64 de test, code 38, 88 071 140 octets, signatures v2 et v3 vérifiées, certificat inchangé, alignement ZIP et ELF contrôlé. Les 368 ressources du paquet testé sont identiques à celles de l’APK. SHA-256 `2ff21d8bbdf72d52e518501ff87195ca6b6d9c41278a9d5fc029bb012b21a0eb`. Aucun téléphone connecté. Installation, chauffe, autonomie, latence des commandes et manette Bluetooth restent à vérifier sur matériel réel. Le rendu reste stylisé.

## 0.37.0 • 22 décembre 2026

### Au coin du mur

En mission, les flèches horizontales de la croix directionnelle et les deux silhouettes près du joystick permettent de se pencher. Un second appui du même côté redresse le joueur. Le mode gaucher conserve la correspondance entre le côté choisi et le sens du mouvement. Au clavier, les flèches gauche et droite ont la même fonction.

Le regard se décale progressivement de 43 cm debout ou 32 cm accroupi. La tête descend de 7,6 cm en bout de course. Le roulis passe de 8,31° à 4,98° à la lunette. Le fusil et les gardes utilisent le nouveau point de vue. Un balayage du trajet de la caméra vérifie les obstacles du secteur, y compris pendant un demi-tour. Le témoin orange signale une amplitude réduite. Une reprise en main au tactile ou à la manette recentre la vue et annule la détente en attente.

### Essais reproductibles

- Les sources et les ressources extraites de l’APK passent chacune 14 942 contrôles du mouvement. Le test couvre 11 888 poses, 206 essais contre une paroi, deux lignes de vue réciproques avec un garde et cinq cadences réparties sur les 25 missions. La suite de campagne valide 25 victoires préparées, 50 récompenses et 120 chemins.
- Le test tactile vérifie 36 configurations sur trois formats d’écran, dont 144 gestes de déport et 72 gestes de détente. Les neuf préférences de la version 0.36.0 sont relues. Un profil antérieur reprend la mission 03 avec quatre galets après avoir ramené Marcel.
- Vingt vues des mêmes façades sous OpenGL et OpenGL ES 3.0 avec Mesa. Sur ces prises, le plus grand écart moyen absolu entre les composantes RVB des deux rendus est inférieur à 0,04 sur 255. La galerie Fronts permet de changer de posture dans les cinq régions.
- Deux prises de 10 secondes en mission 01 avec départ placé et visée assistée. Dans chaque prise, la ligne de vue se dégage, le joueur tire à 4 s et revient à couvert. Les pieds restent fixes pendant les 159 premières images. Le lecteur Angles relie 42 captures aux mesures des caméras.
- Bayeux se déroule du déploiement au rapport, avec trois tirs et un changement de manette vers le tactile puis retour pendant l’attente. Les 792 lignes du trajet sont identiques à la référence de la 0.34.0. Le lecteur associe 12 chapitres, 48 vues et la version mobile avec 13 sous-titres. Les essais de patrouille couvrent 50 trajets et 15 000 pas.

### Android et limites

APK de test ARM64 code 37, 88 066 845 octets, certificat inchangé depuis la 0.36.0, signatures v2 et v3 et alignements contrôlés. Le paquet utilisé dans Godot reprend à l’identique les 365 ressources de l’APK. SHA-256 `e6c51d5653383482c306e0fa3db5138c2040541d9244f4c795a69800de9fb66f`.

Les films sont rendus à 24 images par seconde simulées sous Linux. Le pilote connaît les objectifs et les positions des gardes. Le 5.1 est reconstruit après la prise. La collision du corps reste simplifiée et les décors stylisés. Installation, fluidité, sensations tactiles et connexion Bluetooth restent à vérifier sur téléphone physique.

## 0.36.0 • 22 décembre 2026

### Les voix du retour

Dans le ciel de Bayeux, on entend d’abord l’avion de tête arriver par la droite. L’ailier passe un peu plus tard, avec un moteur au régime plus lent. En mission, chaque avion a maintenant son propre émetteur. L’atténuation et la variation de hauteur due au mouvement sont calculées séparément. Les pauses suspendent les deux moteurs. L’arrivée au bilan les libère. Les fenêtres pendant lesquelles le bruit d’une salve couvre un tir restent inchangées.

![Position stéréo des deux avions dans la prise de référence](docs/stereo-bayeux.svg)

Les cinq régions ont chacune une phrase de fin de 6,75 secondes. Le changement de plan à 2,75 secondes tombe sur un accent grave. L’accompagnement habituel baisse progressivement de 24 dB et réapparaît pendant la dernière mesure. Il conserve sa position dans la boucle. Le carillon répond à la mélodie uniquement si le joueur a ramené l’agent. Le réglage Musique reste prioritaire. Revoir relance les voix de la scène et Passer les arrête.

### Validation du son

- Les sources et le paquet Android ont passé chacun 32 535 contrôles de la nouvelle séquence audio. Ils couvrent 25 passages de formation, 20 fins ordinaires et cinq escortes, les pauses, la désactivation de la musique, les relectures et les interruptions. Les cadences de test vont de 12 à 90 Hz.
- Le test des salves couvre 40 500 images de simulation et 800 délais de propagation. Pour mesurer la stéréo, le moteur a rejoué la même trajectoire devant un auditeur fixe avec un seul avion audible à la fois. Le canal gauche dépasse le droit à 2,1 s pour le premier avion et à 2,7 s pour le second, mesurés par tranches de 100 ms. Ces temps dépendent de la position et de l’orientation du joueur.
- Huit prises isolées du moteur alimentent le lecteur hors ligne. Les six pistes musicales ont une corrélation d’au moins 0,998 avec leurs sources après alignement. La suite de 42 secondes comporte six chapitres, avec un niveau intégré de −14 LUFS et une crête de −2,8 dBTP. Dans les Ardennes, le timbre du verre et celui du carillon se recouvrent. Le contrôle des films estime la contribution des deux voix avant de mesurer leurs attaques séparément.
- L’extrait de huit secondes conserve la sortie stéréo du jeu. L’enregistreur a avancé le son des tirs d’environ 35 ms. La correction au montage ramène l’écart à moins de 1 ms aux trois tirs. Le test sur les deux canaux donne une corrélation supérieure à 0,998 avec la prise. Les films longs proposent un mixage 5.1 reconstruit hors ligne et sa réduction stéréo.

### Campagne et Android

Le film de Bayeux reprend la mission 02 depuis le déploiement avec la manette simulée. Le pilote de test connaît les positions des adversaires pour orienter les sticks. Les 792 positions enregistrées correspondent au parcours témoin. Marcel arrive au point de repli après 24,46 secondes avec trois tirs du joueur, aucune détection et aucune blessure. Le montage des cinq signaux utilise des placements préparés directement aux points de sortie.

Les deux séries de scénarios préparés ont validé 25 victoires, 120 chemins et 50 distinctions. Le passage d’un profil de la 0.35.0 à la 0.36.0 conserve les résultats et l’état du réglage musical. Les 30 couples d’images du comparatif couvrent les deux modes graphiques des cinq régions. Les tests de l’écran de bilan utilisent trois formats.

L’APK ARM64 de test pèse 88 066 718 octets. Les signatures v2 et v3, la continuité du certificat, le code 36 et les 363 ressources extraites ont été contrôlés. SHA-256 de l’APK `a71511edbeccbf6032c862fb4b8aa9a7a7fea280e96a8395b75d7e8c0a9f50db`.

Les captures et prises de son proviennent de Godot 4.7.2 sous Linux. La manette et les gestes tactiles sont simulés. Rendu à pas fixe, instruments synthétiques et graphismes stylisés. L’installation sur téléphone, la cadence soutenue, le comportement du Bluetooth et la restitution multicanale matérielle restent à mesurer.

[Reproduire les prises](README.md#reproduire-les-voix-du-retour)

## 0.35.0 • 22 décembre 2026

### Les feux du repli

![Le signal de Marcel à la fin du courrier de Bayeux](docs/signal-0.jpg)

Quand une escorte réussit, la scène commence désormais au point de repli. Le bras de l’agent monte en arc de cercle. Le feu reste attaché à sa main, éclaire le tissu de la veste et produit un son localisé. Les particules suivent les positions successives du poignet, puis se dispersent avec le vent. La lumière et le crépitement varient au cours du geste. Le son est synthétisé à partir de bruit filtré, d’une attaque et de crépitements brefs.

Le mouvement de caméra est calculé en fonction du terrain et des obstacles. L’agent animé pour le plan partage les maillages de celui que le joueur vient de ramener. Le personnage de jeu est masqué et conserve sa pose. S’il n’y a pas d’angle dégagé, le survol classique reste disponible. Après 2,75 secondes, le second plan rejoint les deux avions. Les tourbillons de bout d’aile suivent leur virage sur les 25 missions. La durée reste de 6,75 secondes. En économie, la scène passe de 24 à 12 plans de fumée et de 48 à 16 étincelles, sans les tourbillons.

Le rapport laisse maintenant 30 pixels entre les lignes de base de la récompense et de la prochaine mission au format de référence. **Passer** affiche le bilan et **Revoir** rejoue le plan sans ajouter de récompense. La campagne est enregistrée avant la scène.

![La sortie du poste dans les Ardennes](docs/signal-3.jpg)

### Vérifications de la version

- Les sources puis les ressources extraites de l’APK passent chacune 41 420 contrôles de signal. Les 30 séquences couvrent cinq fronts, les deux niveaux de qualité et trois cadences de simulation, 10, 24 et 60 Hz. Les 6 350 poses de caméra comprennent la transition vers les avions. La garde minimale au sol mesurée est de 47 cm sur ces trajectoires. Les 30 relectures interrompues rendent le personnage visible et libèrent les objets du plan.
- Pour les sorties sans agent, 10 125 poses de fin, 75 passages directs et quatre changements de région ont été contrôlés. Le test tactile passe par Guider, Passer, Revoir et le bilan aux formats 1280 × 720, 1600 × 720 et 1280 × 960. Après fermeture pendant le vol de la cinquième mission, le profil redémarre sur la sixième avec ses succès. Une autre vérification reprend une sauvegarde de la 0.34.0 et confirme le quatrième galet après escorte.
- Les scénarios de campagne passent les 25 victoires, les 120 chemins et les 50 distinctions. Les vérifications complémentaires portent sur les 15 arrivées des agents, les patrouilles, les 25 premiers plans de mission, la détente, la visée, la marche, la météo et les 25 tirages du carnet.
- Le premier essai préparé dans les Vosges plaçait Lucien à 7,02 m du point de repli en tenant compte de la pente. Le pilote vérifie maintenant la distance en trois dimensions et la visibilité avant de placer le personnage. La limite du jeu reste de sept mètres.

### Images et films

Le film **Bayeux** commence au déploiement. Un pilote de test utilise des entrées de manette simulées avec trajet et visée assistés. Trois tirs, aucune blessure, victoire à 24,46 secondes. Les positions et transitions du [parcours de référence](docs/liaison-0.34.0.csv) permettent de comparer les deux versions. **Signaux** rassemble les cinq scènes d’escorte. Pour ce montage, le joueur et chaque agent ont été placés à la sortie pour tester le dernier objectif.

Les 792 lignes du parcours sont identiques sur les sources, sur le paquet et dans le rendu de la mission. Pour les deux films, les 80 contrôles de luminance en résolution réduite montrent un écart moyen maximal de 0,67 sur 255 entre les images encodées et les captures du moteur. Sur les deux pistes, la corrélation des attaques sonores situe les six allumages, les trois tirs et les quatre salves à 0,00 ms de leurs repères dans la chronologie du moteur.

Le lecteur hors ligne de Bayeux contient la version mobile sous-titrée, dix chapitres et une carte animée. La galerie des cinq fronts propose 30 comparaisons, avec six instants par scène. Chaque paire montre le rendu normal sous OpenGL et l’économie sous OpenGL ES 3.0. Ce sont deux prises distinctes. La végétation et les particules peuvent varier.

### Android et limites

APK ARM64 0.35.0, code 35, minimum Android 7, cible API 36, aucune permission. Signatures v2 et v3, alignement ZIP et ELF, continuité du certificat de test et 148 renvois Godot vérifiés. Les 349 ressources de la copie de test correspondent octet pour octet à celles de l’APK. Empreinte SHA-256 du paquet signé `3f0fddb06da74355cf2e6140ba3871cf969d46a3d0a96b83f539276ea0614f39`.

Les prises sont rendues sous Godot 4.7.2 avec Mesa sur Linux à pas fixe de 24 images par seconde. Les entrées sont simulées. La piste 5.1 des films est reconstruite après capture à partir des sons et des positions du moteur. Les pistes stéréo des films en sont dérivées. La campagne reste un prototype stylisé. Les cinq agents partagent le même modèle et le même geste. L’installation sur téléphone ARM64, la fluidité, les commandes Bluetooth et la sortie surround matérielle restent à vérifier.

## 0.34.0 • 22 décembre 2026

### Les agents de liaison

![Marcel rejoint le joueur près de Bayeux](docs/marcel.jpg)

Marcel, André, Lucien, Émile et Henri attendent au départ des missions 02, 07, 12, 17 et 22. Ces cinq civils partagent une silhouette originale en deux niveaux de détail, un béret, une écharpe rouge et une sacoche. Le bras se lève pour saluer et confirmer un ordre. La marche anime les mains libres et les pieds déclenchent un son de pas localisé. Un garde proche peut entendre l’agent. Le fusil s’abaisse à proximité et le joueur ne peut pas tirer à travers son compagnon.

**Guider** engage l’escorte à huit mètres ou moins, à vue. Le joueur peut demander **Halte** puis **Suivre** en touchant le bandeau, avec ↓ à la manette ou E au clavier. Un indicateur donne la direction et la distance, la carte affiche la lettre L. L’agent suit le terrain, contourne les obstacles et attend accroupi sur ordre. Il ne subit pas de dégâts. Le joueur peut l’ignorer, ou le laisser à distance et partir seul.

![André s’arrête sur ordre en Provence](docs/andre.jpg)

L’agent doit rejoindre un rayon de sept mètres en vue directe du point de repli. En mode Suivre, l’extraction attend son arrivée. La récompense vaut pour les cinq missions du front au prochain déploiement. Le joueur reçoit alors quatre galets au lieu de trois. Le bilan affiche le résultat et le nombre d’agents raccompagnés. Le carnet hors ligne indique le nom de chaque agent et les commandes sur les cinq fiches concernées.

### Essais de navigation, de campagne et de sauvegarde

- Les sources puis les ressources de l’APK passent chacune 12 253 contrôles d’escorte, dont 12 123 pas de simulation. Les 15 essais de navigation placent le joueur au repli et laissent l’agent parcourir le trajet depuis le départ. Les cinq agents arrivent à 10, 24 et 60 Hz. Le plus long trajet mesuré atteint 199,46 m en Rhénanie. Les essais couvrent aussi le tir bloqué, la reprise de marche, le départ seul et le bonus sur les 25 déploiements.
- Les simulations de campagne conservent les 25 victoires, les 120 chemins et les 50 distinctions. Les contrôles du paquet couvrent aussi 50 recherches en patrouille, 50 itinéraires sur 15 000 pas, 36 dispositions tactiles, 72 gestes de gâchette et 25 premiers survols à la manette. Les 25 clichés du carnet ont été comparés aux fichiers produits par le moteur.
- Un premier processus crée un profil vierge de liaison avec les ressources de la 0.33.0. Un deuxième termine la mission 02 en 0.34.0 avec Marcel. Un troisième ouvre la mission 03 avec quatre galets, conserve les missions 01 et 06, le nouveau succès et le réglage de musique. Ce test de sauvegarde utilise un répertoire de données Linux isolé.

### Le courrier de Bayeux

![Marcel rejoint le point de repli à la fin des quatre secondes de discrétion](docs/attente-marcel.jpg)

Le pilote de test connaît les positions des gardes et des objectifs. Il simule les sticks, les gâchettes, la course et la croix directionnelle dès le déploiement. Il franchit le poste, récupère la sacoche et attend Marcel à la sortie sans déplacement forcé ni validation artificielle des objectifs. La réussite intervient après 24,46 secondes de jeu avec trois tirs et 100 % de vitalité. Ce temps mesure un parcours assisté. La [télémétrie de Bayeux](docs/liaison-0.34.0.csv) conserve les positions, les tirs et les transitions jusqu’au rapport.

Les deux prises courtes de douze secondes couvrent les trois ordres, le retour de l’agent et la visée. Marcel utilise 235 événements tactiles simulés et André les entrées d’une manette simulée. La trajectoire de Normandie est identique sous OpenGL et sous OpenGL ES 3.0 logiciel. Dans le lecteur de Bayeux, le trait plein représente le joueur, les pointillés représentent Marcel.

Les 792 lignes du parcours sont identiques dans le test sans affichage des sources, dans celui des ressources extraites de l’APK et dans le rendu du film. Le temps de mission s’arrête à la victoire, le film continue avec la cinématique et le bilan. Le rapport reste immobile entre les images 758 et 777. Sur cet écran, la ligne de récompense de l’agent est très proche du titre de la prochaine mission.

Au premier encodage de Bayeux, aligner le son sur les tirs du joueur retardait certaines salves de 48,81 ms en stéréo. Le film complet utilise maintenant la même chronologie pour les deux pistes. Sur les trois tirs et les quatre salves de ce film, la corrélation mesure un écart de 0,00 ms avec les événements journalisés. Sur les trois films, 100 images de contrôle ont été comparées au rendu du moteur, avec un écart moyen maximal de 0,71 sur 255 en luminance réduite. Le film mobile garde les 792 images et le même flux AAC stéréo, avec dix sous-titres français facultatifs. Le lecteur hors ligne intègre cette version et propose huit chapitres. Le test JavaScript vérifie les 48 arrêts sur image et les deux tracés à chaque instant de la vidéo.

### Paquet et limites

APK ARM64 0.34.0, code 34, minimum Android 7, cible API 36, aucune permission. Signatures v2 et v3, alignements ZIP et ELF et continuité du certificat de test avec la 0.33.0 vérifiés. Les 344 fichiers de ressources de la copie de test correspondent à l’APK. Son empreinte SHA-256 est `93474ccbdb2a96f9ac3f2906cc2514bd0b268b246e7759109ba22af39fcf889e`.

Le rendu reste celui d’un prototype stylisé. Les prises sont calculées sous Godot 4.7.2 avec Mesa sur Linux, à pas fixe de 24 images par seconde. Les deux essais d’ordres gardent la stéréo du jeu. Les pistes 5.1 sont reconstruites hors ligne avec les sons et les positions du moteur. La stéréo de Bayeux est dérivée du mixage 5.1. Le téléphone ARM64, la manette physique, l’installation par mise à jour et les performances en conditions réelles restent à vérifier.

## 0.33.0 • 22 décembre 2026

### Perdre la trace

![Le chef de poste donne le signal en Normandie](docs/ordre-patrouille.jpg)

Après un contact confirmé, le dernier témoin qui perd le joueur de vue lève le bras. Il avance vers le dernier point observé. Un compagnon se décale en fonction du dernier déplacement visible, un troisième reste au poste et s’accroupit. Le signal reste local au poste, jusqu’à 27 m à découvert et 14 m à travers un obstacle. Chaque garde conserve sa propre perception. Un nouveau contact ou un bruit assez proche peut interrompre sa recherche.

Le bandeau **Ratissage** et sa barre donnent le temps de recherche restant. Six secondes sans nouvelle piste suffisent pour que les gardes regagnent leur poste. Pendant le tournage en Normandie, le plan en hauteur a révélé qu’un garde traversait les croisillons métalliques. Les vingt éléments de barrage de ce front participent désormais à la navigation, aux collisions et aux lignes de vue. Leur volume reste approximatif.

![Repli derrière le camion, accroupi](docs/abri-camion.jpg)

### Essais de recherche

Les 51 735 contrôles par exécution couvrent les 25 missions à raison d’une cadence par mission parmi 10, 24, 30, 60 et 90 Hz. Sur chaque front, les cinq cadences sont représentées. Les deux replis silencieux vers des points opposés produisent les mêmes transformations des trois gardes. Le test vérifie aussi la reprise de contact, un son proche, un témoin isolé, l’expiration de la recherche et un détour imposé autour des croisillons. Ce dernier contrôle échouait avec le premier export, avant la correction des obstacles.

Une autre série de 15 200 contrôles exerce les 25 postes, deux fois chacun avec des déplacements de sens opposé. Les 50 recherches incluent une progression latérale et un garde en guet. Les deux séries passent sur les sources puis sur les ressources du nouvel APK. Les 50 parcours de patrouille historiques totalisent 15 000 pas sans échec.

### Version de test

APK ARM64 de 86 942 263 octets, code 33, Android 7 minimum et cible API 36. Paysage, aucune permission demandée. Signatures v2 et v3 et alignements vérifiés. Certificat identique à celui de la 0.32.0. Empreinte SHA-256 `0ca073e7334e8f8021bfeffdb5f4dfb83569966757b6ba131f8601c6f04caf41`. Les 340 ressources du paquet de test correspondent octet pour octet à celles de l’APK.

Les tests automatisés terminent les 25 missions, vérifient 120 itinéraires et 50 distinctions sur les sources et le paquet. Les essais comprennent 36 dispositions tactiles, 72 gestes, 25 relevés à la manette simulée et la conservation des réglages et de la progression. Les 31 vues de l’oculaire ont été contrôlées sous OpenGL ES 3.0 avec Mesa.

### Deux caméras, une fuite

En mission 01, les deux prises de 12 secondes partent du déploiement et envoient 198 événements tactiles. Les gardes repèrent le joueur à l’image 38. Le camion interrompt le contact à l’image 46. La barre disparaît à l’image 190. Les équipiers commencent leur retour une image avant le chef, selon l’ordre de mise à jour. Le joueur termine à 100 points de vie, sans avoir tiré.

Le [relevé des trajectoires](docs/ratissage-0.33.0.csv) conserve les 288 états de la séquence. Les trois gardes partagent le dernier point visible, même lorsque le joueur s’en éloigne de 4,71 m. Avant le premier retour, les déplacements nets du chef et du garde de flanc atteignent 10,05 et 9,89 m. Le guetteur reste en place. Les positions, les rôles et les animations concordent sur les deux prises et le contrôle OpenGL ES 3.0. Les 288 relevés sonores des films coïncident hors identifiants internes.

Les 42 captures témoins donnent un écart moyen maximal de 0,71 sur 255 en luminance réduite pour les deux MP4. Les mêmes vues contrôlées dans les deux moitiés de la vidéo verticale donnent au plus 1,71 sur 255. Elle reprend la piste stéréo du joueur à l’identique. Le lecteur hors ligne réunit les 21 paires et les trajectoires, avec sept temps forts. Le carnet présente les 25 sujets photographiques et un guide de repli en trois images.

En Rhénanie, le pilote de test reproduit la course, l’orientation au stick et le suivi de l’avion à la lunette. Le premier relevé arrive après 5,29 s. Les 17 images témoins concordent avec le film de 7 s. Dans les Ardennes, 181 événements tactiles commandent la visée, le tir sur la radio à l’image 76, le rechargement et le déplacement. Le tir reste couvert par le bruit des détonations.

Les films sont calculés à 24 images par seconde dans Godot sur Linux avec Mesa, à partir des ressources embarquées. La caméra extérieure sert uniquement à la capture. Les pistes 5.1 sont reconstruites hors ligne à partir des événements sonores. Le jeu garde sa sortie stéréo spatialisée. Installation, performances, latence, autonomie, manette physique et écoute multicanal restent à vérifier sur matériel réel. Les personnages restent stylisés et les cinq secteurs ouverts délimités. Le prototype reste en deçà du photoréalisme AAA.

## 0.32.0 • 22 décembre 2026

### À couvert

![Course en Normandie, le fusil en travers du torse](docs/course-normandie.jpg)

Le personnage accompagne désormais les pas latéraux avec les bras. En course, il abaisse le fusil et l’oriente en travers du torse. À l’arrêt, la crosse remonte un peu puis se stabilise. Le geste dépend de la vitesse horizontale réellement parcourue, mesurée après la résolution des collisions. Son amplitude augmente progressivement entre 3,85 et 6,4 m/s avec la commande de course active. Une marche lente au stick ou un déplacement bloqué ne provoque pas de sprint sur place.

![Retrait devant le capot](docs/course-capot.jpg)

Devant un obstacle, un segment de 1,42 m placé à hauteur du fusil mesure le dégagement. La pose de retrait atteint son maximum à 42 cm. Les volumes proches sont remis en mémoire après un déplacement de 55 cm. Un volume complémentaire reprend la position, le tangage et le roulis de chaque capot sans modifier les collisions du joueur. Cette approximation ne représente pas chaque détail du modèle.

Les deux poses utilisent un amortissement critique. La rotation de l’ensemble précède l’alignement de l’oculaire. La main reste attachée à la poignée pendant les changements de posture. Le recul et le maniement de la culasse ont la priorité. Le système ne déplace pas la caméra et ne modifie ni le calcul du tir ni les dégâts.

### Contrôles des mouvements

Les 6 326 contrôles de posture par exécution couvrent les 25 missions avec les profils normal et Éco. La simulation compare les cadences de 24, 30, 60, 90 et 120 Hz sur chacun des cinq fronts. Sont aussi vérifiés le passage de la marche à la course à la manette, les interruptions, la remise à zéro, le tir immédiat et le rechargement. Les contrôles du mécanisme et de la lunette totalisent respectivement 15 357 et 6 790 vérifications.

Sur les sources comme sur le paquet Android, le contrôle des 43 camions donne 5 644 vérifications sans échec. À deux hauteurs, 64 points par véhicule permettent de comparer la recherche locale à un examen de tous les volumes. Le maximum observé pendant ces parcours est de quatre volumes proches à tester. Les contrôles incluent un demi-tour devant le capot et vérifient que les volumes de navigation sont intacts.

Le [relevé de 30 poses](docs/course-0.32.0.csv) compare les deux versions avec les mêmes gestes tactiles en Normandie. Les positions horizontales, le cap, la phase des pas et la progression de la visée correspondent aux 240 instants enregistrés, à la précision du relevé. Sur la moitié basse de l’image, l’écart moyen des canaux RVB atteint 14,35 sur 255 à l’image 33 en course et 17,35 à l’image 69 contre le camion. À l’image 131, lunette en place, l’écart est nul.

Le comparateur hors ligne réunit 60 captures, onze raccourcis et trois courbes de 240 points. Les mesures proviennent des PNG originaux. Le contrôle des 30 poses entre OpenGL et OpenGL ES 3.0 donne un écart moyen de 0,415 sur 255, avec un maximum de 0,938. Le contrôle ES et la prise de référence en 0.31.0 dessinent les images sélectionnées, avec des instants de préparation. Le film 0.32.0 est rendu en continu. Les effets de particules peuvent donc varier.

### Version de test

L’APK ARM64 de 86 938 038 octets porte le code 32. Android 7 minimum, cible API 36, paysage, aucune permission demandée. Signatures v2 et v3 et alignements ZIP et ELF vérifiés. Même certificat de test que la 0.31.0. Les 338 fichiers du paquet d’essai ont été comparés octet par octet aux ressources de l’APK signé. Les 144 renvois Godot sont résolus. SHA-256 de l’APK `376317e943d4b298e9bda8d309e156ab3b47c5c88a9f7b0075dfe3229e447c9f`.

Les tests automatiques terminent 25 missions et vérifient 120 itinéraires et 50 distinctions sur les sources puis sur les ressources Android. Les contrôles des commandes couvrent 36 dispositions tactiles, 72 gestes à la lunette et 15 essais de changement de périphérique. Les 525 contrôles de météo de la version précédente restent valides.

### Prises de jeu

- **Course** suit dix secondes d’approche en Normandie, avec 37 événements tactiles simulés. Le personnage quitte la protection du capot et lève la lunette.
- **Ardennes** montre douze secondes de la mission 16. Le tir de l’image 76 détruit la radio pendant le grondement, avant le rechargement et un déplacement de 8,50 m.
- **Manette** montre sept secondes de la mission 21 en Rhénanie. Les commandes simulées comprennent les deux sticks, L3 et LT. Le personnage parcourt 12,79 m et le relevé est obtenu après 5,29 s.

Le contrôle vidéo compare 68 images témoins aux prises du moteur. L’écart moyen maximal par témoin est de 0,72 sur 255 en luminance. Les trois thèmes, six salves et six échos sont contrôlés. Le premier test sonore comptait les tirs spatialisés des gardes comme des tirs du joueur. Le contrôle corrigé distingue huit tirs des patrouilles et un seul tir du joueur sur les trois prises.

**À couvert** réunit les trois prises dans un montage de 29 s à 24 images/s, 960 × 540 en stéréo. Les originaux en 1 280 × 720 proposent la stéréo du jeu et un mixage 5.1 reconstitué hors ligne. Les pilotes externes simulent les entrées et dirigent la visée pendant les captures. Ils sont exclus du jeu livré.

Prototype stylisé. Les rendus proviennent de Godot 4.7.2 sur ordinateur avec Mesa llvmpipe. Aucun appareil Android n’était connecté. Installation, performances sur téléphone, autonomie, manette physique et sortie multicanale restent à valider.

## 0.31.0 • 22 décembre 2026

### Le vent des cinq fronts

![Deux avions au-dessus de la route du clocher](docs/ciel-normandie.jpg)

En Normandie, le soleil bas éclaire maintenant la chaussée dans l’axe du village. Un voile gagne la route pendant le survol. Le départ de Provence se dégage plus vite. Dans les Vosges et les Ardennes, la lumière revient entre les arbres. En Rhénanie, une nappe plus sombre traverse la zone industrielle.

Pour chaque région, `weather.gd` définit une altitude, une vitesse de vent, un seuil de condensation, une opacité et une position initiale. Le ciel et le terrain lisent la même texture périodique de densité de 1 024 × 1 024 pixels. Le premier projette le regard sur le plan des nuages, le second y projette la direction du soleil depuis chaque point au sol. Le ciel ajoute un détail plus fin et un liseré clair côté soleil. Les deux couches partagent la même horloge. Les directions de lumière des reliefs lointains de Normandie et de Rhénanie ont été recalculées.

La carte et la pause suspendent le vent. Une nouvelle tentative recommence dans les mêmes conditions. Le mode Éco maintient le panorama et une couche fixe, sans détail fin ni ombre nuageuse au sol. Les flocons conservent leur animation. Les reflets sur l’arme, les façades et les véhicules utilisent le panorama réorienté sans reproduire le déplacement des nuages. Le changement de lumière ne modifie ni la visibilité calculée par les gardes, ni la trajectoire des tirs.

### Contrôles du ciel et du terrain

![Même direction dans les Vosges au départ et 24 secondes plus tard](docs/ciel-vosges.jpg)

Dans les Vosges, deux vues à 24 secondes d’intervalle. Seule l’horloge du vent a été avancée entre les prises du ciel.

- 525 vérifications par exécution sur les sources puis sur les ressources Android, avec 25 missions et quatre cadences de simulation de 24 à 120 Hz. Elles couvrent la direction du soleil, la projection, le passage d’une période à la suivante, la remise à zéro et les interruptions.
- 45 images de contrôle à 0, 12 et 24 secondes, avec deux angles fixes en qualité normale et un en mode Éco. En qualité normale, entre le départ et la fin, l’écart absolu moyen des canaux RVB dans le haut du ciel va de 1,59 à 14,61 sur 255 selon la région. Au centre du terrain, il va de 0,97 à 9,98. En Éco, les 225 premières lignes restent identiques sur quatre fronts. Avec les flocons des Ardennes, au plus 0,057 % des pixels de cette zone changent.
- [50 paires de vues](docs/atmosphere-0.31.0.csv) avec les mêmes caméras que la 0.30.0, sur cinq régions, cinq cadrages et deux qualités. Leur total passe de 9 242 à 9 231 appels de dessin et de 6 607 792 à 6 582 108 primitives. Le changement d’orientation du soleil modifie aussi les ombres visibles. Ces totaux ne mesurent ni les calculs par pixel ni la fluidité sur un appareil.
- 596 338 contrôles du relief dont 8 120 comparaisons de raccords par exécution. 15 357 contrôles du fusil et 6 790 contrôles de l’optique sur le paquet Android. 25 missions terminées automatiquement, 50 distinctions et 120 trajets vérifiés sur les sources puis sur les ressources exportées.

### Version de test

APK ARM64 de 86 933 813 octets, code 31, minimum Android 7, cible API 36. Certificat de test conservé, signatures v2 et v3 et alignement ZIP et ELF vérifiés. Le paquet d’essai contient les 336 fichiers de ressources Android, vérifiés octet par octet et reliés par 143 renvois Godot. SHA-256 de l’APK `fd51f0738dd8dbb40768bdbd1342a11cd24a71382cbd6113406006c9f0d897ef`.

La capture utilise Godot 4.7.2 sur ordinateur avec Mesa llvmpipe. Les prises à vitesse normale rejouent des commandes tactiles. La visée est pilotée par un script externe au jeu distribué. Le tir de la mission 16 détruit la radio à l’image 76 pendant le grondement. Le personnage parcourt ensuite 8,50 m. Les 36 configurations tactiles, 72 gestes à la lunette et 15 changements de périphérique simulés passent. Le carnet hors ligne présente un exemple photographique pour chacune des 25 missions.

**Ciels** réunit cinq travellings de trois secondes. Le vent y est accéléré douze fois, avec la musique et l’ambiance du jeu à vitesse normale en stéréo. Les 14 images témoins avant le fondu final correspondent aux captures du moteur, avec un écart moyen maximal de 0,52 sur 255 en luminance. Le comparateur autonome présente 50 paires de vues de jeu et 15 paires à caméra fixe. Le rapport de la 0.30.0 peut toujours être régénéré avec le même CSV.

Dans les Ardennes, les 288 images de la séquence ont aussi été rendues en continu avec OpenGL ES 3.0. Sur 22 paires d’images témoins, l’écart absolu moyen entre OpenGL et OpenGL ES est de 0,056 sur 255, avec un maximum de 0,128 par image. Les 31 vues de l’oculaire passent sous OpenGL ES. Les deux pilotes partagent le même moteur logiciel Mesa sur ordinateur.

Les essais de navigation couvrent 50 trajets de patrouille et 15 000 pas de simulation. La reconnaissance compte 416 contrôles par exécution, dont 33 passages et 8 doubles. La manette simulée a permis un premier relevé dans les 25 missions. La suite inclut aussi 1 202 vérifications de détente, 6 450 contrôles sonores et 3 900 poses d’ouverture par exécution.

**Vallées** montre les cinq départs en 20 secondes, avec un déplacement de 7,05 à 7,35 m selon la région. **Ardennes** suit la mission 16 pendant 12 secondes. Les 62 images témoins des deux films correspondent aux captures du moteur. Les cinq thèmes, 12 détonations, 12 échos et le tir contre la radio sont vérifiés. Les deux films proposent la stéréo du jeu et un mixage 5.1 reconstruit hors ligne. **Traversée mobile** réunit ces prises en 32 secondes, 960 × 540, 24 images/s et stéréo.

Le jeu reste un prototype stylisé. Aucun appareil Android n’était connecté pour confirmer l’installation, la fluidité, l’autonomie, les commandes physiques ou le son multicanal sur matériel.

## 0.30.0 • 22 décembre 2026

### Les cinq vallées

![Camions et avions en Normandie](docs/vallees-normandie.jpg)

Sur chaque front, le sol se compose de 25 parcelles de 120 mètres de côté. Sous le joueur, le maillage de trois mètres conserve ses diagonales et ses hauteurs. En vue normale à 54°, les sommets intermédiaires rejoignent progressivement le relief de six mètres entre 56 et 103 mètres de la caméra. La lunette repousse ces seuils en fonction de son champ de vision. Le calcul de collision et les positions des patrouilles restent inchangés.

Pour une parcelle entièrement lointaine, le moteur passe de 3 200 à 1 032 triangles et de 1 681 à 597 sommets. Chaque bord conserve un point tous les trois mètres, y compris au contact d’une parcelle détaillée. Les seuils de changement de maillage sont décalés de quatre mètres pour éviter les allers-retours lorsque le joueur hésite au bord d’une zone. Les deux maillages restent en mémoire.

Les gardes partagent leur squelette avec une silhouette simplifiée réservée aux ombres. Les sacoches et les radios réutilisent également leur forme lointaine pour projeter une ombre. La lunette continue d’afficher le modèle détaillé. Les graduations de la boussole et celles du réticule sont regroupées par série.

### Mesures sur le rendu

Les [50 comparaisons](docs/terrain-0.30.0.csv) utilisent les ressources extraites des APK 0.29.0 et 0.30.0, sur le même ordinateur sous Godot 4.7.2 et Mesa llvmpipe. Chaque région fournit cinq vues en mode normal puis en Éco. Les positions, rotations et angles de caméra concordent dans toutes les paires. Les compteurs de Godot incluent les ombres et l’interface.

| Vues | Primitives en 0.29.0 | Primitives en 0.30.0 | Baisse |
|---|---:|---:|---:|
| Cinématique | 1 379 396 | 1 225 964 | 11,12 % |
| Route | 1 739 356 | 1 518 220 | 12,71 % |
| Flanc | 1 385 078 | 1 220 310 | 11,90 % |
| Lunette ×6 | 1 683 302 | 1 520 970 | 9,64 % |
| Lunette ×10 | 1 284 660 | 1 122 328 | 12,64 % |
| **Total** | **7 471 792** | **6 607 792** | **11,56 %** |

Les appels de dessin cumulés passent de 9 442 à 9 242. Certaines vues, notamment à la lunette en Éco, conservent les mêmes compteurs. La réduction du travail géométrique s’accompagne d’un calcul supplémentaire par sommet du sol et d’un coût mémoire pour les doubles maillages. Il reste à mesurer l’effet sur la fluidité, la chauffe et l’autonomie avec un téléphone.

L’écart absolu moyen entre les PNG de 1 280 × 720 atteint 0,122 sur 255 par canal. L’écart moyen le plus élevé est de 0,867 sur la cinématique normande. La plus grande proportion de pixels avec un écart supérieur à 32 sur au moins un canal est de 0,078 % en Rhénanie à ×6. Le comparateur hors ligne affiche les aperçus et les cartes des écarts calculées sur les originaux. Le test Node parcourt les cinq régions et les deux niveaux de qualité.

### Vérifications

- 596 338 contrôles sur les sources, puis sur les ressources de l’APK. Le test examine le sens des triangles, les arêtes, les hauteurs, 8 120 raccords, les liaisons au squelette et les changements de maillage lors de déplacements et de variations du champ de vision.
- 25 missions terminées automatiquement, 120 itinéraires et 50 distinctions sur chaque exécution de la campagne. Les tests couvrent aussi 36 configurations d’écran, 72 gestes à la lunette, le passage entre périphériques et la persistance des réglages.
- APK ARM64 code 30 pour Android 7 ou ultérieur. Le certificat correspond à celui de la 0.29.0. Les signatures v2 et v3 ainsi que l’alignement sont vérifiés. Les 329 ressources correspondent octet pour octet au paquet de test. Les 141 renvois d’importation et de compilation aboutissent à des fichiers présents. Cinq tests unitaires couvrent entre autres les ressources manquantes et les paquets modifiés.

### Prises de jeu

![Le poste radio des Ardennes à la lunette](docs/vallees-radio.jpg)

Le film de vingt secondes traverse les cinq fronts dans l’ordre de la campagne. Les commandes tactiles simulées font avancer le joueur de 7,06 à 7,35 m par extrait, au départ des missions 01, 06, 11, 16 et 21. La prise des Ardennes dure douze secondes. Le joueur détruit le poste radio pendant une salve, recharge et avance de 8,50 m. Le test compte 181 événements tactiles. La visée automatique appartient uniquement au pilote de tournage.

Un premier essai rapide omettait l’éclair de la salve à l’image 46. Les prises continues sous OpenGL et OpenGL ES le montrent toutes les deux. Le même raccourci sur les deux pilotes reproduisait l’omission. Le test rapide dessine désormais les instants qui précèdent les deux éclairs. Sur l’image 46 sous OpenGL ES, son écart moyen avec la prise continue passe de 1,041 à 0,046 sur 255.

La comparaison des 62 images témoins avec les films donne un écart moyen maximal de 0,79 sur 255 en niveaux de gris. Les contrôles retrouvent les cinq thèmes, douze détonations et douze échos. Après synchronisation, le décalage maximal des salves est de 10,81 ms sur les pistes stéréo.

Les prises proviennent du moteur sur ordinateur. La première piste des originaux reprend le son stéréo du jeu synchronisé, la seconde reconstitue le 5.1 à partir des événements de la partie. Le montage mobile conserve la stéréo. L’installation sur appareil, la manette physique et l’écoute sur des enceintes multicanales restent à valider. Le jeu conserve un rendu stylisé.

## 0.29.0 • 22 décembre 2026

### La détente progressive

![Visée fine à la manette en Normandie](docs/detente-manette.jpg)

La dernière ligne de **Commandes** propose désormais deux vitesses pour corriger le point de visée sans quitter la lunette. Le joueur peut conserver la commande directe ou réduire la rotation à 50 % ou à 25 % durant la préparation du tir. Le réglage se conserve localement. Les anciennes sauvegardes et les valeurs invalides reprennent le mode direct.

Avec une gâchette analogique, les deux traits de la jauge correspondent à 23 % et 82 % de la course de RT. Entre les deux, des arcs verts encadrent le réticule et le stick droit permet de corriger la visée. Une pression complète déclenche un seul coup. Il faut redescendre sous 14 % pour réarmer. Si le joueur relâche LT pendant la préparation, il peut sortir de la lunette sans déclencher un tir à la hanche.

![Annulation tactile dans les Ardennes](docs/detente-annulation.jpg)

Au pouce, maintenir **Tir** permet de déplacer le réticule directement depuis le bouton ou avec un second doigt. Le relâchement commande le tir après application du dernier mouvement de caméra. Descendre de 94 unités à la taille normale suffit à annuler. La distance suit la taille des boutons. L’annulation reste acquise même si le doigt remonte. Le passage en pause, la perte de la lunette, le rechargement et le changement de périphérique interrompent la préparation. L’indication change de côté pendant l’affichage d’un cliché.

### Vérifications

- Le test de la détente exécute 1 202 contrôles sur les sources, puis autant sur les ressources Android. Il couvre les 25 missions et cinq cadences de simulation de 24 à 120 Hz. Les essais incluent l’annulation par le système, la déconnexion, les rebonds de gâchette et les entrées simultanées.
- [Les 300 mesures](docs/detente-0.29.0.csv) couvrent deux zooms, les cinq zones mortes, les trois modes et les deux périphériques. À ×10, avec les sensibilités par défaut, un glissement de 60 unités produit 0,89°, 0,45° ou 0,22° de rotation. Le guide hors ligne associe ces mesures à huit captures. Le test Node vérifie les états du curseur, les gestes tactiles, le clavier et les 60 valeurs du graphique.
- Les tests sur trois formats d’écran contrôlent 36 configurations et 72 gestes sur les 18 vues à la lunette. La relecture de la sauvegarde confirme la persistance de la nouvelle option et de la progression. Les 15 changements de périphérique passent sur le paquet de test.
- Les 25 missions se terminent automatiquement sur les sources et le paquet. Les essais couvrent aussi 120 itinéraires, 50 parcours de patrouille, 416 contrôles de reconnaissance et 75 interruptions des cinématiques.
- L’APK ARM64 code 29 conserve le certificat de la 0.28.0. Signatures v2 et v3 et alignement vérifiés. Les 327 fichiers du paquet de test correspondent octet pour octet aux ressources de l’APK.

### Deux prises de jeu

En Normandie, le pilote simule la manette en **Fine 50 %**. Dans les Ardennes, il simule l’écran tactile en **Fine 25 %**. Chaque prise comporte une annulation, un passage au zoom ×10, un tir qui valide le premier objectif, un rechargement et une avancée d’environ dix mètres. Le pilote de test oriente automatiquement la caméra par les commandes du jeu. Le joueur règle lui-même sa visée dans l’APK.

Les deux films sont enregistrés sous Godot 4.7.2 avec les ressources Android. La première piste reprend la stéréo du jeu synchronisée au tir. La seconde propose une reconstruction 5.1 hors ligne à partir des événements de la partie. Dans les Ardennes, sur 35 paires d’images, l’écart absolu moyen entre OpenGL et OpenGL ES 3.0 atteint 0,020 sur 255 par canal. Les deux rendus utilisent Mesa llvmpipe sur ordinateur.

Chaque prise dure douze secondes à 24 images par seconde. Le contrôle des 35 images témoins de chaque prise relève un écart moyen maximal de 0,68 sur 255 en niveaux de gris. Les quatre pistes contiennent les sept battements attendus, la reprise de souffle et les deux échos. Le décalage du tir mesuré après synchronisation atteint au plus 0,08 ms.

L’installation, la fluidité sur téléphone, la course réelle des gâchettes Bluetooth et l’écoute sur un ensemble multicanal restent à tester. Le rendu reste celui d’un prototype stylisé.

## 0.28.0 • 22 décembre 2026

### Le souffle et la pierre

![Pulsation à la lunette au début de la retenue](docs/souffle-visee.jpg)

À la lunette, maintenir LB ou activer Souffle fait entrer « Suspens », une partie originale de cordes frottées et pincées. Elle partage la boucle de 48 secondes et les huit mesures de six secondes des autres parties. Le thème régional recule progressivement et revient quand le joueur respire. Le bouton Musique permet de conserver uniquement le son de la scène, y compris les battements et la reprise de souffle.

Le point en bout de jauge suit la même impulsion que le son. Le pouls fictif passe de 62 à 106 battements par minute à pleine santé et peut accélérer encore si le personnage est blessé. Les doubles battements laissent une place aux fréquences audibles sur de petits haut-parleurs. La réserve de souffle garde sa durée de cinq secondes. La mécanique de visée et le niveau de bruit transmis aux gardes restent inchangés.

![Fin de la retenue sur le poste radio des Ardennes](docs/pouls.jpg)

Le coup de feu du joueur peut maintenant revenir depuis deux surfaces du décor. Le moteur examine les grands volumes de collision, limite les tests de visibilité à dix et choisit des directions distinctes. Il tient compte du trajet aller et de la position de l’auditeur au retour. Un obstacle sur le trajet du retour atténue le son. Les positions restent fixes dans le monde quand le joueur pivote. La carte et la pause suspendent les retours.

Ces réflexions restent une approximation fondée sur les volumes de collision. La prise de son du fusil conserve sa réverbération intégrée. Les façades ne font pas l’objet d’une simulation acoustique complète.

### Vérifications

- Sur les sources puis sur les ressources Android, 6 450 contrôles par exécution couvrent les cinq régions et les cadences de 24, 30, 60 et 90 pas par seconde. Le test compte 140 pulsations et 42 retours potentiels aux 25 points de départ. Il vérifie la reprise, la désactivation de la musique et les appuis rapides.
- Un enregistrement stéréo isolé place un mur à gauche puis à droite à 24 m. L’écart mesuré entre les canaux est de 10,46 dB. Le retour à 67 m est plus faible de 14,36 dB. Sans mur, le dernier intervalle reste silencieux. Le décalage entre l’événement du moteur et le son enregistré ne dépasse pas 8,81 ms pendant ce contrôle.
- Les 25 missions automatisées se terminent sur les sources et le paquet de test. Les contrôles portent aussi sur 120 trajets, 50 distinctions, les premiers survols au stick simulé, 36 dispositions tactiles, 15 passages de commandes et les 75 interruptions des cinématiques.
- Le paquet ARM64 code 28 conserve le certificat de la 0.27.0. Les signatures v2 et v3, les alignements et la correspondance octet pour octet des 325 fichiers de ressources sont vérifiés.

### Films et écoute

Dans chaque prise de douze secondes, les commandes tactiles simulées activent la visée, la retenue et le zoom ×10 avant le tir. Le premier objectif est validé, le joueur recharge puis avance d’environ dix mètres. En Normandie, les deux retours proviennent de surfaces à 11,4 et 27,9 m. Dans les Ardennes, deux surfaces à 30,1 et 33 m répondent de part et d’autre du joueur. Le pilote de test suit automatiquement la cible. Ce suivi est absent de l’APK.

Les 34 images témoins de chacune des deux prises sont comparées aux films compressés. Dans les Ardennes, les 34 paires OpenGL et OpenGL ES 3.0 présentent un écart absolu moyen de 0,039 sur 255. Ces mesures utilisent Mesa llvmpipe sur ordinateur. Le rendu à 24 images par seconde pour les films ne renseigne pas sur la cadence du téléphone.

Le lecteur hors ligne propose deux scènes et huit pistes reconstituées à partir des événements du moteur. Il permet d’isoler le pouls et le souffle, les cordes, les échos ou les sons restants. Un test sous Node vérifie les données PCM et simule la lecture, la pause, le changement de scène et les commandes de mixage. Une copie musicale stéréo de 48 secondes permet aussi d’écouter « Suspens » seul.

Le montage stéréo applique au son enregistré des raccords de 32 ms pour compenser les différences de latence entre les effets locaux et spatialisés. Sur les quatre pistes des films définitifs, les sept battements, la reprise de souffle, le coup de feu et les deux réflexions de chaque prise sont détectés. Le décalage maximal par rapport au journal des événements atteint 38,23 ms pour le pouls et 13,84 ms pour les façades, soit moins d’une image à 24 images par seconde. La piste alternative 5.1 est reconstruite hors ligne.

Le jeu reste un prototype stylisé. La tenue en charge, le haut-parleur et le casque sur Android, la manette physique et l’écoute sur six enceintes demandent encore des essais matériels.

## 0.27.0 • 22 décembre 2026

### Du ciel à la route

![Le transport traverse la formation au-dessus du clocher en Normandie](docs/parachutistes.jpg)

En Normandie et en Provence, les parachutistes descendent en formation derrière le clocher ou le moulin. Les voiles à 24 panneaux ont un évent central, des suspentes et un bord festonné. Le vent décale les silhouettes et les fait osciller à des rythmes différents. La caméra s’élève davantage vers le ciel en Provence.

![Impact sur le bas-côté dans les Ardennes](docs/poudreuse.jpg)

Dans les Vosges, les Ardennes et en Rhénanie, un impact projette de la terre ou de la neige. Le souffle anime la caméra quand le son arrive. Le moteur calcule ce retard à partir de la distance au point d’impact, à 343 m/s. Une seconde source sonore joue le retour de l’écho. La fumée suit le vent et reste dans la scène au changement de plan. Interrompre l’ouverture coupe les deux sources et retire les effets.

Ces événements servent à la mise en scène. Le joueur ne peut pas rejoindre les parachutistes et les explosions ne modifient ni les patrouilles ni le terrain. Le chronomètre des objectifs démarre après l’introduction. On peut toujours la passer.

### Coût de rendu

En mode Éco, six parachutes descendent au lieu de douze. Les impacts utilisent 26 particules de fumée au lieu de 64 et la lumière mobile est désactivée. Les [mesures des dix vues](docs/cout-ouverture-0.27.0.csv) indiquent un appel de dessin supplémentaire pour le largage et trois pour l’impact. Sur la vue normande en mode normal, les douze parachutes ajoutent 21 072 primitives. En Provence, la comparaison prend également en compte le nouveau cadrage. Les compteurs de géométrie ne mesurent ni le temps GPU ni la fluidité sur téléphone.

### Vérifications

- Sur les sources et sur le contenu de l’APK, 3 900 instants contrôlés par exécution couvrent les 25 missions dans les deux réglages graphiques. Les tests suivent 180 parachutes et 30 impacts. Le point sous les pieds le plus proche du terrain est à 5,78 m sur les instants échantillonnés.
- Les 12 025 positions de caméra et les 75 interruptions passent le contrôle. Les simulations de campagne se terminent sur les 25 missions et vérifient 120 trajets, 50 distinctions et 416 contrôles de liaison aérienne.
- Sur le paquet de test, un pilote utilisant les sticks et la gâchette simulés réussit les 25 premiers survols. Les tests couvrent aussi 36 dispositions tactiles, 15 passages de commandes et 50 parcours de gardes sur 15 000 pas.
- L’APK ARM64 porte le code 27 et conserve le certificat de la 0.26.0. Les signatures v2 et v3 et les alignements sont vérifiés. Les 315 fichiers de ressources correspondent octet pour octet au paquet utilisé par Godot 4.7.2.

### Images et films

![Après le tir, retour vers le point de repli](docs/repli-normand.jpg)

*Du ciel à la route* suit la première mission sans coupe pendant 14 secondes. Au terme des huit secondes d’ouverture, le pilote injecte les commandes tactiles. Le tir est couvert par le bruit du survol. Le premier objectif est validé et le joueur parcourt 12,6 m. *Les cinq fronts* réunit les trois premières secondes des missions 01, 06, 11, 16 et 21. Le montage mobile enchaîne les deux films en stéréo.

Le lecteur comparatif hors ligne permet de parcourir dix instants par région en superposant les versions 0.26.0 et 0.27.0. Les [50 paires de vues OpenGL et OpenGL ES 3.0](docs/ouvertures-es-0.27.0.csv) ont un écart absolu moyen de 0,621 sur 255 par canal. Les particules de neige peuvent varier entre les deux rendus.

Les 83 images témoins des deux films concordent avec les captures du moteur à moins de 0,70 sur 255 en luminance moyenne absolue après réduction à 320 × 180. Dans le second film, le son des impacts arrive respectivement 213, 130 et 257 ms après le départ de l’effet, avec une précision d’une image à 24 images par seconde. L’écart maximal mesuré entre le son enregistré et le déclenchement dans le moteur est de 13,77 ms pour les salves en stéréo.

Les films sont rendus sur ordinateur sous Mesa llvmpipe. Le son stéréo vient du jeu et le mixage 5.1 est reconstitué hors ligne à partir des positions des sources. Le jeu reste un prototype stylisé. L’installation et la fluidité sur smartphone, la manette physique et l’écoute sur enceintes multicanales restent à valider.

## 0.26.0 • 22 décembre 2026

### Liaison air-sol

![Au-dessus du clocher, au début de la mission 01](docs/liaison.jpg)

La patrouille aérienne devient une source de renseignements sur les cinq fronts. Le joueur suit un seul appareil à ×6 ou ×10 pendant une demi-seconde. Un changement d’avion, un obstacle détecté par le jeu ou une pause interrompt le suivi. Le récepteur confirme le contact. Aucun tir n’est requis.

![Réception du message dans la lunette](docs/transmission.jpg)

Chaque passage concerne le poste actif à l’arrivée des avions. La carte conserve la dernière position et la direction des gardes encore debout à la réception du message. Après 40 secondes de jeu ou un nouveau relevé, cette information disparaît. Le chronomètre s’arrête pendant la consultation. Un repère personnel conserve la priorité sur le centrage automatique.

![Relevé du poste D4, trois gardes et âge du message](docs/releve.jpg)

Les missions 10, 13, 15, 19, 22, 23, 24 et 25 demandent un survol à chacun des deux postes pour obtenir le relevé complet. Les 17 autres demandent un seul contact. L’objectif reste facultatif. Le rapport de fin et le menu comptabilisent les relevés des missions réussies. Les distinctions, les meilleurs temps et l’album restent indépendants. Un exemple en trois images rejoint le carnet hors ligne.

### Vérifications

- Les 25 scénarios automatisés aboutissent à la victoire. Le calcul de 120 trajets réussit sur les sources comme sur les ressources extraites de l’APK.
- Le test de reconnaissance exécute 416 contrôles par version sur 33 survols. Il vérifie notamment les obstacles, l’interruption, la pause, les anciens fichiers de campagne, l’expiration des positions et le cumul après plusieurs parties. Il place la caméra pour isoler ces conditions.
- Un second pilote se sert uniquement du stick droit simulé et de LT pour observer le premier passage depuis les 25 points de départ. Il ouvre ensuite la carte, la passe à ×4 et reprend la partie. Les 36 dispositions tactiles et les 50 itinéraires de patrouille passent les contrôles précédents.
- En mission 10, un profil isolé conserve ses distinctions et son ancien record après la migration. Le relevé des deux postes entre dans la sauvegarde à l’extraction. Ce test saute les objectifs principaux pour provoquer le retour.
- Le paquet ARM64 porte le code 26 et conserve le certificat de la 0.25.0. Les signatures v2 et v3, les alignements et la correspondance des 313 fichiers de ressources avec le paquet de simulation ont été contrôlés.

- Le carnet inclut 25 cadrages contrôlés et les trois captures du guide. Le test de la carte couvre 150 itinéraires dont 91 détours. Les 32 paires de vues de la mission 01 présentent un écart absolu RGB moyen de 0,187 sur 255 entre OpenGL et OpenGL ES 3.0 sous Mesa llvmpipe.

### Films et limites

La prise de 14 secondes en Normandie utilise 241 événements tactiles simulés. La carte occupe 66 images, entre le signal radio et la reprise. La prise de 12 secondes dans les Ardennes montre la destruction du poste radio sous le bruit du survol. Les pilotes de test dirigent le regard et sont exclus du jeu distribué.

Les films à 24 images par seconde ont été comparés à 54 captures du moteur. Dans la première prise stéréo, le bip local précédait le message visuel de 41 ms. Le montage recale ce son seul. Sur les deux films, l’écart mesuré pour les tirs du joueur reste inférieur à 1 ms et celui des détonations antiaériennes à 4 ms. La seconde piste 5.1 est reconstruite hors ligne à partir des sons et des positions du jeu.

Ces mesures proviennent du moteur sur ordinateur. La carte donne des orientations simplifiées, sans modéliser les obstacles dans les éventails. La prise en main réelle, le rendu sur GPU mobile, la chauffe, le débit d’images et le son multicanal sur matériel restent à vérifier. Le jeu reste un prototype.

## 0.25.0 • 22 décembre 2026

### Le signal

![La levée de la main observée à la lunette en mission 01](docs/temoin.jpg)

Sous le bruit du survol, le tireur peut rester caché même si un garde tombe à quelques mètres de son officier. Dans la version précédente, l’officier continuait à regarder la route. Il remarque maintenant son camarade à terre si la vue est dégagée. Le message **Garde à terre** indique cette découverte. Les gardes doivent encore trouver le joueur pour que **Repéré** s’affiche.

La sentinelle disponible la plus proche qui voit la scène donne deux coups de sifflet et lève la main gauche. Elle avance, s’arrête près du garde et se baisse en écartant le canon de son fusil. Un équipier qui entend le signal s’oriente vers celui qui siffle, avance de six mètres au maximum et surveille les alentours. Les deux gardes balaient ensuite des directions opposées avant de reprendre leur ronde.

![Même instant depuis une caméra de démonstration placée sur la route](docs/signal.jpg)

### Ce que savent les gardes

La découverte concerne les gardes d’un même poste dans un rayon de 18 m. Au-delà de 1,8 m, il faut aussi que la sentinelle regarde dans la bonne direction. Le contrôle visuel est limité à dix passages par seconde quand une découverte reste possible. Le sifflet porte à 27 m pour les équipiers, à 14 m derrière un obstacle. La position transmise est celle du témoin. Un seul signal est émis par découverte.

La priorité reste au contact visuel avec le joueur. Un nouveau bruit peut aussi interrompre l’inspection. Le sifflet original utilise une source sonore en trois dimensions avec atténuation derrière les obstacles. La pose accroupie abaisse de 39 cm au maximum la hauteur des yeux utilisée pour la vue et le haut du volume de collision. Les bottes conservent leurs appuis et la main droite reste sur le fusil.

### Deux essais au départ de la mission 01

| Instant du tir | Alertes par le bruit du tir | Découvertes | Contacts visuels cumulés | Santé à 12 s |
|---|---:|---:|---:|---:|
| Avant le survol, 1,25 s | 6 | 0 | 4 | 30 |
| Pendant le survol, 3,17 s | 0 | 1 | 0 | 100 |

Les deux simulations utilisent le même départ, la même posture et le même garde en mouvement. Sa position change entre les deux instants. Les résultats concernent uniquement cette scène. Le [pilote de comparaison](tools/witness_compare.gd) relève les déplacements des six gardes des deux postes voisins. Le fichier autonome *Patrouilles.html* présente ces 576 relevés, avec 23 captures du deuxième essai.

### Contrôles sur les ressources Android

- Les 22 330 vérifications de la réaction couvrent cinq régions et quatre cadences de simulation. Les vingt séquences comprennent le geste, l’arrêt, la surveillance et le retour au poste. Les essais comprennent aussi un obstacle, un garde de dos, une interruption et la reprise après une pause.
- Les suites automatisées ont terminé les 25 missions et contrôlé 120 trajets sur les sources, puis sur les ressources extraites de l’APK. Les tests de navigation ont suivi 50 gardes sur 15 000 pas de simulation. Les 36 configurations de commandes tactiles ont passé les contrôles.
- Les [23 paires de vues de jeu](docs/signal-es-0.25.0.csv) présentent un écart absolu moyen de 0,043 sur 255 par canal entre Mesa OpenGL 4.5 et OpenGL ES 3.0. Le contrôle de la lunette libère maintenant ses ressources audio avant de quitter. Les deux pilotes ont terminé les 31 vues de contrôle sans erreur après cette correction.
- L’APK ARM64 de code 25 conserve le certificat de test de la version précédente. Les signatures v2 et v3 et les alignements ont été contrôlés. Les 311 ressources du paquet utilisé pour le rendu correspondent octet par octet aux fichiers de l’APK.

### Films et son

*Le signal* suit la partie depuis le départ de la mission 01 avec des commandes tactiles simulées. *La sentinelle* reprend les mêmes commandes avec un cadrage extérieur. La caméra du joueur est rétablie avant chaque mise à jour de la perception. Sur les 23 instants témoins, la position et les gestes de l’officier sont identiques dans les deux prises. Le montage vertical synchronise les deux angles pendant 288 images et conserve la stéréo de la partie.

Le premier montage décalait le sifflet de 46 ms en stéréo. La correction du son du tir local s’appliquait encore au signal spatial qui suivait. Le montage rétablit désormais la synchronisation des sources spatiales avant ce signal, par fondu pendant la décroissance du tir. Après décodage des films, l’écart mesuré ne dépasse pas 0,84 ms sur les deux notes. Le [contrôle des films](tools/check_witness_films.py) vérifie les événements, les deux pistes et les deux parties de l’image du montage.

Ces résultats concernent le prototype sous Godot 4.7.2 sur ordinateur. Les 24 images par seconde sont imposées au rendu des films. Le 5.1 est reconstruit hors ligne pour les deux films originaux. Les silhouettes restent stylisées et les collisions simplifiées. Aucun essai sur téléphone, manette physique ou installation 5.1.

## 0.24.0 • 22 décembre 2026

### À travers le verre

![Vol au-dessus de la route de Normandie, grossissement ×6](docs/oculaire.jpg)

La mise en joue dure toujours 0,23 seconde. Le verre de la lunette finit sa course au centre de l’image. À l’approche de l’œil, le reflet du ciel s’atténue et deux fils apparaissent sur le verre. Le diamètre de la première ouverture du masque correspond à celui du verre projeté depuis la caméra. La zone visible s’agrandit ensuite avec le zoom.

Le bord de la lunette reprend les 64 stries de la bague du modèle en trois dimensions. La lumière vient du soleil de la région. L’ombre intérieure se décale selon le mouvement, la respiration et le recul. Retenir son souffle réduit l’oscillation. Le point de visée et la direction du tir restent sur l’axe de la caméra. Le masque partage la passe du grain de l’image. En mode Éco, le matériau omet les stries et la lecture de la texture d’usure.

### Le geste du rechargement

![Rotation du poignet et éjection de la douille en mission 01](docs/poignet.jpg)

Le poignet et la manche accompagnent la levée du levier. Le fusil bouge à la butée arrière et au verrouillage. Pendant le chargement, la cartouche supérieure s’enfonce sous celle que les doigts poussent dans le magasin. Une fois lâchée, la nouvelle cartouche remonte de quatre millimètres et le bras de soutien redresse le fût.

L’ancienne animation faisait sauter la cartouche de plus de sept millimètres au moment de la lâcher. Le nouveau raccord a été contrôlé sur 150 insertions, dans les deux qualités et les cinq régions. L’écart entre les poses mesurées dix microsecondes avant et après l’insertion reste inférieur à 0,1 mm. Le contrôle mécanique et celui de la mise en joue totalisent 6 790 vérifications. Le banc du fusil a également contrôlé 5 905 contacts avec les doigts et 450 positions de douille.

### Essais et prises de vue

- Les tests automatisés ont terminé 25 missions et vérifié 120 trajets sur les sources puis les ressources du paquet signé. Les 96 cas de recharge et les 36 configurations tactiles sont passés. Le carnet hors ligne contient les 25 clichés de contrôle.
- Le contrôle du masque sur fond blanc couvre trois formats d’écran et deux qualités. Les 31 images par pilote ont permis de vérifier la zone claire, l’ombre décentrée, la stabilité du réticule et la disparition du masque en pause.
- Les [30 paires d’images de jeu](docs/oculaire-es-0.24.0.csv) produites sous Mesa avec OpenGL 4.5 et OpenGL ES 3.0 ont un écart absolu moyen de 0,38 sur 255 par canal. Les deux simulations utilisent les mêmes entrées. Le relevé ES saute une partie des rendus intermédiaires.
- Les films *Au clocher* et *Les ailes du matin* montrent la mission 01 avec des gestes tactiles simulés. *Acier et noyer* change le cadrage pour présenter le fusil dans les cinq régions. Les fichiers encodés comptent 648 images à eux trois. La vérification de 61 captures témoins relève un écart moyen maximal de 0,68 sur 255 après réduction en niveaux de gris. Le décalage maximal mesuré pour les tirs du joueur est de 6,25 ms.
- Le [mode de reproduction](README.md#vérifier-la-lunette-et-reproduire-les-prises-de-la-0240) couvre aussi le comparateur hors ligne de 32 paires d’images entre les versions 0.23.0 et 0.24.0.

L’APK ARM64 de code 24 garde le certificat de test de la version précédente. Les signatures v2 et v3, l’alignement et les 309 fichiers extraits ont été vérifiés. Aucun test sur téléphone ou manette physique. Le rendu à la lunette utilise encore un masque graphique. La cadence des films est fixée à 24 images par seconde dans Godot sur ordinateur. Le jeu fournit la stéréo, le mixage 5.1 des films est reconstruit hors ligne.

## 0.23.0 • 22 décembre 2026

### Les cinq vallées

![Les reliefs derrière le clocher, mission 01](docs/vallee.jpg)

La route débouche maintenant sur plusieurs lignes de collines. Le joueur peut suivre le déplacement des arbres devant les versants quand il traverse la chaussée. Chaque secteur a ses propres profils, calculés en fonction de la lumière de la scène. Le bocage normand est bas, la Provence laisse voir des roches claires, les Vosges alternent sapins et brume, les Ardennes sont enneigées et les reliefs de Rhénanie prennent les couleurs du soir.

La première passe remplaçait les sommets anguleux mais laissait une ligne de démarcation au bout des champs. Une lisière de 7 881 arbres sur les cinq fronts masque la transition. Les nouveaux arbres utilisent leur propre générateur aléatoire et ne déplacent aucune patrouille. Ils restent à l’extérieur des secteurs jouables. Les reflets des ornières s’arrêtent désormais en même temps que les chemins. Le mode Éco réduit la densité de la lisière et fige la brume. En qualité normale, les nappes suivent le temps de la partie et s’arrêtent pendant la pause.

![Vue haute de contrôle du village des Ardennes, en dehors de la caméra du joueur](docs/hauteurs.jpg)

### Coût et contrôle des paysages

Les lointains proviennent de quinze profils de terrain précalculés puis projetés sur trois surfaces courbes par région. Leur maillage commun compte 2 304 triangles et nécessite un appel de dessin. La lisière ajoute deux groupes d’arbres. Les cinq textures de relief importées pèsent ensemble 1 741 608 octets dans les ressources avant compression de l’APK. Ce chiffre ne donne pas leur empreinte en mémoire graphique.

Les [20 paires de vues](docs/relief-0.23.0.csv) ont été rendues avec les ressources des deux versions signées, à 1 280 × 720 dans Godot 4.7.2 sous Mesa. Les empreintes des obstacles et de 17 689 échantillons de hauteur par secteur sont inchangées. Le nombre d’appels inclut les effets de la nouvelle forme des collines sur la visibilité des tuiles de terrain.

| Caméra | Appels moyens avant | Appels moyens après | Évolution des primitives |
|---|---:|---:|---:|
| Départ de mission | 285,8 | 287,6 | +0,71 % |
| Village vu en hauteur | 161,2 | 162,8 | +0,53 % |
| Bordure nord-est | 21,8 | 24,4 | +10,48 % |
| Vue haute en mode Éco | 100,2 | 103,2 | +4,16 % |

Les trois derniers angles servent au contrôle du décor. Le surcoût relatif est le plus élevé face à la bordure, quand peu d’éléments du village sont visibles. Les [20 comparaisons OpenGL ES 3.0](docs/relief-es-0.23.0.csv) donnent un écart absolu moyen maximal de 0,748 sur 255 par canal avec le rendu OpenGL 4.5. Les deux pilotes utilisent le rendu logiciel de Mesa. Une première exécution du test de géométrie enchaînait les mondes avant la fin du dessin et le moteur signalait deux textures à la fermeture. Après ajout d’attentes de fin de rendu, les contrôles des sources et des ressources exportées se terminent sans ce signalement. Le test graphique effectue 36 916 vérifications, notamment sur les jonctions des surfaces et le passage à la lunette.

### Version Android et prises de jeu

L’APK ARM64 de code 23 garde le certificat de test de la 0.22.0. Les signatures v2 et v3, l’alignement ZIP, les bibliothèques natives et les 308 fichiers de ressources du paquet de test ont été vérifiés. Les tests des sources et de l’export parcourent les 25 missions par étapes, 120 chemins, 50 distinctions et 96 cas de rechargement. Les contrôles de l’export couvrent aussi 50 trajets de patrouille, 150 trajets de carte, 36 configurations tactiles et 5 670 positions de marqueur.

Le recalcul des quinze profils en mémoire reproduit les pixels des ressources livrées. Les 61 440 colonnes de silhouettes sont continues. L’écart de hauteur maximal au raccord circulaire est de trois pixels, dans la plage des variations locales de terrain.

Deux prises dans le moteur sur ordinateur utilisent les ressources de l’APK et des gestes tactiles simulés. Dans *Les cinq vallées*, le joueur traverse la route puis marche vers le village pendant quatre secondes par région. Les déplacements entre la première et la dernière position de chaque plan vont de 7,06 à 7,35 m. *Sous les sapins* montre la mission 16 pendant douze secondes. Une salve couvre le tir sur le poste radio. Le joueur recharge et avance de 8,50 m. Chaque prise propose la stéréo du jeu et un mixage 5.1 reconstruit hors ligne à partir des événements sonores.

Les deux films ont été rapprochés de 62 images enregistrées directement dans le moteur. Après décodage et réduction à 320 × 180, l’écart absolu moyen de luminance reste inférieur à 0,8 sur 255 pour chaque image témoin. Les tests identifient les cinq thèmes, douze détonations et leurs douze échos. Le décalage maximal des salves sur la piste stéréo atteint 10,81 ms.

Le prototype conserve ses limites de terrain et ses collisions simplifiées. Les compteurs de rendu ne mesurent pas le coût réel des pixels transparents ni la fluidité sur appareil. L’installation, la qualité des textures sur GPU mobile, la sortie audio et la manette physique restent à tester sur Android.

## 0.22.0 • 22 décembre 2026

### Le passage des deux avions

![Les avions virent au-dessus du village des Ardennes pendant la salve](docs/sillage.jpg)

Les quatre extrémités d’aile laissent de courts filets de condensation. Le point de départ suit l’inclinaison de chaque aile. Les 800 dernières millisecondes de trajectoire forment un sillage qui descend, dérive et s’efface. Les quatre traînées se dessinent ensemble en un seul appel. L’effet est plus marqué dans les Ardennes qu’en Provence. C’est une approximation visuelle avec une intensité réglée par région. Le mode Éco le désactive.

En Normandie, le second appareil remplit presque toute la lunette au grossissement ×6. Le jeu choisit désormais le maillage à partir de l’envergure apparente après le déplacement de la caméra. À distance, le modèle de 584 triangles conserve le profil du nez et les carénages sous les ailes. Le modèle intermédiaire en compte 1 512. La lunette restitue les montants de la verrière, l’antenne et les échappements du modèle de 5 880 triangles. Les plans de fin conservent ce modèle détaillé.

![Suivi du second appareil à la lunette en Normandie](docs/aile.jpg)

### Mesures sur les cinq fronts

- Sur les [32 comparaisons de silhouettes](docs/contours-0.22.0.csv), le rapport entre l’intersection et l’union des surfaces opaques atteint au minimum 93,91 %. Il vaut en moyenne 96,95 % entre les deux modèles légers et 98,33 % entre le modèle intermédiaire et le plus détaillé. La première variante perdait trop de hauteur de face. Le nouveau maillage répartit les sommets sur des sections à huit côtés.
- Les tests des cinq régions à six cadences simulées de 10 à 120 images par seconde vérifient les attaches, la continuité et la pause sur 8 550 images de sillage. À deux secondes, l’écart maximal des 68 points avec la simulation à 120 Hz vaut 5,73 mm. Les tests vérifient aussi le maintien du modèle près des seuils et la libération des ressources à la sortie.
- Les [30 comparaisons avec la 0.21.0](docs/comparaison-survol-0.22.0.csv) conservent les mêmes compteurs lorsque le survol est masqué. En qualité normale, le survol passe de sept à six appels de dessin. La baisse du nombre de primitives est de 84,61 % pour le survol et de 4,05 % pour la scène entière. En mode Éco, le survol passe de sept à cinq appels, avec des baisses respectives de 88,24 % et 7,60 %.
- Les compteurs proviennent de Godot 4.7.2 avec Mesa sur ordinateur. Les vues sont prises au départ de chaque zone, sans lunette. Les gains dépendent de la taille apparente des avions. Le coût des pixels translucides, la cadence, la consommation et la chauffe sur téléphone restent à mesurer.

### Contrôles du jeu et des prises

Les 293 fichiers de ressources du paquet utilisé pour les essais correspondent octet par octet à ceux de l’APK ARM64 de code 22. Signatures v2 et v3, certificat de mise à jour, alignement ZIP et segments ELF vérifiés. Les sources et les ressources exportées passent les tests des 25 missions par points de contrôle, de 120 chemins, de 50 distinctions et de 96 rechargements. Les contrôles de la propagation sonore échantillonnent 40 500 images simulées et 800 arrivées du son.

Les 36 configurations tactiles et les 5 670 positions de marqueur passent les contrôles. La carte conserve ses repères sur trois lancements. Les tests de navigation couvrent 150 trajets dont 91 avec virage. Le test audio d’un pas isolé confirme une différence de 10 dB entre les canaux gauche et droit. Derrière un obstacle, le niveau du côté droit baisse de 7,2 dB.

Les deux prises à 24 images par seconde emploient les commandes tactiles simulées du jeu. En Normandie, 163 événements amènent le personnage à 7,92 m du départ. Le second avion reste à moins de 90 pixels du centre sur les 43 images contrôlées à la lunette ×6 puis ×10. Dans les Ardennes, 181 événements pilotent un tir couvert par une salve, la destruction de la radio, le rechargement et un déplacement de 8,50 m. Le tireur termine la prise avec cinq cartouches dans le magasin. Les films comportent le son stéréo du jeu et un mixage 5.1 reconstruit hors ligne à partir des événements de chaque partie.

Les 40 images témoins ont été comparées aux films et aux rendus des pilotes OpenGL ES [3.0](docs/es30-0.22.0.csv) et [3.2](docs/es32-0.22.0.csv) sous Mesa. Le mode de contrôle saute des rendus entre les images témoins. Des différences de particules et de temps d’animation sont donc possibles. Le premier écran virtuel a signalé des échecs de partage mémoire X11 pendant la prise ES 3.2. Les lectures des 40 images ont réussi. La prise ES 3.0 a utilisé un écran virtuel sans cette extension. Ces essais sur ordinateur laissent à vérifier l’installation sur Android, le rendu sur GPU mobile et la prise en main avec une manette réelle.

## 0.21.0 • 22 décembre 2026

### Préparer le trajet au doigt ou à la manette

![La carte des Ardennes et le trajet vers un repère](docs/carte.jpg)

Les cinq fonds de carte reprennent les hauteurs, courbes des routes, champs, essences d’arbres et emprises des obstacles du jeu. Chaque plan couvre un secteur de 390 m de côté. La carte se déplie depuis le panneau de mission ou la miniature de pause. Haut sur la croix ou M au clavier donnent le même accès. La partie attend pendant la consultation.

Le curseur se déplace au doigt, au stick gauche ou à la croix. Le pincement et les boutons de zoom permettent de passer du secteur entier à un agrandissement ×2 ou ×4. Le joueur peut garder un repère par mission, le déplacer, l’effacer et le retrouver après fermeture. Le repère disparaît à moins de 2,5 m. La carte reprend l’objectif déjà indiqué en jeu. Elle ne révèle pas les patrouilles alentour.

Sur le terrain, la flèche turquoise indique le prochain virage. Le tracé utilise une grille d’un mètre avec une marge supplémentaire pour les murs fins. Les raccourcis sont contrôlés case par case, y compris aux angles. Une déviation importante ou un obstacle provoque un nouveau calcul. La distance du repère suit la ligne brisée sur le plan. Le curseur indique la distance directe. Un chemin peut rester approximatif près d’une façade, d’un véhicule ou sur un talus. La position des gardes et leur champ de vision restent à apprécier sur place.

### Rendu et contrôles

- L’affichage opaque de la carte suspend le rendu 3D du monde. Le premier essai de mesure conservait l’interface de jeu de l’image précédente. Après demande explicite de rafraîchissement dans le pilote, les cinq comparaisons avec et sans rendu du monde sont identiques au pixel près. Avec le monde en arrière-plan, le moteur effectue entre 244 et 304 appels de dessin selon la région. La carte seule en demande 95. Le nombre de primitives baisse de 95,1 à 97,6 %. [Mesures des cinq secteurs et de la reprise](docs/carte-0.21.0.csv).
- Les sources et les ressources Android passent les contrôles des 25 missions, de 120 chemins, de 50 distinctions et de 96 cas de rechargement. Le test de campagne place le personnage aux points de contrôle. Le test de guidage examine 150 trajets, dont 91 avec virages, et compare 131 762 positions aux collisions du joueur.
- Le pilote vérifie aussi les zones mortes, le retour Android simulé, le retrait de la manette, la gâchette maintenue, le pincement et la reprise. Trois lancements dans un dossier isolé confirment la conservation de deux repères puis la suppression indépendante du second. Quinze vues de carte dans trois formats, 36 configurations tactiles et 5 670 positions de marqueur contrôlées.
- L’album passe 331 contrôles et fournit les 25 photographies du carnet. Les essais des 50 circuits de patrouille, des 43 véhicules, des 2 037 vitrages, des impacts et de la salve aboutissent sans erreur. La séparation stéréo mesurée du pas est de 10 dB. Les hautes fréquences du côté droit diminuent de 25,5 dB derrière l’obstacle.

### Version Android

Code 21, ARM64, API minimale 24, cible 36. Le certificat de test reste celui de la 0.20.0. Les signatures v2 et v3, les alignements ZIP et ELF et les cinq cartes importées sont vérifiés. Les 288 fichiers de ressources servant aux essais et aux prises sur ordinateur sont identiques à ceux du paquet signé. Aucune installation sur téléphone ni validation matérielle de la manette durant cette session. Le prototype conserve des visages stylisés, des collisions simplifiées et cinq secteurs séparés.

### Prises de jeu

- *Le repère* suit la mission 01 en Normandie pendant 15 s. Le pilote envoie 215 événements tactiles. Il ouvre la carte, agrandit deux fois le secteur et place un point. Après le retour au jeu, le personnage vise, tire, parcourt 37,87 m et déclenche le survol de victoire.
- *Le détour* montre 14 s de la mission 11 dans les Vosges. La croix directionnelle place un repère de l’autre côté du camion. Le pilote simule ensuite les sticks et suit la flèche pendant 33,17 m. Le joueur ne tire pas. Trois coups proviennent de la patrouille. Le test de son distingue ces voix spatialisées du départ de coup local en vérifiant leurs données de position.
- L’examen des premières prises a révélé un chevauchement entre le mot « Haut » et le compteur d’étapes. Une flèche remplace ce texte en mode manette. Contrôle visuel après réexportation et nouvelle prise. Le moteur est en mode OpenGL sur ordinateur, avec un pas fixe de 24 images/s. Les films conservent le son stéréo du moteur et proposent un mixage 5.1 reconstruit à partir des événements du jeu. Les scripts de pilotage ne sont pas intégrés à l’APK.

## 0.20.0 • 22 décembre 2026

### Tirer sous la salve

![Passage des avions et détonation au-dessus du clocher](docs/salve.jpg)

Deux avions traversent le secteur. Le son de leur moteur monte à l’approche et descend lorsqu’ils s’éloignent. Les éclatements éclairent le décor et projettent des étincelles. La fumée dérive et se dissipe. La première salve commence après 1,88 s de jeu. Les suivantes reviennent à des intervalles de 13 à 19 s, à proximité du site de l’objectif en cours. Les éclats sont visuels et n’infligent aucun dégât.

Le bruit se propage à 343 m/s depuis chaque éclatement. Le jeu compare le trajet de l’onde à la position de la caméra. Il ajoute un écho depuis un point distinct du versant opposé. À portée, le témoin turquoise **Tir assourdi** est synchronisé avec l’arrivée du son. Chaque détonation ouvre une fenêtre de 0,84 s en terrain dégagé ou 0,588 s derrière un obstacle. Le rayon d’audition du coup de fusil passe alors de 98 à 33 m. Les gardes proches restent une menace et les soupçons déjà éveillés persistent.

![La radio dans les Ardennes une image avant le tir](docs/assourdi.jpg)

### Musique

Les cinq nouvelles parties de 48 s s’appellent *Estuaire*, *Lavande*, *Sapins*, *Givre* et *Acier*. Elles associent selon la région des timbres synthétisés de vents, cordes pincées, cordes frottées, lames frappées et cuivres. Seule celle du secteur courant joue avec les trois parties existantes. L’ensemble repart sur le même temps au changement de région. Quand un garde confirme un contact, le motif régional cède la place aux percussions. Il revient au premier plan pendant le survol de fin.

La suite stéréo *Cinq fronts* enregistre le mixeur du jeu pendant quatre minutes, avec des états de patrouille déclenchés par le script de test. Contrôle de chaque chapitre par corrélation avec le motif régional et les percussions. Niveau intégré de −18 LUFS et crête vraie à −2,5 dBTP après ajustement du gain. Les films conservent la stéréo de Godot avec un réglage des niveaux et du décalage des sons locaux et spatiaux. Leur seconde piste 5.1 est calculée hors ligne à partir des positions des sources.

### Essais sur la version signée

- Les 276 fichiers de jeu extraits pour les essais concordent avec l’APK ARM64 de code 20. Signatures v2 et v3 vérifiées avec le même certificat que la 0.19.0, alignement ZIP et segments ELF de 16 Kio contrôlés. Android 7 minimum, cible API 36 et aucune permission demandée.
- Sur les sources puis sur les ressources extraites, les tests logiques terminent 25 missions, vérifient 120 chemins et 50 distinctions. Contrôle de la propagation à 24, 30, 60 et 90 Hz dans les deux niveaux de détail. Sur chaque exécution, 40 500 poses et 800 arrivées du son, avec une erreur inférieure à un pas de simulation. La pause fige les avions et le compte à rebours.
- Essai comparatif à position fixe dans *Sur le fil*. Six gardes réagissent au tir avant la salve, aucun pendant, puis six après. Un garde déplacé à trois mètres réagit encore pendant la salve. Ce test mesure les réactions au son, indépendamment de la vision.
- *Sous la salve* suit les 181 événements tactiles simulés du pilote de test depuis le déploiement de la mission 16. Un seul tir détruit la radio à l’image 76. Le joueur recharge et avance de 8,50 m. *Partitions* enchaîne quatre secondes de jeu au départ de chacune des cinq régions. Les deux films sont rendus en 1 280 × 720 à 24 i/s. Les 768 images se décodent et 62 images témoins concordent avec les captures du moteur. Les détonations des deux pistes sont à moins de 11 ms des instants inscrits par le jeu.
- Sur les [20 vues fixes](docs/rendu-0.20.0.csv), le total des appels et des primitives reste stable, avec 151 nœuds supplémentaires cumulés. Pour mesurer la charge au moment des éclatements, le test [compare 30 paires d’images](docs/salve-0.20.0.csv) à caméra et acteurs identiques. La formation et ses effets ajoutent sept appels par vue et augmentent le total des primitives de 5,02 % en qualité normale et 9,43 % en mode Éco. Le mode Éco part d’une scène plus légère et utilise 12 particules par éclatement au lieu de 30, sans lumière de salve.
- Les contrôles de régression couvrent notamment 36 dispositions tactiles, la sauvegarde, 331 vérifications de l’album, les fenêtres, les radios, les 50 trajets de patrouille et les survols de fin.

Ces essais utilisent Godot 4.7.2 et Mesa llvmpipe sur ordinateur. Les cinq cartes restent séparées. La propagation emploie un seul trajet réfléchi par détonation. La simulation des commandes, le rendu hors ligne et les contrôles statiques du paquet laissent à vérifier l’installation sur téléphone, la fluidité, la chauffe, la manette physique et les sorties audio Android. Le jeu reste un prototype.

## 0.19.0 • 21 décembre 2026

### Le retour de mission

![Les deux appareils en Normandie](docs/survol.jpg)

Après l’extraction, deux monoplans survolent le secteur pendant 6,75 secondes. Le premier plan longe le cockpit. À 2,75 secondes, la caméra passe derrière la formation et prend de la hauteur. Le deuxième appareil quitte le sillage du premier. Chaque mission se termine par un message du réseau. La victoire est enregistrée avant la première image et le temps de vol ne compte pas dans les records.

Les appareils partagent un maillage original de 4 415 sommets et 5 880 triangles. Les ailes profilées, les montants du cockpit et l’antenne sont en volume. Le matériau trace les cocardes, les bandes, les lignes de tôle et les reflets. Chaque hélice utilise un disque animé. Les deux moteurs suivent les positions des avions, avec une hauteur de son et un volume qui évoluent séparément. La première trajectoire essayée traversait le relief. Le vol part maintenant de l’intérieur du secteur vers le point de repli.

Le sol des cinq régions porte des limites de parcelles, des sillons et des traces de passage. Un masque RVB de 1 024 × 1 024 pixels ajoute une lecture de texture par fragment du terrain. Les différences de teinte s’atténuent sous la neige, près des routes et en bordure du massif. Ces détails visuels ne changent ni la visibilité calculée par les patrouilles ni les collisions.

![Rapport de la première opération](docs/rapport.jpg)

Le rapport montre le temps, les tirs, les détections, les distinctions, le record et la progression des photos. On peut revoir le survol, consulter l’album ou partir directement pour la prochaine opération inachevée. Après 25 victoires, le rapport propose de rejouer ou de revenir à la campagne. Le carnet autonome contient aussi les 25 messages sous des volets fermés par défaut.

### Vérifications

- Les scénarios automatisés sur les sources et sur les ressources du paquet signé terminent les 25 missions et vérifient 120 chemins et 50 distinctions. Pour les séquences de fin, le test place le joueur au dernier objectif. Sur 10 125 positions échantillonnées à 60 Hz, la distance verticale minimale entre le terrain et la caméra ou le centre de l’un des deux avions atteint 27,63 m. Les contrôles couvrent aussi 75 interruptions, 25 relectures, les quatre changements de région et une campagne dans le désordre.
- Après fermeture pendant le vol de la mission 05, un second processus retrouve la mission 06 sélectionnée, cinq victoires, deux distinctions et le temps de 91,25 s. Les essais tactiles vérifient le rapport, l’album, le dernier écran et le redéploiement en 16:9, 20:9 et 4:3. Le premier test remplaçait le décor avant son premier rendu. Deux alertes OpenGL à la fermeture ont disparu sur deux exécutions après ajout de cette première image. L’album passe 331 contrôles et produit 25 tirages.
- Les [20 cadrages de référence](docs/rendu-0.19.0.csv) donnent les mêmes 4 616 appels et 3 572 492 primitives cumulés qu’en 0.18.0. Sur [35 prises aériennes et 5 rapports](docs/survols-0.19.0.csv), les plans de vol atteignent au plus 127 appels et 186 590 primitives par image. Mesures sous Godot 4.7.2 et Mesa llvmpipe en 1 280 × 720. Ces compteurs ne mesurent pas la cadence sur téléphone.
- *Retour de mission* suit un déploiement normal de la mission 01. Le pilote envoie 197 événements tactiles simulés, effectue un tir et parcourt 38,15 m. Victoire à l’image 196, rapport à 358, mission 02 à 422. *Les cinq fronts* assemble deux plans par région à partir d’extractions mises en scène. Les 840 images des deux films se décodent. Sur 47 images témoins réduites en niveaux de gris, l’écart moyen maximal avec le moteur est de 0,73 sur 255. Le tir est décalé de −0,25 ms en stéréo et de 0 ms en 5.1.
- APK ARM64 de code 19, Android 7 minimum, cible API 36, sans permission demandée. Signatures v2 et v3, même certificat que la version 0.18.0, alignement ZIP et segments ELF contrôlés pour 16 Kio.

Les cinq cartes sont séparées. Les 25 messages accompagnent une même chorégraphie en deux plans, adaptée au terrain. Les appareils restent des éléments de mise en scène. Le rendu reste celui d’un prototype. Les films proviennent du moteur sur ordinateur avec les ressources de l’APK. Leur piste 5.1 est reconstruite hors ligne. L’installation sur téléphone, la manette physique, la tenue thermique et le son multicanal Android restent à vérifier.

## 0.18.0 • 21 décembre 2026

### Un cliché à rapporter par mission

![Photographier le garde en diversion depuis la route du clocher](docs/declic.jpg)

Dans *Le clocher muet*, le garde qui enquête sur le bruit d’un galet devient le sujet de la première photo. Il faut le cadrer avant la fin de sa recherche. Dans *Sous les oliviers*, la fenêtre se referme dès que la caisse touche le sol. Les autres sujets comprennent les rondes en mouvement, les observateurs avant le premier contact, les récepteurs alliés, les radios intactes et les sacoches encore sur place. Sept types de sujets se répartissent entre les cinq régions. Chaque mission a son indice et son récit à découvrir.

La lunette vérifie l’état de la cible, sa distance, le centrage et la visibilité. Les gardes au premier plan peuvent cacher un sujet. Les obstacles utilisent les volumes de jeu et le relief. Les végétaux et certains petits éléments décoratifs peuvent encore masquer une partie de l’image. L’état Repéré bloque le déclenchement. Le joueur conserve ses munitions.

L’album présente le premier tirage valide de chaque mission. Une image sans interface est prélevée au rendu, recadrée au format 4/3, corrigée en luminosité d’après une mesure sur 32 × 24 points et développée en noir et blanc. Chaque tirage occupe un fichier JPEG privé de 480 × 360. La sauvegarde des missions et des distinctions reste indépendante. Un changement d’état annule une prise en cours. Une erreur de stockage laisse le tirage en mémoire pour la session.

![Le premier tirage et la note du guetteur](docs/album.jpg)

Les sacoches ont désormais des bords arrondis, un rabat cousu, deux boucles, des rivets, une poignée et un porte-étiquette. Les cinq exemplaires de chaque carte partagent deux maillages. Les [20 cadrages comparés](docs/rendu-0.18.0.csv) passent de 4 615 à 4 616 appels de dessin, avec 2,0 % de primitives en plus. Le coût à la lunette augmente de 6,7 % en appels et de 2,8 % en primitives. Les nombres proviennent du moteur sur ordinateur. Le temps de lecture de l’image lors du déclenchement reste à mesurer sur mobile.

### Contrôles et prises de jeu

- 331 vérifications de l’album sur les sources puis sur les ressources de l’APK. Les 25 vues de contrôle sont réalisées avec une caméra placée près des sujets. Le carnet HTML contient les 25 objectifs et peut embarquer les 25 exemples. Le changement de mission, la détection, les obstacles, la perte du sujet et les tentatives en double sont contrôlés.
- Relecture de la photo de Provence par un second processus avec les données isolées du premier. Vérification de la prise interrompue et de la reprise sur trois formats. Les 36 dispositions tactiles et les 5 670 positions de marqueurs passent les contrôles. Les boutons de manette sont simulés.
- Campagne sur les sources puis sur les scripts extraits du paquet. Les 25 scénarios automatisés aboutissent, avec 50 distinctions, 120 segments et 255 échantillons de chute. Les contrôles couvrent également 150 lancers de galet, 96 recharges, 50 trajets de patrouille et 12 025 positions de caméra.
- Normandie, 18 secondes. Le pilote envoie 190 événements tactiles, parcourt 13,67 m, détourne la patrouille, déclenche et ouvre l’album. Provence, 9 secondes. Les 140 événements suivent le colis en vol puis font avancer le joueur accroupi. Aucun tir ni contact confirmé sur les deux extraits. Ce sont des débuts de mission.
- Android ARM64, code 18, API minimale 24 et cible 36. Paquet de test signé en v2 et v3 avec le même certificat que la 0.17.0. Alignements ZIP et ELF vérifiés. Aucune permission demandée. Les ressources ont été exécutées dans Godot 4.7.2 sur Linux. L’installation et les performances sur téléphone ainsi que le comportement d’une manette physique restent à vérifier.

- Les mêmes gestes tactiles sont rejoués aux cinq largages, missions 04, 06, 14, 19 et 24. Sur 700 événements, cinq photos acceptées sans tir ni détection. La visée est pilotée par le script de test.
- Films de 432 et 216 images à 24 images/s. Les 24 témoins comparés après encodage restent à moins de 0,76 niveau sur 255 d’écart moyen en luminance. Le recalage initial sur le bruit du galet avançait le déclic de 49 ms en Normandie. Le mixage privilégie désormais le son local de l’obturateur. Son décalage maximal mesuré est de 0,25 ms sur les quatre pistes. Les bruits distants peuvent conserver un retard sur la stéréo du moteur. La version 5.1 est calculée hors ligne à partir des événements audio du jeu.

## 0.17.0 • 21 décembre 2026

### Le galet et la sentinelle

![Un galet en main sur la route du clocher](docs/galet.jpg)

Trois galets sont disponibles dans chaque mission. En vue libre, maintenir le bouton tactile Galet, RB sur manette ou G au clavier. Le fusil s’abaisse, la main se lève et les points dessinent la trajectoire jusqu’au premier obstacle ou au relief. Le joueur peut continuer à marcher et corriger son geste. Relâcher pour lancer. Le passage en pause annule la préparation. Un galet déjà lancé reprend son vol après la pause.

La trajectoire est calculée par pas de 1/30 s. Le relief est affiné par huit subdivisions à l’arrivée. La prévisualisation réutilise les calculs tant que le joueur reste dans la même position, la même posture et le même axe de visée. Après le lâcher, tourner la caméra ne dévie plus le projectile. Trois sons originaux accompagnent le mouvement du bras, la chute au sol et le choc contre un obstacle. Le point de contact sert à la spatialisation et à l’écoute des gardes.

### Deux réactions au même bruit

![La sentinelle à proximité du point de chute, caméra extérieure](docs/sentinelle.jpg)

Le garde disponible qui perçoit le mieux le bruit se tourne, attend brièvement, s’approche et baisse les yeux avant de regarder autour de lui. Un équipier du même poste peut surveiller le secteur sans quitter sa position. Le bruit ne leur transmet pas la position du joueur. Un contact visuel interrompt la diversion et une identification confirmée protège la dernière position connue contre les bruits ordinaires pendant trois secondes. Un garde mobilisé par un galet ne répond pas à un nouveau lancer pendant douze secondes.

En exercice dans la mission 01, le pilote tactile part du point d’apparition, avance, s’accroupit, lance, observe à la lunette et se replie. Sur 18 secondes, il parcourt 15,80 m avec 281 événements tactiles, sans tir ni identification. À l’image 232, deux gardes réagissent. L’un conserve son poste. L’autre s’écarte de 4,51 m de sa position initiale et arrive à moins d’un mètre du bruit. Cette séquence illustre une infiltration et ne termine pas la mission.

Une seconde simulation rejoue les 265 glissements, en commençant le geste du galet sur une zone libre de l’écran. Les 432 positions et angles horizontaux du joueur correspondent au millimètre et au millième de radian enregistrés. La ronde coïncide jusqu’à la chute. L’écart maximal entre les deux positions du garde atteint 9,40 m à l’image 367. Le rapport hors ligne synchronise ces relevés avec 18 captures. Les cinq raccourcis, la lecture et le curseur ont été contrôlés par script.

### Contrôles de la version Android

- 25 simulations de mission réussies depuis les sources puis depuis les ressources du paquet, 120 trajets, 96 cas de recharge et 50 distinctions.
- 26 083 vérifications de diversion par exécution sur les sources et sur le paquet. Les cinq régions sont couvertes à 10, 24, 30, 60 et 90 Hz. Sur 150 lancers, 135 atteignent le sol et 15 un obstacle. Les points d’arrivée coïncident entre cadences. Les tests vérifient aussi la coupure du geste, le changement de périphérique, la pause en vol et la priorité du contact visuel.
- 36 dispositions tactiles et 5 670 emplacements de repères, 15 transitions du cinéma au jeu, 15 357 vérifications du fusil, 20 420 contrôles de démarche et 50 circuits de patrouille.
- Les [20 mesures comparées](docs/rendu-0.17.0.csv) montrent 11 appels de dessin supplémentaires par vue libre tactile, en qualité normale comme en Éco. Sur les vingt vues cumulées, les appels augmentent de 2,4 % et les primitives de 0,3 %. Les cadrages à la lunette et en introduction conservent leurs nombres d’appels et de primitives.
- APK ARM64 code 17, signatures v2 et v3, même certificat de test que la 0.16.0, alignements ZIP et ELF de 16 Kio vérifiés. Aucun droit Android demandé. Les 245 fichiers du jeu servant aux rendus correspondent à ceux du paquet.

Les films de gameplay et de présentation comptent respectivement 432 et 216 images en 1 280 × 720. Après décodage, 29 images de contrôle correspondent à celles du moteur. La corrélation du bruit d’impact avec le son d’origine donne un écart maximal de 0,48 ms après recalage sur les deux films. Les pistes stéréo et 5.1 sont comprises entre −20,1 et −20,0 LUFS. Le 5.1 est mixé hors ligne. La caméra extérieure du film de neuf secondes est dirigée pour la présentation et les gardes y restent pilotés par le jeu.

Les captures et compteurs proviennent de Godot 4.7.2 sur ordinateur, avec Mesa llvmpipe. Aucun téléphone ni manette physique connecté. Les obstacles de lancer emploient les volumes de collision simplifiés du jeu. Le galet disparaît au premier contact, sans rebond ni dégâts.

## 0.16.0 • 21 décembre 2026

### Acier et noyer

En Normandie, un tir sur le camion du clocher laisse une volute devant le canon. La main droite rejoint le levier. Quand la culasse recule, la douille s’échappe en tournant et on aperçoit la prochaine cartouche si le magasin en contient encore. En tournant la caméra pendant le geste, la fumée et la douille restent dans le monde. Au rechargement, le pouce et l’index accompagnent chaque cartouche. La cadence de tir, le décompte des munitions et les règles de mission restent inchangés.

![Mission 01, après un impact dans le verre](docs/douille.jpg)

Le verre de la lunette reprend le ciel du front. L’angle du regard déplace la pupille et les reflets sur la lentille. Une même texture procédurale de 512 × 512 conserve les fibres de noyer, les traces d’usinage, le grain du cuir et le marquage de l’optique. Le générateur prépare sept maillages à une surface par niveau de détail avant l’export. Le gant droit contient cinq groupes de sommets pour les doigts. Les poids intégrés au maillage commandent la flexion sans reconstruire les surfaces à chaque image.

![Gros plan dirigé en Provence](docs/optique.jpg)

### Budget de rendu

La première variante a augmenté de 12 % le nombre de primitives en mode Éco. La variante retenue simplifie les courbes et retire les coutures en relief dans ce mode. Elle totalise 10 716 triangles sur les sept pièces, contre 36 944 en qualité normale. Certaines pièces, comme la douille, ne sont visibles qu’une partie du temps.

Sommes des [compteurs du moteur](docs/rendu-0.16.0.csv) sur les cinq cartes, à cadrages identiques dans les deux versions.

| Cadrage | Appels 0.15.0 | Appels 0.16.0 | Primitives 0.15.0 | Primitives 0.16.0 |
| --- | ---: | ---: | ---: | ---: |
| Vue libre | 1 446 | 1 386 | 1 056 311 | 1 129 059 |
| Éco | 1 090 | 1 030 | 608 473 | 569 055 |
| Lunette ×10 | 1 201 | 1 201 | 893 422 | 893 422 |
| Introduction | 888 | 888 | 901 490 | 901 490 |

Au total, 2,6 % d’appels en moins et 1,0 % de primitives en plus. Ces compteurs portent sur les scènes entières sous Godot 4.7.2 et Mesa llvmpipe en 1 280 × 720. Ils ne permettent pas de prédire les performances d’un téléphone.

### Vérifications

- Les 25 simulations de mission aboutissent sur les sources et les ressources de l’APK. Les tests couvrent aussi 120 trajets, 96 scénarios de recharge et 52 contrôles des commandes.
- Les 15 357 vérifications de l’arme passent dans les deux cas. Elles couvrent cinq cadences de simulation de 10 à 90 Hz, des recharges de une à cinq cartouches et le changement de qualité en cours de geste. Sur 5 905 échantillons, l’écart maximal entre les points d’attache du gant et de la cartouche reste sous 0,001 mm. Sur 450 positions de douille, la rotation de la caméra à temps constant ne provoque aucun déplacement mesurable.
- Les tests contrôlent aussi les 144 maisons, les 43 camions et les extinctions de fenêtres en changeant de qualité. Les parcours de patrouille et les 12 025 échantillons des caméras d’introduction passent.
- L’APK ARM64 code 16 utilise le même certificat de test que la 0.15.0. Contrôles v2, v3, ZIP et segments ELF de 16 Kio réussis. Aucune permission Android demandée.

Les simulations des commandes ont couvert 36 dispositions tactiles, 5 670 positions de repères et 15 passages des cinématiques au jeu. Le comparatif hors ligne présente 30 paires de poses et 20 paires de vues des cartes. La navigation et la séparation des images ont été vérifiées par script.

### Deux films de dix secondes

« Clocher » part du point d’apparition de la mission 01 en exercice. Le pilote envoie 236 événements tactiles. Deux tirs atteignent le verre du camion, puis le joueur recharge, vise à la lunette et avance de 1,43 m. « Acier et noyer » présente cinq plans dirigés sur les cartes du jeu. Les deux prises utilisent les 237 fichiers de jeu de l’APK dans Godot sur ordinateur. Chaque film conserve 240 images à 24 images par seconde, en 1 280 × 720.

Le premier montage a révélé une avance de la détonation stéréo. Le montage mesure désormais l’attaque des tirs associés à un impact et décale la stéréo si les mesures concordent. Les corrections appliquées sont de 32 ms et 31 ms. Après décodage des MP4, les 43 vues de contrôle correspondent aux images du moteur et l’écart maximal mesuré sur les trois tirs est de 4 ms. Le son du jeu est stéréo spatialisé. Le 5.1 des films est mixé hors ligne.

La lunette ne reflète pas les objets proches. Les doigts suivent des courbes programmées et les vérifications des points d’attache ne garantissent pas l’absence de tout chevauchement visuel. La douille ne rebondit pas sur le terrain. La prise en main, les performances et le son restent à contrôler sur téléphone avec une manette physique.

## 0.15.0 • 21 décembre 2026

### Une lumière à l’étage

En mission 16, les rideaux de la maison aux volets gris s’écartent devant une lampe. Quand le joueur se déplace, les rideaux et le fond de la pièce glissent à des vitesses différentes derrière les croisillons. Le ciel de la carte se reflète dans les vitres. En Provence, des persiennes bleu-vert encadrent les fenêtres. Les maisons des Vosges ont des volets rouges et celles des Ardennes accumulent de la neige sur les appuis.

![Mission 16 dans les Ardennes avec le repère décalé au-dessus des commandes](docs/maison.jpg)

Les cinq régions comptent 144 bâtiments remaniés, dont 24 en Normandie, 24 en Provence, 30 dans les Vosges, 24 dans les Ardennes et 42 en Rhénanie. Chaque maison partage ses maillages avec celles de même forme sur la carte. La taille projetée détermine le niveau de détail. La lunette peut rétablir les pièces fines à distance. Les pignons triangulaires remplacent les empilements de blocs. Les pièces derrière les 2 037 fenêtres sont simulées par le matériau et ne sont pas accessibles.

### Une réaction par fenêtre

Un tir sur le verre d’une pièce éclairée coupe sa lumière. La trace s’arrête au bord du carreau. La fenêtre voisine conserve son éclairage. Les impacts distinguent le verre, les ferrures, le bois et les appuis en pierre. Une copie du matériau propre à la maison conserve les pièces éteintes aux deux niveaux de détail et après éviction des anciennes traces. Le redéploiement rétablit l’état initial.

![Fissure à la lunette après extinction de la pièce](docs/carreau.jpg)

Le test de géométrie a vérifié les 12 222 carreaux et les surfaces voisines, soit 129 909 contrôles sur chaque version exécutée, sources puis paquet extrait. Un contrôle d’image distinct dans les Ardennes a mesuré la luminosité moyenne d’une zone de 7 × 7 pixels. En détail élevé, elle passe de 0,529 à 0,313 et retrouve 0,529 après réinitialisation. La fenêtre témoin reste à 0,311. Le mode Éco donne 0,487, puis 0,287, puis 0,487. Ces valeurs décrivent les pixels du rendu logiciel.

### Repère et commandes

Une première prise a révélé que le repère de mission pouvait se cacher derrière le bouton de tir. Il tient désormais compte des zones tactiles, du joystick mobile et des panneaux du haut. Une petite flèche montre la direction quand le losange se décale. Dans la lunette, « OBJ. » précise que la distance se rapporte à l’objectif de mission.

Le contrôle des 36 configurations tactiles couvre trois formats d’écran, deux côtés, trois tailles et deux vues. Hors lunette, 5 670 positions de repère ont été vérifiées. Les 15 passages de la cinématique au jeu ont été testés avec des événements tactiles, clavier et manette simulés.

### Vérifications et films

- Les 25 missions, 50 distinctions et 120 parcours passent les contrôles automatiques sur les sources et les ressources extraites de l’APK. Les 827 volumes de collision des cinq régions donnent le même fichier binaire qu’en 0.14.0.
- Les 50 parcours de patrouille cumulent 15 000 pas. Le contrôle de caméra couvre 12 025 échantillons et 75 interruptions. Les séries de régression incluent 20 420 contrôles de marche, 2 423 sur les véhicules et 927 sur les impacts.
- Sur les [20 cadrages de référence](docs/rendu-0.15.0.csv), les appels de dessin passent de 4 615 à 4 625 et les primitives de 3 702 020 à 3 459 696. La somme des nœuds sur ces vues monte de 6 155 à 6 370. Une baisse des primitives ne garantit aucun gain de cadence, notamment à cause du coût des reflets par pixel.
- Le film de la mission 16 commence près de la maison. Après ce placement, 215 événements tactiles pilotent la visée, le tir, le déplacement et le rechargement. Le second film suit cinq travellings de deux secondes sur les cartes. Les deux prises utilisent les ressources du paquet Android dans Godot 4.7.2 sur ordinateur, à 1 280 × 720 et 24 images par seconde.
- Un gain constant adapté à chaque piste rapproche les niveaux stéréo et 5.1 sans compresser les tirs. Les deux pistes AAC mesurent −20,1 LUFS sur la mission et −20,0 LUFS sur les villages. Le jeu spatialise ses sons en stéréo. Le 5.1 est produit hors ligne pour les films.
- APK ARM64, code 15, API minimale 24, signatures de test v2 et v3 vérifiées. Le certificat correspond à la 0.14.0. Les contrôles automatisés ne remplacent pas l’installation, le suivi thermique et un essai manette sur téléphone. Le jeu reste un prototype.

## 0.14.0 • 21 décembre 2026

### Le camion de ravitaillement

En mission 01, le premier camion se trouve à droite de la route du clocher. La cabine a un pare-brise en deux parties, des essuie-glaces, des rétroviseurs et des ouïes de ventilation. Les arceaux déforment la bâche entre les sangles. Les six roues portent des crampons et des moyeux. La poussière, la peinture, la réflexion du ciel et la neige varient selon la région.

![La route du clocher en vue subjective](docs/convoi.jpg)

Le placement des 43 véhicules s’appuie sur quatre points du terrain. La hauteur des six roues a été comparée aux triangles du sol. Sur les [258 contrôles](docs/roues-0.14.0.csv), l’écart estimé va de −15,2 à +15,1 mm. Les roues ne disposent pas d’une suspension indépendante.

### Impacts sur les vitres

Le jeu recherche le triangle touché sur le modèle détaillé. L’impact sur une vitre génère un réseau de fissures limité aux deux triangles du carreau. Les éclats sont au nombre de 23 en mode normal et de 11 en mode Éco. Le bruitage mono original combine une impulsion, des résonances et des tintements décroissants. Le son vient du point de contact. La trace rejoint les 24 dernières marques du niveau.

![Fissure sur le carreau gauche du pare-brise](docs/fissure.jpg)

Les premiers tests ont révélé que les miroirs étaient compris dans les vitres. Ils ont désormais une finition distincte. Les quatre vitres de chaque camion sont contrôlées, ainsi que le métal de la calandre, le bois des panneaux et la neige sur le toit dans les Ardennes. Les anciens volumes de déplacement et de couverture sont conservés. Une vitre fissurée ne s’ouvre pas et les camions restent immobiles. La toile et les pneus ne disposent pas de réaction spécifique.

### Coût du rendu

Les trois maillages partagés comptent 16 956, 3 156 et 1 084 triangles. Un matériau par niveau regroupe les surfaces. La taille apparente dans la caméra détermine le modèle à afficher. Des seuils distincts à l’approche et à l’éloignement évitent les basculements répétés. La silhouette lointaine sert aussi à calculer les ombres.

Les [20 vues des deux versions](docs/rendu-0.14.0.csv) sont rendues sur ordinateur avec Godot 4.7.2 et Mesa llvmpipe en 1 280 × 720 à partir des ressources des APK. Les chiffres additionnent les cinq régions pour chaque cadrage.

| Cadrage | Appels 0.13.0 | Appels 0.14.0 | Primitives 0.13.0 | Primitives 0.14.0 |
|---|---:|---:|---:|---:|
| Introduction | 925 | 885 | 988 572 | 952 856 |
| Vue libre | 1 486 | 1 455 | 1 178 965 | 1 166 325 |
| Éco | 1 083 | 1 077 | 657 455 | 655 475 |
| Lunette ×10 | 1 243 | 1 198 | 972 664 | 927 364 |
| Total | 4 737 | 4 615 | 3 797 656 | 3 702 020 |

Le total diminue de 2,6 % pour les appels et de 2,5 % pour les primitives. La vue libre du début en Normandie augmente localement de 7,4 % pour les primitives, de 228 229 à 245 033. Le nombre cumulé de nœuds des 20 scènes augmente de 3,6 %. Ces compteurs ne mesurent ni la cadence ni la consommation sur Android.

### Validation et films

- Les sources et les ressources de l’APK passent les 2 423 contrôles des véhicules. Les simulations valident les 25 missions, 120 chemins, 50 distinctions, 96 situations de recharge et 52 contrôles des commandes. Les tests complémentaires couvrent 36 configurations tactiles et 15 essais de commandes simulées.
- La régression vérifie aussi les 50 circuits des gardes, 20 420 assertions de marche, 390 contrôles de modèles, 927 contrôles d’impacts, 341 contrôles des radios avec affichage et 12 025 échantillons de caméra.
- Le film *Pare-brise* dure neuf secondes. Le pilote reproduit 215 événements tactiles depuis le départ de la mission 01. Il vise, tire sur le verre, avance de 6,93 m et recharge. Il ne termine pas la mission. *Cinq fronts* dure dix secondes et utilise cinq travellings réalisés dans les cartes avec une caméra de tournage sans interface. Les deux films proposent une piste stéréo du moteur et un mixage 5.1 reconstruit hors ligne.
- Le comparatif rassemble 15 paires de vues des véhicules et 20 paires de vues de référence. Les images à la lunette en Normandie, en Provence et en Rhénanie sont identiques entre les versions.
- L’APK ARM64 de code 14 conserve le certificat de test de la 0.13.0. Aucune permission demandée. Signatures v2 et v3 et alignements ZIP et ELF pour pages de 16 Kio vérifiés. L’installation, la chauffe, la fluidité et la latence sur appareil et manette physiques restent à vérifier.

## 0.13.0 • 21 décembre 2026

### La patrouille perdue

En mission 17, le garde traverse la route enneigée puis tourne vers le joueur. Le pied porteur reste à sa place pendant que la deuxième botte se lève et pivote. Le bassin descend en fin de foulée. Deux articulations supplémentaires permettent aux semelles de suivre les faces du terrain indépendamment des tibias. Les ombres de proximité sont regroupées dans un seul lot et s’atténuent quand le pied se lève. Les pas audibles sont émis à la position du pied qui se pose.

Une chute repart de la pose du soldat au moment du tir. Les genoux plient, la tête pivote, le fusil quitte les mains et l’équipement heurte le sol. La séquence de 0,94 seconde s’appuie sur des points du relief. Le bruitage mono original combine frottement du tissu, chocs sourds et vibrations métalliques. La position du personnage détermine sa direction à l’écoute.

![Comparaison en marche sur le même trajet](docs/appuis.jpg)

### Essais des appuis

Sur les [30 parcours rectilignes](docs/appuis-0.13.0.csv), le script mesure le déplacement horizontal de chaque semelle entre deux images et additionne chaque fois le plus petit des deux déplacements. La référence est le centre de la semelle sous le tibia en 0.12.0 et le point d’appui de la botte en 0.13.0. Sur quatre secondes à 1,17 m/s, la moyenne passe de 2,024 m à moins de 1 mm. À 2,4 m/s, elle passe de 3,990 m à moins de 1 mm. L’indicateur teste l’immobilité d’au moins un pied. Il ne mesure ni la pression ni le frottement du sol.

Les cinq régions sont testées à 24, 30 et 60 Hz simulés. Le contrôle compare aussi les semelles au relief par intersection avec les triangles, vérifie les attaches des chevilles, les demi-tours sur place, les ombres, les poses de chute et le redéploiement. Les sources et les ressources de l’APK donnent le même résultat sur 20 420 vérifications.

Un contrôle supplémentaire des 50 circuits à 10 Hz a révélé un étirement de la jambe en sortie de virage. La marche avance désormais le transfert de poids lorsque le pied arrière arrive en limite de portée. La distance maximale entre hanche et cheville passe de 0,967 m à 0,808 m sur 15 000 mises à jour. Le dernier passage mesure 2 600 contacts. La trajectoire du garde reste celle de la navigation existante.

### Rendu et validation

Les maillages proches du garde et de l’officier comptent respectivement 9 908 et 9 816 triangles. Les modèles éloignés en ont 1 140 et 1 200. Les [20 cadrages fixes](docs/rendu-0.13.0.csv) des cinq fronts totalisent 4 737 appels de dessin contre 4 730 et 3 797 656 primitives contre 3 792 672. En vue libre et en mode Éco, le nombre d’appels reste identique. La vue ×10 ajoute un appel par cadrage. Mesures de Godot 4.7.2 avec Mesa llvmpipe en 1 280 × 720 sur ordinateur.

- L’APK ARM64 porte le code 13, avec le certificat de test précédent, les signatures v2 et v3, les alignements ZIP et ELF vérifiés pour les pages de 16 Kio et aucune permission demandée.
- Les simulations valident 25 missions, 120 chemins, 50 distinctions, 96 scénarios de rechargement et 52 contrôles de commandes. Les tests couvrent aussi 390 contrôles des modèles, 927 des impacts, 331 du poste radio et 12 025 échantillons de caméra.
- Le film de huit secondes suit un garde de la mission 17. Le script place le joueur et pilote la visée, les deux grossissements et le tir. La détection, la riposte et les munitions suivent la logique du jeu. Neuf sons de pas et un choc de l’équipement ont été contrôlés à leur point d’émission. La piste stéréo vient du moteur. Le mixage 5.1 du film est reconstruit hors ligne.
- Le ralenti comparatif utilise un plan d’étude sans interface. La caméra et le trajet sont imposés. Les deux versions sont rendues à partir des ressources des APK. Le rapport interactif ajoute quinze paires d’images aux vingt vues comparées.
- L’animation reste procédurale. Le corps et l’arme peuvent traverser un accessoire pendant la chute. Les volumes de tir restent simplifiés. Aucun téléphone ni aucune manette physique ne sont connectés pour mesurer la fluidité, la chauffe, l’installation ou la latence.

## 0.12.0 • 21 décembre 2026

### Sur le fil

Le deuxième plan d’introduction des missions commençant par une radio ou un poste d’écoute suit désormais la façade de l’appareil. Les deux boutons de réglage, la grille, les protections, la poignée, les fiches et les câbles appartiennent au modèle 3D. Le récepteur allié garde son repère jaune. Le TR 44 est un dessin original fictif. La plaque, les graduations rétroéclairées, les textures de fumée et le bruitage ont été créés pour ce projet.

La destruction du poste conserve le coffre et laisse un châssis ouvert, une antenne pliée et des fils pendants. Le court-circuit produit une lueur, deux reprises électriques, des étincelles, des fragments et de la fumée. Le bruitage spatialisé remplace le tonnerre qui accompagnait ce tir. Une première vérification a montré qu’en mettant le jeu en pause juste après le tir, le son pouvait encore démarrer au pas de physique suivant. Le jeu annule maintenant cette lecture en attente et la relance à la reprise. La pause fige aussi les particules du poste.

### Rendu et budget mobile

Le modèle proche utilise 5 080 triangles et huit surfaces, le modèle lointain 348 triangles et une surface. Les poignées et fermoirs sont conservés à distance après détection d’une différence d’encombrement. Les maillages sont partagés entre postes et la carcasse est préparée au chargement. Les éléments temporaires disparaissent après 5,4 secondes. Les deux nœuds de l’épave demeurent jusqu’au redéploiement.

Les [20 vues fixes](docs/rendu-0.12.0.csv) comparent les ressources des APK 0.11.0 et 0.12.0 sous Godot 4.7.2 avec Mesa llvmpipe sur ordinateur en 1 280 × 720. Les sommes augmentent de 0,3 % pour les appels de dessin et de 1,6 % pour les primitives. À la lunette ×10, la géométrie progresse de 5,8 %.

| Cadrage | Appels 0.11.0 | Appels 0.12.0 | Primitives 0.11.0 | Primitives 0.12.0 |
| --- | ---: | ---: | ---: | ---: |
| Vue libre | 1 486 | 1 486 | 1 180 219 | 1 178 959 |
| Éco | 1 083 | 1 083 | 658 229 | 657 449 |
| Lunette ×10 | 1 226 | 1 238 | 915 550 | 968 734 |
| Cinématique | 921 | 923 | 979 146 | 987 530 |

Les [16 mesures de la décharge](docs/poste-0.12.0.csv) utilisent un cadrage fixe à la lunette à environ 49 m. Le maximum observé passe de 263 appels avant le tir à 264 durant l’effet en qualité normale. En mode Éco, il passe de 188 à 192. Dans ce mode, le moteur désactive la source lumineuse de la décharge et réduit les émissions de 46 à 23 étincelles, de 10 à 5 fragments et de 19 à 10 volutes. Les compteurs ne mesurent pas la cadence sur téléphone.

### Vérifications et limites

- Les 331 contrôles du poste réussissent sur les sources et les ressources compilées, dans les cinq régions et les deux modes graphiques. L’essai avec affichage ajoute dix vérifications des positions réellement soumises au moteur. Le second tir, les destructions multiples, les redémarrages, la pause et le récepteur allié sont couverts.
- Les simulations valident les 25 missions, 50 distinctions, 120 chemins, 96 cas de rechargement, 52 contrôles des commandes, 390 vérifications des personnages et 927 contrôles des autres impacts. La caméra passe les 12 025 positions et 75 interruptions. Les 50 parcours de patrouille passent également.
- L’APK ARM64 de code de version 12 conserve le certificat de test de la 0.11.0. Le manifeste ne demande aucune permission. Les signatures v2 et v3, l’alignement ZIP et ELF pour pages de 16 Kio et les ressources des nouveaux effets ont été contrôlés.
- Le film *Sur le fil* reproduit 167 événements tactiles à partir du départ de la mission 16. Le pilote de test connaît la position de la cible. Il détruit le poste et recharge. Le film s’arrête au deuxième objectif. Les essais couvrent aussi 36 dispositions tactiles et 15 transitions des cinématiques aux commandes. La stéréo est enregistrée dans Godot et le mixage 5.1 des films est produit séparément.
- Le plan *Court-circuit* utilise une caméra rapprochée sans interface, avec le tir et la validation d’objectif du jeu. Les fragments suivent des trajectoires calculées sur un plan local et ne heurtent pas les autres objets. L’épave est décorative. Les essais sur appareil Android et manette physique restent à faire.

## 0.11.0 • 21 décembre 2026

### Décors de proximité et impacts

Les 125 caisses des cinq régions ont des planches séparées, deux sangles, des fermoirs et un pochoir usé. La première prise dans les Ardennes a révélé un poteau qui traversait une caisse et un bloc de neige à angles droits. Les lampes ont été déplacées, deux sources lumineuses ajoutées au premier poste et les deux bas-côtés de chaque poste remodelés en congères continues. Les couvercles portent une couche de neige irrégulière.

Lorsqu’un tir manque les cibles de la mission, le jeu cherche la première surface parmi les pièces fixes enregistrées, les triangles du terrain et ceux de la neige. Les éclats, la poussière, le son et la trace changent selon la matière. Les cinq sons mono ont été synthétisés pour le jeu. Les traces restent orientées selon la face touchée. La plus ancienne disparaît à la 25e et le redéploiement nettoie les autres.

Le tir conserve les règles de visibilité et les volumes de collision antérieurs pour les objectifs. Les objets ne cassent pas. Le feuillage, les troncs, les cylindres et les très petites pièces ne disposent pas tous d’une surface de contact. Une trace peut dépasser le bord d’une planche. La neige ne se déforme pas.

### Mesures et contrôles

Les [20 cadrages](docs/rendu-0.11.0.csv) comparent les ressources des deux APK sous Godot 4.7.2 et Mesa llvmpipe en 1 280 × 720, hors tirs. Les appels de dessin augmentent de 4,2 % et les primitives de 6,0 %. Le premier prototype du pochoir utilisait 450 petits volumes. Les 50 marquages définitifs partagent une texture et un seul lot de surfaces planes, sans ombres additionnelles.

| Cadrage | Appels 0.10.0 | Appels 0.11.0 | Primitives 0.10.0 | Primitives 0.11.0 |
| --- | ---: | ---: | ---: | ---: |
| Vue libre | 1 420 | 1 486 | 1 107 239 | 1 180 219 |
| Éco | 1 050 | 1 083 | 625 077 | 658 229 |
| Lunette ×10 | 1 187 | 1 226 | 870 638 | 915 550 |
| Cinématique | 868 | 921 | 918 706 | 979 146 |

Les deux simulations de campagne, sur les sources puis sur les ressources compilées extraites de l’APK, ont terminé les 25 missions et vérifié les 50 distinctions, 120 chemins, 52 cas de commandes et 96 cas de rechargement. Les essais complémentaires ont couvert 12 025 positions de caméra, 75 interruptions de cinématique, 50 parcours de patrouilles et 390 vérifications des personnages. Les commandes de passage au jeu ont été exercées au tactile, à la manette et au clavier par événements simulés. Les sauvegardes et réglages ont été relus après redémarrage.

La version ARM64 signée, de code de version 11, conserve le certificat de test de la 0.10.0. Les contrôles statiques confirment les signatures v2 et v3, l’alignement ZIP et ELF 16 Kio et la présence des cinq sons. Les essais logiciels ne mesurent ni la cadence, ni la chauffe, ni la latence sur Android. L’installation sur appareil physique et la manette Bluetooth restent à vérifier.

Les 927 vérifications d’impact ont réussi sur les sources et sur les ressources compilées. Elles couvrent les 125 caisses, leurs sangles, les couvercles enneigés, les congères, le terrain, les faces inclinées et les tirs vers le ciel. Les tests contrôlent aussi les positions des cinq sources audio et la suppression des neuf émetteurs de particules et des cinq lecteurs après la fin des effets. Les 36 configurations tactiles et les 15 passages de la cinématique au jeu ont réussi.

### Prises de vue

La galerie hors ligne présente 20 images et cinq sons isolés. Le plan court de 7,5 secondes utilise une position initiale avancée pour tester trois matières en mission 16. Les images et la stéréo ont été enregistrées en mode film avec les ressources de l’APK sur ordinateur. Le mixage 5.1 des films est calculé séparément à partir des événements du moteur. Le jeu reste en stéréo.

## 0.10.0 • 21 décembre 2026

### Patrouilles et observation

Les gardes portent maintenant un casque à rebord et les officiers une casquette à visière. Visages, foulards, vestes, bottes, ceinturons et équipements sont construits par le générateur du projet. Chaque personnage possède onze articulations. Les avant-bras suivent les deux prises du fusil pendant la marche, la mise en joue et le recul. Le personnage tourne la tête en veille, relève l’arme au soupçon et épaule au contact. Le son des tirs part de l’arme et un bref éclair apparaît au canon.

Les missions 01 et 09 passent par un gros plan de l’observateur. Les deux niveaux de détail emploient le même squelette. L’officier passe de 9 688 à 1 200 triangles à distance et le garde de 9 780 à 1 140. Le premier essai a montré une différence de largeur au niveau de la ceinture. La gourde et l’étui conservent maintenant leur volume sur les modèles éloignés. Les personnages hors champ conservent une silhouette simplifiée pour les ombres.

### Mesures sur les ressources compilées

Les [20 cadrages](docs/rendu-0.10.0.csv) reprennent les mêmes points de vue sur les cinq cartes, sous Godot 4.7.2 avec Mesa llvmpipe à 1 280 × 720. Les sommes comparent les versions 0.9.0 et 0.10.0. Les modèles articulés réduisent le nombre d’appels de dessin et augmentent la géométrie visible, surtout à la lunette.

| Cadrage | Appels avant | Appels après | Primitives avant | Primitives après |
| --- | ---: | ---: | ---: | ---: |
| Vue libre | 1 534 | 1 420 | 1 094 851 | 1 107 239 |
| Éco | 1 122 | 1 050 | 617 253 | 625 077 |
| Lunette ×10 | 1 497 | 1 187 | 668 518 | 870 638 |
| Cinématique | 954 | 868 | 850 802 | 918 706 |
| Ensemble | 5 107 | 4 525 | 3 231 424 | 3 521 660 |

### Vérifications et limites

- Les 390 contrôles des maillages et articulations ont réussi sur les sources et les ressources de l’APK. Ils vérifient notamment les mains au contact de la crosse, la foulée, le recul et le retour en position à 24, 30 et 60 Hz simulés.
- Les simulations de campagne ont validé les objectifs des 25 missions, les 120 recherches d’itinéraire, 96 cas de recharge et 52 contrôles des commandes. Les essais de caméra couvrent 12 025 poses et 75 passages directs. Les patrouilles ont parcouru 50 circuits de test.
- La lecture des réglages après relance, la sauvegarde de campagne, la reprise du largage, 15 passages de la cinématique au jeu et la spatialisation stéréo ont été vérifiés à partir des ressources compilées.
- APK de test ARM64, code 10, API minimale 24, cible 36, même certificat que la 0.9.0. Contrôle des signatures v2 et v3, de l’alignement ZIP et des six segments ELF pour les pages de 16 Kio. Le manifeste ne demande aucune permission.
- *Le chant des cigales* fait jouer la mission 09 par 167 événements tactiles simulés. Le pilote de test utilise la position de la cible. *Contact* place le joueur à 15 m du poste avant de laisser l’IA réagir. Le joueur ne tire pas dans ce deuxième essai. La stéréo provient du moteur. Le mixage 5.1 du premier film est calculé après la capture.

Les deux silhouettes de base se répètent. Les visages restent stylisés, sans animation faciale. Les pieds suivent un cycle de marche sans adaptation individuelle à la pente. Aucun téléphone ni contrôleur physique n’était disponible. Les compteurs de rendu ne mesurent ni la cadence ni la chauffe sur Android. Les prochaines améliorations visuelles pourront porter sur les décors proches et les réactions de l’environnement aux impacts.

## 0.9.0 • 21 décembre 2026

### Optimisation des cinq cartes

Les quinze gardes et les radios d’une région partagent trois modèles de base. Le torse et chaque jambe gardent leur propre mouvement. De loin, une surface colorée par pièce remplace plusieurs matériaux et les formes arrondies utilisent moins de triangles. Quand la caméra s’approche ou que la lunette grossit le sujet, le modèle détaillé revient. Deux seuils distincts évitent les changements répétés de détail près de la limite. Cette sélection graphique laisse les collisions, la perception et les objectifs inchangés.

Les grands groupes de bâtiments et de cylindres sont répartis par cellules de 120 m. Les herbes utilisent des cellules de 88 m. Cela permet au moteur d’écarter les groupes invisibles pour la caméra ou une cascade d’ombres. Les cylindres statiques ont aussi perdu un anneau de sommets superflu.

### Mesures et essais

Godot 4.7.2 a rendu les ressources extraites des APK 0.8.0 et 0.9.0 avec Mesa llvmpipe sur ordinateur en 1 280 × 720. Chaque ligne additionne cinq images, une par front. Les vingt cadrages montrent une réduction des appels et des primitives. Le [tableau détaillé](docs/rendu-0.9.0.csv) permet de distinguer les cas où le gain est plus faible.

| Cadrage | Appels 0.8.0 | Appels 0.9.0 | Baisse des appels | Baisse des primitives |
| --- | ---: | ---: | ---: | ---: |
| Vue libre | 3 356 | 1 534 | 54,3 % | 37,9 % |
| Éco | 2 230 | 1 122 | 49,7 % | 27,6 % |
| Lunette ×10 | 2 246 | 1 497 | 33,3 % | 52,2 % |
| Cinématique | 1 635 | 954 | 41,7 % | 44,1 % |
| Ensemble | 9 467 | 5 107 | 46,1 % | 41,6 % |

- Les 225 vérifications du niveau de détail sont passées sur les sources et les ressources compilées. Elles couvrent le partage des maillages, les dimensions, le zoom ×6 et ×10, les articulations, la densité d’herbe et le renouvellement des radios.
- Les suites ont validé les objectifs des 25 missions par simulation, 120 recherches de chemin, 96 cas de recharge et 52 contrôles des entrées. Les contrôles séparés couvrent 12 025 poses de caméra, 75 passages directs et 50 itinéraires de patrouille.
- Sur les ressources de l’APK, 15 transitions d’entrée ont réussi. La sauvegarde, la reprise du largage et le déplacement d’un bruit de pas entre les deux canaux stéréo ont été vérifiés.
- L’APK ARM64 porte le code 9 et le même certificat de test que la 0.8.0. Le manifeste indique une API minimale de 24, une cible de 36 et aucune permission demandée. Les signatures v2 et v3, l’alignement ZIP et les six segments de chargement ELF des deux bibliothèques natives passent les contrôles pour les pages de 16 Kio.

### Film et limites

Dans *Sur le fil*, 167 événements tactiles simulés pilotent l’approche, la visée ×6 puis ×10, la destruction du poste radio et le rechargement. Le script de capture connaît la position de l’objectif et reste exclu de l’APK. Le film dure 11 secondes à 24 images par seconde. Le moteur fournit la stéréo. La piste 5.1 est mixée après capture à partir de 23 sources.

Les compteurs de rendu ne donnent aucune mesure de cadence sur téléphone. Aucun appareil Android ni contrôleur physique n’était connecté. L’installation, la fluidité pendant les transitions, les vibrations, la chauffe et l’autonomie restent à vérifier sur matériel. La présentation des visages, des uniformes et des mouvements à la lunette reste une priorité visuelle.

## 0.8.0 • 21 décembre 2026

### Commandes sur smartphone

La mission 11, *Lisière noire*, sert de parcours d’essai. Le joueur peut avancer et regarder avec deux doigts indépendants. Un troisième contact peut actionner les boutons sans déplacer le point de départ du premier pouce. Un geste annulé relâche sa commande. En mode Maintien, on peut faire glisser le pouce depuis Visée et quitter la lunette en le relevant. L’interface propose trois tailles et une disposition gaucher qui échange les côtés.

Le panneau **Commandes** affiche les deux sticks et les gâchettes en direct. Il mémorise huit réglages. La zone morte radiale est réglable de 8 à 25 %. La courbe du stick droit facilite les petits mouvements. À ×6 et ×10, la rotation dépend du champ de vision et d’un réglage propre à la lunette. La perte de la manette active met le jeu en pause. Il faut relâcher RT avant de tirer à la reprise.

### Vérifications

- Les sources et les ressources compilées extraites de l’APK ont passé les 52 contrôles des entrées, les 96 cas de recharge, les scénarios des 25 missions et les 120 recherches de chemin. Les tests de campagne déplacent le joueur aux points de contrôle.
- Le moteur a vérifié les zones tactiles de 36 dispositions en 1 280 × 720, 1 600 × 720 et 1 280 × 960. Aucun bouton de jeu hors écran ou superposé dans ces essais. Les 15 transitions entre cinématique et jeu ont réussi sur les ressources de l’APK.
- La simulation des cinq fronts couvre 12 025 positions de caméra, 75 passages directs et 15 000 pas de simulation sur 50 circuits de patrouille. Le contrôle stéréo retrouve 10 dB d’écart entre les deux côtés pour le pas isolé et une atténuation derrière l’obstacle.
- Un essai sur disque avec une ancienne sauvegarde vérifie la sensibilité à 65 %, les sept autres réglages, les missions réussies et les options de musique et d’économie après relance. Un second scénario vérifie le meilleur temps, deux distinctions, la pause et la reprise du largage.
- APK de test ARM64, code 8, Android 7 minimum, cible API 36. Signatures v2 et v3, certificat identique aux versions précédentes et alignement ZIP vérifié pour les pages de 16 Kio.

### Film et limites

Le film des Vosges dure 11 secondes. Un script envoie 167 événements tactiles au jeu, en utilisant la position de la cible pour calculer les glissements. L’observation est validée, un garde est touché et le magasin retrouve cinq cartouches après rechargement. Ce pilote de capture est exclu de l’APK. La version stéréo utilise la sortie du moteur et la version 5.1 est mixée après la capture.

Les rendus proviennent de Godot sur ordinateur. Aucun téléphone ou contrôleur physique n’a servi pendant ces essais. Les vibrations, la latence Bluetooth, les découpes d’écran, la chauffe et les performances sur GPU mobile restent à mesurer. La prochaine étape porte sur l’optimisation des cinq cartes et la validation Android.

## 0.7.0 • 21 décembre 2026

### Musique et spatialisation

« Guet » et « Urgence » accompagnent le thème « Veille » dans trois boucles synchronisées de 48 secondes à 80 pulsations par minute. Le niveau des cordes suit la suspicion. Les percussions et les cuivres montent au contact, puis diminuent quand la patrouille perd le joueur de vue. Le mixage baisse la musique et les ambiances à la lunette et au départ du coup. La pause suspend les trois pistes et les deux boucles locales. Le réglage Musique conserve les sons d’environnement.

Dix ambiances mono originales sont réparties sur les cinq cartes. Deux sources restent actives par front et suivent les points d’émission les plus proches. Les gardes produisent des pas au rythme de leur animation dans un rayon de 38 m. Leurs tirs partent à hauteur d’épaule. Un obstacle solide applique aux sons concernés une atténuation de 6 dB et un filtre passe-bas à 1 150 Hz. Un limiteur protège la sortie principale.

### Vérifications

- Quatre états de patrouille testés à 24, 30, 60 et 90 mises à jour par seconde. Contrôle de la durée des boucles, des gains, de la baisse au tir, de la pause et de la sélection des sources sur chaque carte.
- Trois pas identiques enregistrés à gauche, à droite puis à droite derrière un obstacle. Les sources et les données extraites du paquet produisent le même résultat à 0,1 dB près. La séparation gauche-droite atteint 10 dB. Sur le canal droit, le pas passe de −24,9 à −32,1 dBFS derrière l’obstacle et de −45,9 à −71,4 dBFS au-dessus de 3,2 kHz.
- Film automatisé de la première mission sous Godot 4.7.2 sur Linux. Le joueur s’approche, vise, tire, passe derrière le camion et recharge. Le relevé des 396 images contient 192 images d’ouverture, puis 79 de routine, 22 de soupçon, 27 de contact et 76 de recherche. Le tir valide le premier objectif.
- Les deux films de 16,5 secondes ont été décodés intégralement en 1 280 × 720 à 24 images par seconde. La version stéréo utilise le son du moteur. Le mixage 5.1 séparé reprend 30 sources et les positions relatives à la caméra relevées pendant la même prise. Les six canaux sont actifs.
- Les 25 simulations de missions et 120 segments passent avec les sources et les ressources extraites de l’APK. Vérification de 96 cas de recharge, 255 positions des colis, 50 distinctions, 15 000 pas de patrouille, 12 025 positions de caméra et 75 passages directs. Les 15 essais de reprise avec les commandes simulées ont été refaits seuls pour éviter un conflit de capture de souris entre fenêtres Linux. Sauvegarde de test, reprise du largage et deux premiers objectifs de la sixième mission validés.
- Android ARM64, version 7, API minimale 24, cible 36. Signatures v2 et v3, alignement 16 Kio et continuité du certificat de test contrôlés.

### Limites et suite

L’enregistreur multicanal de Godot a planté lors des essais sur cette machine. La piste 5.1 du film est donc calculée hors ligne. La sortie multicanale sur téléphone reste à vérifier. Les sons sont synthétisés et le filtrage des obstacles repose sur la ligne de vue. Les tests de campagne déplacent le personnage aux points de contrôle. Le prochain passage porte sur les commandes tactiles et la manette. Les essais sur téléphone physique restent à réaliser.

## 0.6.0 • 21 décembre 2026

### Ouvertures des 25 opérations

Le survol unique de 4,5 secondes devient une séquence de huit secondes calculée dans chaque carte. Les cinq plans d’ouverture suivent un bimoteur derrière le clocher normand, les ailes des moulins provençaux, un envol d’oiseaux dans les Vosges, la route éclairée des Ardennes et les cheminées de Rhénanie. Les moulins continuent de tourner pendant la partie.

Le plan suivant présente le premier objectif avec sa consigne en français. Les radios ont un cadran gradué rétroéclairé. Pendant les cinq largages, la caméra suit le colis en altitude. La descente se poursuit au début de la partie sans consommer de temps de jeu pendant le film.

La dernière trajectoire suit une courbe de Bézier et rejoint la position, les angles de visée et le champ de vision du joueur. Les bandes noires se rétractent et le fusil monte à l’épaule. Passer la scène amène au même point et retire les éléments réservés au film. Les repères des scénarios de capture sont désormais relatifs au début du jeu.

### Vérifications

- 12 025 positions de caméra contrôlées à 60 Hz sur 25 opérations et 75 passages directs. Le premier essai avait révélé une trajectoire sous le relief vosgien. Le deuxième ne signale plus d’intersection avec les volumes solides ni d’occultation du sujet du plan rapproché.
- Tests de campagne sous Godot 4.7.2 sur Linux avec les sources et les données extraites du paquet Android. Les 25 simulations placent le personnage aux points de contrôle. Les 120 segments, les 96 scénarios de recharge, les 255 positions des colis et les 50 distinctions sont vérifiés.
- 15 essais supplémentaires avec les ressources de l’APK et le HUD affiché. Un appui tactile, le bouton A et la barre d’espace sont simulés successivement sur les cinq fronts. La reprise de la sauvegarde de test, la mise en pause du largage et les deux premières étapes de la mission 6 passent également.
- Le premier rendu surexposait le cadran de la radio. Les graduations utilisent à présent une texture indépendante de l’éclairage ambiant. Le nouveau gros plan a été vérifié avec les données extraites de l’APK.
- Contrôle des 50 circuits de patrouille sur 15 000 pas de simulation.
- Android ARM64, version 6, API minimale 24, cible 36. Contrôle des signatures v2 et v3, du certificat de test et de l’alignement 16 Kio.
- Deux rendus Godot sous Linux en 1 280 × 720 à 24 images par seconde. « Sur le fil » montre l’ouverture, l’approche, le tir sur la radio et la recharge. Le montage des cinq fronts regroupe les premiers plans. Son mixage 5.1 distinct suit le passage de l’avion de gauche à droite.

### Limites et suite

Les séquences réutilisent cinq trajectoires régionales et des cadrages par type d’objectif. Le contrôle automatique ne couvre pas tout le feuillage décoratif ni les bords de l’image. Les personnages et les interactions restent schématiques. Le gameplay enregistré est stéréo. La prochaine étape concerne la musique et la spatialisation en jeu. Les performances, les sorties audio et les commandes restent à valider sur un téléphone accompagné d’une manette physique.

## 0.5.0 • 21 décembre 2026

### Campagne et progression

Les 25 opérations totalisent 108 étapes et neuf types d’objectifs. Cinq largages mettent en scène un bimoteur, une voilure à vingt panneaux et une caisse. La caméra accompagne la descente à la fin du survol. Il faut attendre l’atterrissage pour récupérer le ravitaillement. Le survol, le choc au sol et les impulsions radio ont leurs propres sons spatialisés.

Dix opérations demandent une écoute continue au récepteur allié. La progression s’interrompt et repart de zéro si le joueur quitte la zone ou perd la vue du poste. Douze opérations se terminent par quatre secondes de discrétion au point de repli. Une recherche ennemie reste compatible avec le départ tant qu’aucun garde ne soupçonne ou n’identifie le joueur.

Chaque victoire peut rapporter deux distinctions indépendantes. L’une récompense l’absence de blessure, l’autre fixe une condition de temps, de détection, de précision ou de nombre de tirs. Le jeu conserve les distinctions gagnées sur plusieurs tentatives et le meilleur temps par mission. Les anciennes victoires restent acquises. Les records et distinctions ne sont pas attribués rétroactivement. Les missions sont libres d’accès et « Continuer » propose la prochaine opération inachevée.

### Vérifications

- Tests des sources puis des scripts et ressources extraits de l’APK sous Godot 4.7.2 sur Linux. Les 25 simulations et les 120 segments passent. Le décompte des segments inclut le second membre des 12 patrouilles. Le contrôle des missions positionne le joueur près des objectifs.
- 255 positions de descente des cinq colis vérifiées. Contrôle de la collecte, du redémarrage, des interruptions de l’écoute et du repli, des limites des 50 distinctions et de la conservation du meilleur résultat.
- Sauvegarde isolée de test au format précédent, lue puis réécrite sur disque avec les données du paquet. Trois victoires et la sensibilité sont conservées. Une quatrième victoire simulée ajoute deux distinctions et un temps de 71,3 secondes. La quatrième mission est proposée après la troisième. Pause et reprise de la descente vérifiées.
- Régression des commandes, des 96 cas de recharge, des 50 circuits avec 15 000 pas de simulation et des 1 150 positions des caméras. La fermeture du mode de capture accéléré sans affichage laisse maintenant le temps au mélangeur audio de libérer les pistes.
- Film de la mission 6 sous Linux à 24 images par seconde. Le scénario automatisé « Sous les oliviers » ramasse le colis puis valide l’observation. Les données extraites du paquet reproduisent ces deux étapes. Carnet HTML contrôlé aux largeurs de 360 et 1 080 pixels.
- Android ARM64, version 5, API minimale 24, cible 36. Signatures v2 et v3, alignement 16 Kio et certificat de test inchangé contrôlés.

### Limites et suite

La voilure suit une animation paramétrique. Les suspentes et la toile ne simulent pas les collisions avec le vent ou les arbres. La sauvegarde porte sur les résultats des missions terminées. Les captures proviennent du moteur sur ordinateur et le film est stéréo. La jouabilité des défis, les performances Android et la manette physique restent à tester sur appareil. Prochaine priorité, diversifier les cinématiques et les transitions de campagne.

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
