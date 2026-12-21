extends RefCounted

const REGIONS=["Normandie","Provence","Vosges","Ardennes","Rhénanie"]
const DATES=["6 JUIN 1944","15 AOÛT 1944","18 NOVEMBRE 1944","23 DÉCEMBRE 1944","7 MARS 1945"]
const NAMES=[
	"Le clocher muet","Le courrier de Bayeux","Canal treize","Le chemin des haies","Les feux du matin",
	"Sous les oliviers","La route du sel","Dernier télégramme","Le chant des cigales","La porte du Var",
	"Lisière noire","Un nom sur la liste","L’écho du col","La scierie","Avant la neige",
	"Sur le fil","La patrouille perdue","Froid silence","Les deux frères","La nuit de verre",
	"La rive ouest","L’ultime relais","Le convoi gris","Les archives du Rhin","Ligne de brume"]
# Each operation visits one or more sites. S = spotter, R = radio, D = retrieve,
# P = patrol, V = observation with the scope, E = return to extraction.
const ROUTES=[
	"S0 E0","V1 D1 E1","R2 S2 E2","P3 D3 E3","V4 S4 R4 D4 E4",
	"V0 S0 E0","P1 R1 E1","D2 R2 E2","S3 P3 E3","R4 S4 D2 E2",
	"V0 P0 E0","D1 S1 E1","R2 V4 R4 E4","S3 D3 P3 E3","P4 D4 S2 E2",
	"R0 D0 E0","P1 S1 D1 E1","V2 R2 P2 E2","S3 S0 D0 E0","D4 R4 P4 S4 E4",
	"V0 D0 R0 E0","R1 R0 E0","P2 D2 P4 E4","S3 D3 R0 D0 E0","V4 S4 P4 R4 D4 S2 E2"]
const ORDERS={"S":"Neutraliser l’observateur","P":"Arrêter la patrouille","R":"Détruire le poste radio","V":"Observer le poste à la lunette","D":"Récupérer la sacoche","E":"Rejoindre le point de repli"}
const BRIEF=[
	"Les parachutistes traversent le bocage. Un observateur près du clocher dirige les tirs sur leur route.",
	"Un courrier a caché les codes de la Résistance dans la ferme. Identifiez la garde avant de les reprendre.",
	"La radio du carrefour annonce les renforts ennemis. Coupez la transmission et réduisez la garde.",
	"Une patrouille a intercepté nos cartes. Retrouvez-les avant le départ des blindés.",
	"Le dernier relais couvre le passage des convois. Récupérez son registre après avoir coupé les ondes.",
	"Un guetteur surveille la route qui monte de la côte. Confirmez sa présence et ouvrez le passage.",
	"Une colonne débarquée ce matin doit franchir le hameau. Isolez son poste de surveillance.",
	"Les opérateurs abandonnent leur matériel. Prenez le message et empêchez sa retransmission.",
	"Le village commande toute la vallée. Écartez le guetteur et la patrouille qui l’accompagne.",
	"Les deux villages échangent des ordres par radio. Coupez le premier relais et gagnez le second.",
	"Les éclaireurs signalent une embuscade en lisière. Observez le poste et interceptez les gardes.",
	"Un agent figure sur le registre de la ferme. Emparez-vous de la liste et couvrez sa fuite.",
	"Deux antennes se répondent par-delà le col. Retrouvez la seconde après la première coupure.",
	"Les plans du dépôt sont à la scierie. Surveillez la route au retour de la patrouille.",
	"Une équipe de liaison traverse les sapins. Prenez ses documents puis couvrez le secteur voisin.",
	"La neige ralentit les estafettes. Interceptez les messages en attente près de la radio.",
	"Nos hommes ont disparu dans la vallée. Cherchez leur carnet dans le poste de la garde.",
	"Le relais se tait par intermittence. Localisez-le et coupez les communications pour de bon.",
	"Deux observateurs se relaient sur la route. Le second détient le plan des barrages.",
	"Une percée se prépare. Prenez les ordres du poste, isolez sa garde et rejoignez les lignes.",
	"Repérez le centre de transmission sur la rive ouest et saisissez les codes du franchissement.",
	"Les opérateurs ont prévu un relais de secours. Les deux émetteurs doivent se taire.",
	"Le convoi a laissé une escorte sur chaque route. Récupérez sa destination entre les deux postes.",
	"Deux sacoches contiennent les plans du pont. Récupérez les deux parties avant la relève.",
	"Le pont est encore debout. Traversez les deux postes, portez les plans et ouvrez la route du Rhin."]
