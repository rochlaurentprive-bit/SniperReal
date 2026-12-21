extends RefCounted
## The print itself is the unlock. Campaign saves and ribbons remain independent.
const SIZE = Vector2i(480, 360)
var prefix = "user://recon-"
const TITLES = {
	"D": "Garde en diversion",
	"S": "Observateur en poste",
	"P": "Garde en marche",
	"A": "Colis en vol",
	"R": "Émetteur intact",
	"H": "Récepteur allié",
	"B": "Sacoche sur place"
}
const HINTS = {
	"D": "Lancez un galet, puis cadrez le garde qui quitte sa ronde pour inspecter le bruit.",
	"S":
	"Gardez vos distances et cadrez l’observateur du premier poste avant de vous faire repérer.",
	"P":
	"Suivez un garde du premier poste pendant sa ronde. Attendez qu’il marche sans être en alerte.",
	"A":
	"Dès la prise de contrôle, suivez la caisse sous la voile. Déclenchez avant qu’elle touche le sol.",
	"R":
	"Cadrez le boîtier de la radio du premier village avant de la détruire. Évitez le récepteur allié.",
	"H": "Cherchez le bandeau jaune du récepteur allié et photographiez son cadran depuis un abri.",
	"B": "Repérez la sacoche du premier poste avant de la ramasser. Approchez à moins de 35 m."
}
# Each caption is revealed only once the player has made the corresponding print.
const FRAMES = [
	[
		"D",
		"Le détour",
		"Le guetteur est resté au clocher. Son camarade a quitté le chemin à la première pierre."
	],
	[
		"S",
		"Le veilleur",
		"Sur la route de Bayeux, un seul homme surveille la ferme. Le courrier a laissé le portail ouvert."
	],
	[
		"H",
		"Bande jaune",
		"La peinture claire a tenu malgré la pluie. Notre opérateur pourra retrouver le récepteur dans le noir."
	],
	[
		"A",
		"Le balisage",
		"La toile a pris le vent au-dessus des haies. La caisse a franchi le dernier champ."
	],
	[
		"B",
		"La relève",
		"Le cuir porte encore la marque de l’ancienne courroie. Le registre n’a pas quitté la ferme."
	],
	[
		"A",
		"Sur les vignes",
		"Le colis est passé au-dessus des oliviers. Dans la plaine, la colonne attend toujours ses réserves."
	],
	[
		"P",
		"La ronde du sel",
		"Des traces de pas coupent les ornières. La garde emprunte aussi la route des muletiers."
	],
	["H", "Dernière écoute", "À l’abri du mur, le récepteur a survécu au départ des opérateurs."],
	[
		"D",
		"Entre deux chants",
		"Le bruit a traversé le chemin. Un homme s’est détaché de la patrouille au milieu des cigales."
	],
	[
		"R",
		"Le premier relais",
		"L’antenne dépasse à peine du toit. C’est ici que partent les ordres pour le village voisin."
	],
	[
		"P",
		"Sous les sapins",
		"La ronde revient vers la clairière par la même trouée. Les éclaireurs reconnaîtront le passage."
	],
	[
		"B",
		"Les noms",
		"La fermeture est encore intacte. La liste de la ferme pourra repartir avec le prochain courrier."
	],
	[
		"R",
		"Au pied du col",
		"Le relais est toujours en place. Plus haut, les hommes du deuxième poste attendent le signal."
	],
	[
		"A",
		"La clairière",
		"La voile a évité les cimes de justesse. La scierie est à quelques pas du lieu de chute."
	],
	[
		"D",
		"Le bruit des pierres",
		"Un homme se penche au bord de la piste. Le reste de la garde tient toujours le secteur."
	],
	[
		"R",
		"Sous le gel",
		"Du givre couvre les montants, mais les câbles rejoignent encore le poste de transmission."
	],
	[
		"D",
		"Une trace de plus",
		"La sentinelle abandonne un instant sa ronde. De nouvelles empreintes traversent la neige."
	],
	[
		"H",
		"L’écoute du soir",
		"La bande jaune ressort sur le blanc de la vallée. C’est ici que le signal a été entendu."
	],
	[
		"A",
		"Le courrier du ciel",
		"Le dernier pli pour les deux frères descend sous la toile, à l’écart du village."
	],
	[
		"S",
		"La veille de Noël",
		"Malgré les vitres éclairées, l’observateur reste dehors. Le poste attend encore ses ordres."
	],
	[
		"S",
		"Sur la berge",
		"Un guetteur tient la rive ouest. Derrière lui, les bureaux du franchissement sont encore occupés."
	],
	[
		"R",
		"La ligne de secours",
		"Le premier poste est intact. Une deuxième liaison prend le relais de l’autre côté des maisons."
	],
	[
		"P",
		"L’escorte",
		"Le convoi est passé. Des hommes marchent encore dans son sillage, entre les deux postes."
	],
	[
		"A",
		"Dernier passage",
		"Le paquet de l’avion est bien descendu sur la rive prévue. Le pont reste noyé dans la brume."
	],
	[
		"D",
		"Avant le passage",
		"La sentinelle s’est éloignée du premier barrage. De la berge, on distingue enfin la route du pont."
	]
]
var prints = {}
var durable = false
var page = -1
var pending = false
var exposing = false
var flash = 0.
var shown = 0.
var unsaved = {}
var failed = false
var hint = ""
var ready = false
var point = Vector2.ZERO
var generation = 0


func path(index):
	return prefix + "%02d.jpg" % (index + 1)


func load_roll():
	durable = true
	for index in FRAMES.size():
		var file = FileAccess.open(path(index), FileAccess.READ)
		if not file or file.get_length() > 512000 or file.get_length() < 64:
			continue
		var image = Image.new()
		if (
			image.load_jpg_from_buffer(file.get_buffer(file.get_length())) == OK
			and image.get_size() == SIZE
		):
			image.convert(Image.FORMAT_L8)
			prints[index] = ImageTexture.create_from_image(image)


func reset():
	generation += 1
	page = -1
	pending = false
	exposing = false
	shown = 0.
	flash = 0.
	ready = false


func browse(key):
	match key:
		"prev", "next":
			page = posmod(page + (1 if key == "next" else -1), 25)
		"west", "east":
			page = posmod(page + (5 if key == "east" else -5), 25)
		"back", "album", "accept":
			page = -1
		_:
			if key.begins_with("print_"):
				page = int(page / 5) * 5 + int(key.get_slice("_", 1))


func visible_from(g, eye, p):
	if not g.clear_path(eye, p):
		return false
	# A foreground sentry can hide a radio even when the static scenery is clear.
	for e in g.enemies:
		if not e.alive:
			continue
		var feet = e.body.position
		if feet.distance_squared_to(p - Vector3.UP * 1.24) < .001:
			continue
		var ends = Geometry3D.get_closest_points_between_segments(
			eye, p, feet + Vector3.UP * .24, feet + Vector3.UP * 1.61
		)
		if ends[0].distance_squared_to(ends[1]) < .24 * .24:
			return false
	return true


func aim(g, p, limit):
	var d = g.cam.position.distance_to(p)
	if d > limit:
		hint = "Se rapprocher"
		return false
	if d < 4.:
		hint = "Prendre du recul"
		return false
	if g.cam.is_position_behind(p):
		return false
	var screen = g.cam.unproject_position(p)
	var size = g.get_viewport().get_visible_rect().size
	if screen.distance_to(size * .5) > size.y * .118:
		return false
	if not visible_from(g, g.cam.position, p):
		hint = "Vue obstruée"
		return false
	point = screen
	return true


func assess(g):
	var kind = FRAMES[g.mission][0]
	var site = int(g.route[0][1])
	hint = "Centrer le sujet"
	if g.patrol.status == g.patrol.CONTACT:
		hint = "Se mettre à couvert"
		return false
	match kind:
		"A":
			if g.delivery.landed:
				hint = "Colis déjà posé"
				return false
			return aim(g, g.delivery.load_box.global_position + Vector3.UP * .6, 85.)
		"R":
			if not g.radios[site].visible:
				hint = "Poste détruit"
				return false
			return aim(g, g.radios[site].position + Vector3.UP * 1.21, 75.)
		"H":
			return aim(g, g.receiver.position + Vector3.UP * 1.25, 65.)
		"B":
			if not g.bags[site].visible:
				hint = "Sacoche emportée"
				return false
			return aim(g, g.bags[site].position + Vector3.UP * .34, 35.)
		"S":
			if not g.enemies[3 * site].alive:
				hint = "Poste abandonné"
				return false
			if g.patrol.contacts > 0:
				hint = "Déjà identifié"
				return false
	var candidate = false
	for e in g.enemies:
		if not e.alive or e.site != site:
			continue
		if kind == "S" and e.rank != 0:
			continue
		if kind == "P" and (e.rank == 0 or e.mode != g.patrol.ROUTINE or e.body.pace < .5):
			continue
		if kind == "D" and e.task != g.patrol.CHECK:
			continue
		candidate = true
		if aim(g, e.body.position + Vector3.UP * 1.24, 80.):
			return true
	if not candidate:
		hint = "Utiliser un galet" if kind == "D" else "Attendre la ronde"
	return false


func tick(g, dt):
	flash = maxf(0., flash - dt)
	shown = maxf(0., shown - dt)
	ready = false
	var click = pending
	pending = false
	if g.state != "play" or not g.scope or g.ads < .99 or exposing or prints.has(g.mission):
		return
	ready = assess(g)
	if not click:
		return
	if not ready:
		g.msg(hint)
		return
	exposing = true
	g.sound("shutter", -8.)
	develop(g, generation, g.mission)


func crop(size):
	var unit = floori(size.y * .10)
	var dims = Vector2i(8, 6) * unit
	return Rect2i((Vector2i(size) - dims) / 2, dims)


func develop(g, token, index):
	await RenderingServer.frame_post_draw
	if token != generation or not is_instance_valid(g):
		return
	exposing = false
	var image = g.get_viewport().get_texture().get_image()
	if not image or image.is_empty():
		g.msg("Image indisponible")
		return
	var photo = image.get_region(crop(image.get_size()))
	photo.resize(SIZE.x, SIZE.y, Image.INTERPOLATE_BILINEAR)
	# Meter the print only, never change exposure in the live view.
	photo.convert(Image.FORMAT_RGB8)
	var meter = photo.duplicate()
	meter.resize(32, 24, Image.INTERPOLATE_BILINEAR)
	meter.convert(Image.FORMAT_L8)
	var sum = 0.
	for pixel in meter.get_data():
		sum += pixel
	photo.adjust_bcs(clampf(102. * 32. * 24. / maxf(1., sum), .93, 2.15), 1.08, 0.)
	photo.convert(Image.FORMAT_L8)
	prints[index] = ImageTexture.create_from_image(photo)
	flash = .26
	shown = 2.6
	failed = false
	if durable:
		var bytes = photo.save_jpg_to_buffer(.92)
		var file = FileAccess.open(path(index), FileAccess.WRITE)
		if not file or bytes.is_empty() or not file.store_buffer(bytes):
			failed = true
		else:
			file.flush()
			failed = file.get_error() != OK
	if failed:
		unsaved[index] = true
	g.hud.queue_redraw()
