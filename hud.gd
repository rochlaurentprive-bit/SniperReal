extends Node2D
const Campaign = preload("res://campaign.gd")
const bold = preload("res://art/OpenSans-CondBold.ttf")
const plain = preload("res://art/OpenSans-Regular.ttf")
const WHITE = Color("f7f3e7")
const GOLD = Color("efc17d")
const INK = Color("121819")
const PANEL = Color("0c1419df")
var g
var w = 1280.
var h = 720.
var c
var buttons = {}
var grain
var gradient


func _ready():
	grain = ColorRect.new()
	grain.material = ShaderMaterial.new()
	grain.material.shader = preload("res://eyepiece.gdshader")
	grain.material.set_shader_parameter("wear", preload("res://art/weapon/patina.res"))
	grain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grain.z_index = -1
	add_child(grain)
	var grad = Gradient.new()
	grad.colors = PackedColorArray([Color("081114fc"), Color("081114df"), Color("08111400")])
	grad.offsets = PackedFloat32Array([0, .52, 1])
	gradient = GradientTexture1D.new()
	gradient.gradient = grad


func label(txt, x, y, size = 23, col = WHITE, align = 0, font = bold):
	var p = Vector2(x, y)
	if align:
		p.x -= font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * align * .5
	draw_string(
		font,
		p + Vector2(1, 2),
		txt,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		size,
		Color(0, 0, 0, .38 * col.a)
	)
	draw_string(font, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


func line(a, b, col = WHITE, t = 1.):
	draw_line(a, b, col, t, true)


func ring(p, r, col, t = 1.):
	draw_arc(p, r, 0, TAU, 104, col, t, true)


func button(k, txt, x, y, width = 80, height = 56, active = false):
	var rect = Rect2(x, y, width, height)
	draw_rect(rect, GOLD if active else Color("152125d0"))
	if not active:
		draw_rect(rect, Color("c4d2d159"), false, 1)
	label(txt, x + width / 2, y + height / 2 + 8, 23, INK if active else WHITE, 1)
	buttons[k] = rect


func at_point(p):
	for k in buttons:
		if buttons[k].has_point(p):
			return k
	return ""


func tap(p):
	var key = at_point(p)
	if key == "":
		return false
	g.action(key)
	return true


func _draw():
	w = get_viewport_rect().size.x
	h = get_viewport_rect().size.y
	c = Vector2(w, h) * .5
	grain.size = Vector2(w, h)
	grain.material.set_shader_parameter("hurt", maxf(0, g.pain * 1.6))
	grain.material.set_shader_parameter("aperture", 0.)
	grain.material.set_shader_parameter("approach", 0.)
	grain.material.set_shader_parameter("aspect", w / h)
	if g.album.exposing:
		var box = Rect2(g.album.crop(Vector2(w, h)))
		draw_rect(Rect2(0, 0, w, box.position.y), INK)
		draw_rect(Rect2(0, box.end.y, w, h - box.end.y), INK)
		draw_rect(Rect2(0, 0, box.position.x, h), INK)
		draw_rect(Rect2(box.end.x, 0, w - box.end.x, h), INK)
		return
	buttons.clear()
	if g.chart.active:
		g.chart.draw(self)
		return
	if g.mail.room:
		g.mail.draw(self)
		return
	if g.ending.active:
		flypast()
		return
	if g.album.page >= 0:
		album_view()
		return
	if g.controls.editing:
		controls_panel()
		return
	match g.state:
		"menu":
			menu()
		"intro":
			intro()
		"play":
			play()
		_:
			overlay()


func menu():
	draw_texture_rect(gradient, Rect2(0, 0, 845, h), false)
	var x = 69
	draw_texture_rect(preload("res://art/insigne.svg"), Rect2(x, 46, 46, 46), false)
	label("C A M P A G N E     /     1 9 4 4  —  1 9 4 5", x + 62, 76, 17, GOLD)
	label("LIGNE DE BRUME", x - 3, 181, 86)
	line(Vector2(x, 210), Vector2(x + 484, 210), Color("ffffff55"))
	label("FRONT   %02d   /   05" % [g.zone + 1], x, 251, 19, GOLD)
	label(Campaign.REGIONS[g.zone].to_upper(), x, 304, 47)
	button("west", "‹", x + 358, 248, 58, 58)
	button("east", "›", x + 426, 248, 58, 58)
	label("%02d   /   %s" % [g.mission + 1, Campaign.NAMES[g.mission]], x, 365, 31)
	var desc = Campaign.BRIEF[g.mission]
	draw_multiline_string(
		plain, Vector2(x, 403), desc, HORIZONTAL_ALIGNMENT_LEFT, 493, 20, 3, Color("e1e4e0")
	)
	if g.record.has_agent(g.mission) or g.record.support(g.zone):
		var note = "GALET +1" if g.record.support(g.zone) else "À RACCOMPAGNER"
		label(
			(
				"LIAISON   /   "
				+ g.courier.NAMES[g.zone].to_upper()
				+ "   •   "
				+ note
				+ "    %d / 5" % g.record.escorted.size()
			),
			x,
			480,
			17,
			g.courier.MINT
		)
	for j in 5:
		var col = (
			GOLD
			if j == g.mission % 5
			else (Color("89bfa8") if g.zone * 5 + j in g.cleared else Color("ffffff50"))
		)
		draw_rect(Rect2(x + j * 98, 496, 89, 4), col)
	button("prev", "‹", x, 534, 68, 67)
	button("next", "›", x + 80, 534, 68, 67)
	button("accept", "DÉPLOYER     →", x + 161, 534, 323, 67, true)
	label(
		(
			"Touchez les flèches pour changer de mission ou de front."
			if g.touch
			else "←  →    Mission      /      ↑  ↓    Front      /      A    Déployer"
		),
		x,
		h - 52,
		18,
		Color("dbdfdd")
	)
	button("music", "MUSIQUE   " + ("OUI" if g.music_on else "NON"), w - 224, 45, 165, 48)
	button("eco", "ÉCO   " + ("OUI" if g.economy else "NON"), w - 224, 104, 165, 48)
	button("sens", "VISÉE   %d %%" % roundi(100 * g.sensitivity), w - 224, 163, 165, 48)
	var flight = g.dispatch
	var px = w - 544
	var hint = "" if g.touch else ("R3   " if g.pad >= 0 else "F   ")
	if flight.allowed(g, g.mission):
		button(
			"passage",
			hint + ("DÉPART BIS" if flight.selected == g.mission else "DÉPART INITIAL"),
			px,
			222,
			272,
			56,
			flight.selected == g.mission
		)
	else:
		draw_rect(Rect2(px, 222, 272, 56), PANEL)
		label(
			"PASSAGE   •   PIGEON %02d" % (flight.previous(g.mission) + 1),
			px + 136,
			257,
			19,
			WHITE,
			1
		)
	if not g.record.letters.is_empty():
		var key = "" if g.touch else ("L3   " if g.pad >= 0 else "R   ")
		var state = "REÇU" if g.mission in g.record.letters else "À FAIRE"
		button(
			"letters",
			key + "DÉPÊCHES   %02d / 25    •    " % g.record.letters.size() + state,
			w - 435,
			h - 436,
			376,
			43
		)
	else:
		draw_rect(Rect2(w - 435, h - 433, 376, 36), PANEL)
		flight.icon(self, Vector2(w - 413, h - 415))
		label("PIGEON À LIBÉRER    •    00 / 25", w - 389, h - 409, 17, flight.INK)
	button("controls", "COMMANDES" if g.touch else "X   COMMANDES", w - 256, 222, 197, 56)
	button(
		"album",
		("ALBUM" if g.touch else "P / SELECT    ALBUM") + "     %02d / 25" % g.album.prints.size(),
		w - 435,
		h - 390,
		376,
		55
	)
	record_panel(w - 435, h - 312, false)
	var earned = g.mission in g.record.surveys
	label(
		"RELEVÉ AÉRIEN" + ("   •   VALIDÉ" if earned else "   •   À FAIRE"),
		w - 413,
		h - 94,
		18,
		GOLD if earned else WHITE
	)
	label("%02d   /   25" % g.record.surveys.size(), w - 84, h - 94, 18, GOLD, 2)
	label("%02d   /   25    MISSIONS RÉUSSIES" % g.cleared.size(), w - 60, h - 53, 21, WHITE, 2)


func ribbon(p, earned):
	var color = GOLD if earned else Color("899394")
	draw_colored_polygon(
		PackedVector2Array(
			[
				p + Vector2(-7, -10),
				p + Vector2(7, -10),
				p + Vector2(7, 2),
				p + Vector2(0, 7),
				p + Vector2(-7, 2)
			]
		),
		Color("8d4636") if earned else Color("3d4c50")
	)
	line(p + Vector2(0, -10), p + Vector2(0, 4), color, 2)
	draw_circle(p + Vector2.DOWN * 6, 6, color)
	draw_circle(p + Vector2.DOWN * 6, 4, INK)
	if earned:
		draw_circle(p + Vector2.DOWN * 6, 2.8, color)


func record_panel(x, y, live):
	var index = g.mission
	var book = g.record
	var flags = book.awards.get(index, 0)
	if live:
		flags = book.flags(index, g.elapsed, g.shots, g.patrol.contacts)
	var heading = "OBJECTIFS FACULTATIFS" if live else "DISTINCTIONS"
	draw_rect(Rect2(x, y, 376, 190), Color("0e171cea"))
	draw_rect(Rect2(x, y, 376, 3), GOLD)
	label(heading, x + 22, y + 34, 18, GOLD)
	if not live:
		label("%02d   /   50" % book.count(), x + 351, y + 34, 18, GOLD, 2)
	for n in 2:
		var py = y + 65 + 36 * n
		var earned = flags & (1 << n)
		ribbon(Vector2(x + 30, py), earned)
		label(
			"Aucune blessure" if not n else book.description(index),
			x + 55,
			py + 7,
			21,
			WHITE if earned or not live else Color("9da8a8")
		)
	line(Vector2(x + 22, y + 129), Vector2(x + 352, y + 129), Color("ffffff33"))
	label("MEILLEUR TEMPS", x + 22, y + 164, 17, Color("c1cdcc"))
	label(
		book.duration(book.best[index]) if book.best.has(index) else "—",
		x + 351,
		y + 166,
		24,
		WHITE,
		2
	)


func victory():
	var left = c.x - 572.
	var y = c.y - 360.
	var next = g.record.next_open(g.mission, g.cleared)
	var finale = g.cleared.size() == 25
	var rec = g.record
	var accent = Color("abbab9")
	var region = int(next / 5)
	draw_rect(Rect2(0, 0, w, h), Color("071014c3"))
	draw_rect(Rect2(left - 18, y + 56, 1180, 608), Color("0a1317de"))
	draw_rect(Rect2(left - 18, y + 56, 1180, 3), GOLD)
	var x = left + 26.
	label(
		(
			"R A P P O R T     /     %02d     •     %s"
			% [g.mission + 1, Campaign.REGIONS[g.zone].to_upper()]
		),
		x,
		y + 112,
		20,
		GOLD
	)
	label("CAMPAGNE TERMINÉE" if finale else "MISSION RÉUSSIE", x, y + 187, 61)
	label(Campaign.NAMES[g.mission], x, y + 235, 29, WHITE, 0, plain)
	for j in 3:
		var px = x + j * 174
		label(
			[rec.duration(g.elapsed), "%02d" % g.shots, "%02d" % g.patrol.contacts][j],
			px,
			y + 322,
			42
		)
		label(["DURÉE", "TIRS", "DÉTECTIONS"][j], px, y + 351, 17, accent)
	for j in 2:
		var won = rec.last & (1 << j)
		ribbon(Vector2(x + 10, y + 405 + j * 41), won)
		label(
			"Aucune blessure" if j == 0 else rec.description(g.mission),
			x + 36,
			y + 412 + j * 41,
			21,
			GOLD if won else accent
		)
	label(
		(
			("NOUVEAU RECORD     " if rec.new_best else "MEILLEUR TEMPS     ")
			+ rec.duration(rec.best[g.mission])
		),
		x,
		y + 511,
		20,
		WHITE
	)
	var right = left + 625.
	line(Vector2(right - 42, y + 93), Vector2(right - 42, y + 613), Color("344348"))
	label("ÉTAT DE LA CAMPAGNE", right, y + 112, 19, GOLD)
	for j in 25:
		var px = right + j * 18 + floori(j / 5) * 9
		var mark = (
			GOLD if j == g.mission else (Color("9ebeb1") if j in g.cleared else Color("35434a"))
		)
		draw_rect(Rect2(px, y + 142, 14, 23), mark)
	label(
		(
			"%02d / 25  MISSIONS      %02d / 50  DISTINCTIONS      %02d / 25  PHOTOS"
			% [g.cleared.size(), rec.count(), g.album.prints.size()]
		),
		right,
		y + 205,
		18,
		WHITE
	)
	label(
		g.recon.status() + "     •     %02d / 25 VALIDÉS" % rec.surveys.size(),
		right,
		y + 237,
		18,
		GOLD if g.recon.complete() else accent
	)
	if rec.has_agent(g.mission):
		var report = (
			"AGENT RACCOMPAGNÉ   •   GALET +1" if g.courier.solved else "AGENT RESTÉ SUR PLACE"
		)
		label(report + "    •    %d / 5" % rec.escorted.size(), right, y + 264, 17, g.courier.MINT)
	if finale:
		label("FIN DES OPÉRATIONS", right, y + 298, 24, GOLD)
		draw_multiline_string(
			plain,
			Vector2(right, y + 348),
			"Les cinq fronts ont livré leurs secrets. Les missions restent accessibles pour compléter vos relevés, vos distinctions et votre album.",
			HORIZONTAL_ALIGNMENT_LEFT,
			473,
			23,
			5,
			WHITE
		)
	else:
		label(
			"PROCHAINE MISSION     /     %02d" % (next + 1),
			right,
			y + (294 if rec.has_agent(g.mission) else 277),
			18,
			GOLD
		)
		label(Campaign.NAMES[next], right, y + 329, 36, WHITE)
		label(
			Campaign.REGIONS[region].to_upper() + "     /     " + Campaign.DATES[region],
			right,
			y + 364,
			19,
			accent
		)
		draw_multiline_string(
			plain,
			Vector2(right, y + 407),
			Campaign.BRIEF[next],
			HORIZONTAL_ALIGNMENT_LEFT,
			472,
			20,
			5,
			WHITE
		)
	if g.dispatch.sent:
		label(
			"MESSAGE REÇU   •   PASSAGE %02d OUVERT" % (g.dispatch.following(g.mission) + 1),
			x,
			y + 277,
			18,
			g.dispatch.INK
		)
	else:
		label("PIGEONS VOYAGEURS   •   %02d / 25" % rec.letters.size(), x, y + 277, 18, accent)
	if not finale and g.dispatch.allowed(g, next):
		var key = "" if g.touch else ("R3   " if g.pad >= 0 else "F   ")
		button("passage", key + "DÉPLOYER PAR LE PASSAGE", right, y + 493, 483, 54)
	if g.write_failed:
		label("ÉCHEC DE LA SAUVEGARDE", x, y + 550, 18, Color("ff9777"))
	button("rewatch", "REVOIR" if g.touch else "Y / R    REVOIR", x + 345, y + 79, 165, 51)
	button(
		"restart" if finale else "menu", "REJOUER" if finale else "CAMPAGNE", x, y + 564, 229, 64
	)
	button("album", "ALBUM" if g.touch else "SELECT    ALBUM", x + 244, y + 564, 235, 64)
	button(
		"accept",
		"RETOUR À LA CAMPAGNE" if finale else "DÉPLOYER     →",
		right,
		y + 564,
		483,
		64,
		true
	)


func intro():
	var t = g.phase
	var open = 1. - smoothstep(g.Cinema.DURATION - .88, g.Cinema.DURATION, t)
	var bar = roundf(h * .118 * open)
	for y in [0, h - bar]:
		draw_rect(Rect2(0, y, w, bar), Color.BLACK)
	var finish = 1. - smoothstep(g.Cinema.DURATION - .98, g.Cinema.DURATION - .76, t)
	var alpha = (
		smoothstep(.14, .72, t) * (1. - smoothstep(g.Cinema.REVEAL - .6, g.Cinema.REVEAL - .11, t))
	)
	if alpha > 0.:
		var x = 66. - 14. * (1. - alpha)
		var region = Campaign.REGIONS[g.zone].to_upper() + "     /     " + Campaign.DATES[g.zone]
		draw_texture_rect(gradient, Rect2(0, h - 255, 715, 166), false, Color(1, 1, 1, alpha * .4))
		line(Vector2(x, h - 206), Vector2(x + 55 * alpha, h - 206), Color(GOLD, alpha), 3.)
		label(region, x + 74, h - 199, 22, Color(GOLD, alpha))
		label(Campaign.NAMES[g.mission].to_upper(), x - 2, h - 125, 61, Color(WHITE, alpha))
	var cue = smoothstep(g.Cinema.REVEAL, g.Cinema.REVEAL + .38, t) * finish
	if cue > 0.:
		label(Campaign.ORDERS[g.goal()], c.x, h - 33, 26, Color(WHITE, cue), 1, plain)
	label("OPÉRATION   %02d" % (g.mission + 1), 66, 50, 18, Color(GOLD, finish))
	if not g.trailer:
		label("PASSER     ›", w - 62, h - 34, 19, Color(WHITE, finish), 2)
	var blackout = 1. - smoothstep(0., .33, t)
	for cut in [g.Cinema.REVEAL, g.Cinema.RETURN]:
		blackout = maxf(blackout, 1. - smoothstep(.022, .21, absf(t - cut)))
	if blackout > 0.:
		draw_rect(Rect2(0, 0, w, h), Color(0, 0, 0, blackout))
	buttons["accept"] = Rect2(0, 0, w, h)


func scope_view():
	var settle = smoothstep(.74, 1., g.ads)
	var aperture = lerpf(.315, .46, settle)
	var radius = h * aperture
	var held = g.steady and g.breath > 0.
	var eye = Vector2(sin(g.clock * 1.9), cos(g.clock * 2.5)) * (.002 if held else .009)
	eye += g.gun.offset * 2.2 + Vector2(.046, .062) * g.kick
	eye += Vector2(-.041, .06) * (1. - settle)
	var sun = g.cam.global_basis.inverse() * g.world.sun.global_basis.z
	var axis = Vector2(sun.x, -sun.y) + Vector2(-.1, -.38)
	var tint = g.world.sun.light_color
	grain.material.set_shader_parameter("aperture", aperture)
	grain.material.set_shader_parameter("approach", 1. - settle)
	grain.material.set_shader_parameter("eye", eye.limit_length(.1))
	grain.material.set_shader_parameter("simple", g.economy)
	grain.material.set_shader_parameter("light_axis", axis.normalized())
	grain.material.set_shader_parameter("daylight", Vector3(tint.r, tint.g, tint.b))
	var ticks = PackedVector2Array()
	for a in [Vector2.RIGHT, Vector2.DOWN]:
		line(c - a * radius, c + a * radius, Color.BLACK, 1.35)
		for s in [-1, 1]:
			if a == Vector2.RIGHT or s > 0:
				line(c + s * a * 122, c + s * a * radius, Color.BLACK, 5)
			for i in range(1, 6):
				var mid = c + a * i * 19 * s
				var offset = a.orthogonal() * (7 if i % 2 else 4)
				ticks.append(mid - offset)
				ticks.append(mid + offset)
	draw_multiline(ticks, Color.BLACK, 1.5, true)
	draw_circle(c, 2, Color("ba4524"))
	g.controls.magnifier.draw(self, radius, settle)
	label(g.controls.magnifier.caption(g.zoom), c.x - 85, c.y + radius - 63, 20, WHITE)
	label(
		"OBJ.  %d m" % int(g.cam.position.distance_to(g.target())),
		c.x + 21,
		c.y + radius - 63,
		18,
		WHITE
	)
	draw_rect(Rect2(c.x - 75, c.y + radius - 41, 150, 3), Color("212728"))
	var heart = g.audio.ear
	var tint_breath = WHITE
	if held or g.breath < .25:
		tint_breath = GOLD if g.breath > .25 else Color("f58661")
		var base = c + Vector2(-75., radius - 39.5)
		var head = base + Vector2(150 * g.breath, 0.)
		draw_circle(head, 3. + heart.pulse * 5., Color(tint_breath, .38), true, -1., true)
		draw_circle(head, 2.5 + heart.pulse * 1.7, tint_breath, true, -1., true)
		var caption = (
			"RELÂCHER" if g.breath <= 0. and g.steady else ("SOUFFLE" if held else "REPRISE")
		)
		label(caption, c.x - 77., c.y + radius - 18., 15, tint_breath)
		if held:
			label("%d BPM" % roundi(heart.rate), c.x + 19., c.y + radius - 18., 15, tint_breath)
	draw_rect(Rect2(c.x - 75, c.y + radius - 41, 150 * g.breath, 3), tint_breath)
	if g.controls.option(8) < 1.:
		g.controls.trigger.draw(self)
	if g.scan > 0:
		draw_arc(c, 62, -PI * .5, TAU * g.scan / 1.3 - PI * .5, 80, GOLD, 4, true)


func play():
	if g.ads >= .74:
		scope_view()
	else:
		grain.material.set_shader_parameter("approach", smoothstep(.52, .74, g.ads))
		for i in 4:
			var a = Vector2.RIGHT.rotated(i * PI * .5)
			line(
				c + a * 6,
				c + a * 15,
				Color(
					WHITE,
					(
						(1. - smoothstep(.52, .71, g.ads))
						* (1. - smoothstep(.24, .64, g.gun.compass.progress))
					)
				),
				1.5
			)
		var instrument = g.gun.compass
		if instrument.progress > .87:
			var goal = "REPÈRE" if instrument.personal else "OBJECTIF"
			draw_rect(Rect2(c.x - 181, h - 113, 362, 42), PANEL)
			label(
				"CAP  %03d°" % (roundi(rad_to_deg(instrument.heading)) % 360),
				c.x - 163,
				h - 85,
				20,
				WHITE
			)
			label(
				(
					"%s  %03d°   •   %d m"
					% [
						goal,
						roundi(rad_to_deg(instrument.bearing)) % 360,
						roundi(instrument.distance)
					]
				),
				c.x + 164,
				h - 85,
				20,
				GOLD,
				2
			)
		var heading = wrapf(-rad_to_deg(g.yaw), 0, 360)
		var marks = PackedVector2Array()
		var tints = PackedColorArray()
		for i in range(-10, 11):
			var x = c.x + i * 23 - fmod(heading, 5.) * 4.6
			var deg = posmod(int(heading / 5.) * 5 + i * 5, 360)
			marks.append(Vector2(x, 25))
			marks.append(Vector2(x, 35 if deg % 15 == 0 else 30))
			tints.append(Color(1, 1, 1, 1. - abs(i) / 12.))
			if deg % 45 == 0:
				label(
					["N", "NE", "E", "SE", "S", "SO", "O", "NO"][int(deg / 45)], x, 59, 18, WHITE, 1
				)
		draw_multiline_colors(marks, tints, 1.6, true)
		draw_colored_polygon(
			PackedVector2Array([Vector2(c.x - 5, 17), Vector2(c.x + 5, 17), Vector2(c.x, 23)]), GOLD
		)
	if g.hit > 0:
		for j in 4:
			var v = Vector2.ONE.rotated(j * PI / 2)
			line(c + v * 6, c + v * 14, WHITE, 3)
	if g.kick > .84:
		draw_rect(Rect2(0, 0, w, h), Color(1, .77, .42, .18))
	draw_rect(Rect2(24, 28, 318, 86), Color("10171965"))
	draw_rect(Rect2(38, 40, 4, 58), GOLD)
	label(
		"MISSION   %02d      /      %02d • %02d" % [g.mission + 1, g.stage + 1, g.route.size()],
		55,
		58,
		17,
		GOLD
	)
	label(Campaign.ORDERS[g.goal()], 55, 91, 24)
	buttons["map"] = Rect2(24, 28, 318, 86)
	label("M   CARTE" if not g.touch and g.pad < 0 else "CARTE", 328, 58, 17, WHITE, 2)
	if not g.touch and g.pad >= 0:
		var tip = Vector2(273, 45)
		line(tip, tip + Vector2(0, 12), WHITE, 2.)
		for side in [-1, 1]:
			line(tip, tip + Vector2(side * 5, 5), WHITE, 2.)
	if g.goal() in ["H", "X", "A"]:
		var note = (
			"Rester proche   •   3,4 s" if g.goal() == "H" else "Éviter la détection   •   4 s"
		)
		var fill = g.hold_time / g.objective_time()
		if g.goal() == "A":
			fill = clampf(g.delivery.clock / g.delivery.LAND, 0., 1.)
			note = "En approche" if not g.delivery.landed else "Au sol   •   Approchez du colis"
		draw_rect(Rect2(24, 114, 318, 43), Color("0c151abd"))
		label(note, 55, 141, 18, GOLD)
		draw_rect(Rect2(24, 154, 318 * fill, 3), GOLD)
	if g.barrage.covered > 0.:
		var x = w - 359.
		var mix = g.barrage.covered / g.barrage.WINDOW
		var cyan = Color("9be2d3")
		draw_rect(Rect2(x, 33, 213, 46), PANEL)
		for j in 9:
			var height = (4. + absf(sin(g.elapsed * 14. + j * 1.34)) * 17.) * (.48 + .52 * mix)
			line(
				Vector2(x + 15 + j * 4, 54 - height * .5),
				Vector2(x + 15 + j * 4, 54 + height * .5),
				cyan,
				2.
			)
		label("TIR ASSOURDI", x + 64, 61, 20, cyan)
		draw_rect(Rect2(x, 76, 213 * mix, 3), cyan)
	awareness()
	g.lure.draw(self)
	g.courier.draw(self)
	if g.courier.at_exit:
		label(
			"Attendez votre agent ou choisissez HALTE pour partir seul",
			c.x,
			h - 127,
			20,
			g.courier.MINT,
			1
		)
	elif g.ttl > 0 and g.lure.owner == -1:
		label(g.notify, c.x, h - 127, 23, GOLD, 1)
	label("%02d" % g.mag, w - 145, h - 49, 42, WHITE, 2)
	label("/    %02d" % g.reserve, w - 132, h - 51, 25, GOLD)
	if g.reload_time > 0. or g.reload_pending:
		feed_meter()
	else:
		label("M1903   •   A4", w - 67, h - 96, 17, WHITE, 2)
	draw_rect(Rect2(64, h - 64, 153, 6), Color("101819bb"))
	draw_rect(Rect2(64, h - 64, 1.53 * g.hp, 6), WHITE)
	var reeds = g.world.reeds
	if reeds.inside:
		var text = "SE BAISSER" if not g.crouch else "NE PLUS BOUGER"
		if reeds.exposed > 0.:
			text = "TIR RÉCENT"
		elif g.patrol.status == g.patrol.CONTACT:
			text = "À DÉCOUVERT"
		elif g.controls.lean.active() and g.crouch:
			text = "SE RECENTRER"
		elif reeds.concealed and reeds.seen:
			text = "EN VUE"
		elif reeds.concealed:
			text = "DISSIMULÉ"
		var ink = Color("a5ebce") if reeds.concealed and not reeds.seen else GOLD
		draw_rect(Rect2(55, h - 122, 217, 52), PANEL)
		for j in range(-2, 3):
			var foot = Vector2(81 + j * 2, h - 82)
			line(foot, foot + Vector2(j * 6, -26 + abs(j) * 5), ink, 2.)
		label(text, 104, h - 88, 16, ink)
		draw_rect(Rect2(55, h - 73, 217 * reeds.rest / reeds.STILL, 3), ink)
	else:
		label("ACCROUPI" if g.crouch else "VITALITÉ", 64, h - 79, 16)
	if g.touch:
		mobile()
	elif g.controls.lean.active() or (g.pad >= 0 and g.tips and g.elapsed < 9.):
		lean_meter()
	if not g.touch and not g.replay and g.tips and g.elapsed < 9 and not g.scope:
		label(
			(
				"LT  Viser      RT  Tirer      X  Recharger / Boussole      B  S’accroupir      Y  Zoom      LB  Souffle      RB  Galet"
				if g.pad >= 0
				else "Clic droit  Viser      Clic gauche  Tirer      R  Recharger / Boussole      C  S’accroupir      F  Zoom      Maj  Souffle      G  Galet"
			),
			c.x,
			h - 52,
			18,
			WHITE,
			1
		)

	if g.ads < .74 and g.gun.compass.progress < .62:
		objective()
		g.chart.ribbon(self)
	g.dispatch.draw(self)
	g.recon.strip(self)
	photo_overlay()


func joystick_position():
	if g.left_id >= 0:
		return g.origin
	return Vector2(w - 154 if g.controls.option(4) else 154, h - 215)


# Expand occupied rectangles by the extent of the diamond, distance and
# direction pointer. Use this frame's real hitboxes, including handedness.
func marker_exclusions():
	var occupied = [Rect2(24, 28, 318, 129), Rect2(c.x - 88, 72, 176, 46)]
	if g.touch:
		var r = 75. * g.controls.option(5) + 6.
		occupied.append(Rect2(joystick_position() - Vector2.ONE * r, Vector2.ONE * r * 2.))
		for key in buttons:
			var box = buttons[key]
			if key != "back":
				box = box.grow_individual(7., 0., 7., 22.)
			occupied.append(box)
	for i in occupied.size():
		occupied[i] = occupied[i].grow_individual(39., 26., 39., 46.)
	return occupied


func free_marker(point, occupied):
	for rect in occupied:
		if rect.has_point(point):
			return false
	return true


func safe_marker(point, occupied):
	var low = Vector2(95., 125.)
	var high = Vector2(w - 95., h - 165.)
	var desired = point.clamp(low, high)
	if free_marker(desired, occupied):
		return desired
	# Search the nearest free edge along each axis, including adjacent
	# controls. Keep the central sight clear if all four routes are busy.
	var best = Vector2(c.x, c.y - 82.)
	var score = INF
	for rect in occupied:
		for candidate in [
			Vector2(rect.position.x - 1., desired.y),
			Vector2(rect.end.x + 1., desired.y),
			Vector2(desired.x, rect.position.y - 1.),
			Vector2(desired.x, rect.end.y + 1.)
		]:
			var d = candidate.distance_squared_to(desired)
			if (
				d < score
				and candidate == candidate.clamp(low, high)
				and free_marker(candidate, occupied)
			):
				best = candidate
				score = d
	return best


func objective():
	var pt = g.target()
	var point = g.cam.unproject_position(pt)
	if g.cam.is_position_behind(pt):
		point = Vector2(w + 100 if (pt - g.cam.position).dot(g.cam.basis.x) > 0 else -100, c.y)
	var offset = Vector2(-102, 0) if g.goal() == "A" else Vector2(0, 42)
	var desired = point - offset
	var marker = safe_marker(desired, marker_exclusions())
	if marker.distance_to(desired) > 12.:
		var dir = marker.direction_to(desired)
		var side = dir.orthogonal() * 4.
		var tail = marker + dir * 14.
		draw_colored_polygon(PackedVector2Array([tail + dir * 8., tail - side, tail + side]), GOLD)
	for j in 4:
		line(
			marker + Vector2.RIGHT.rotated(j * PI / 2) * 10,
			marker + Vector2.DOWN.rotated(j * PI / 2) * 10,
			GOLD,
			2
		)
	label("%d m" % int(pt.distance_to(g.cam.position)), marker.x, marker.y - 24, 19, GOLD, 1)


func awareness():
	var watch = g.patrol
	if watch.status == watch.ROUTINE:
		return
	var urgent = watch.status == watch.CONTACT
	var title = "REPÉRÉ" if urgent else ("RECHERCHE" if watch.status == watch.SEARCH else "SOUPÇON")
	if watch.scattering:
		title = "DISPERSION"
	elif watch.sweeping:
		title = "RATISSAGE"
	elif watch.discovery:
		title = "GARDE À TERRE"
	elif watch.diverted:
		title = "DIVERSION"
	var tint = Color("ff9167") if urgent else GOLD
	var y = 139 if g.ads >= .74 else 83
	draw_rect(Rect2(c.x - 86, y - 9, 172, 42), PANEL)
	label(title, c.x, y + 15, 19, tint, 1)
	draw_rect(Rect2(c.x - 75, y + 23, 150, 3), Color("4c4a42"))
	var span = 75. * clampf(watch.level, 0., 1.)
	draw_rect(Rect2(c.x - span, y + 23, span * 2., 3), tint)
	if watch.sweeping:
		for i in [-1., 1.]:
			var off = 79. + 8. * sin(g.elapsed * 5.)
			var mark = Vector2(c.x + off * i, y + 8.)
			line(mark + Vector2(-5. * i, -5.), mark, tint, 2.)
			line(mark + Vector2(-5. * i, 5.), mark, tint, 2.)
	var dir = Vector2.UP.rotated(watch.bearing)
	var p = c + dir * 112.
	var side = dir.orthogonal() * 7.
	draw_colored_polygon(
		PackedVector2Array([p + dir * 8, p - dir * 4 + side, p - dir, p - dir * 4 - side]), tint
	)


func feed_prompt():
	if g.reload_pending:
		return "ANNULER"
	if g.reload_time <= 0.:
		if g.mag == 5 and not g.scope and not g.controls.lean.active():
			return "RANGER" if g.gun.compass.timer > 0. else "BOUSSOLE"
		return "RECHARGER"
	if g.reload_time <= g.Rifle.SHUT:
		return "FERMETURE"
	return "FERMER" if g.current_feed() < g.feed_count else "DERNIÈRE"


func feed_meter():
	var prompt = feed_prompt()
	var can_stop = prompt in ["FERMER", "ANNULER"]
	var text = prompt
	if can_stop:
		if g.touch:
			text = "EN ATTENTE" if g.reload_pending else "RECHARGE"
		else:
			text = ("X" if g.pad >= 0 else "R") + "  ·  " + prompt
	var x = w - 65.
	var y = h - 88.
	draw_rect(Rect2(x - 197, y - 32, 205, 39), Color("0c1419c4"))
	label(text, x, y - 7, 16, GOLD if can_stop else WHITE, 2)
	# Solid brass for seated rounds, an ivory outline for the next one.
	var plan = g.mag + g.feed_count - g.inserted if not g.reload_pending else g.mag
	for i in 5:
		var p = Vector2(x - 185. + 16. * i, y - 7.)
		var full = i < g.mag
		var colour = GOLD if full else (WHITE if i < plan else Color("88969a"))
		if full:
			draw_rect(Rect2(p + Vector2(-4, -11), Vector2(8, 11)), colour)
		else:
			draw_rect(Rect2(p + Vector2(-3, -10), Vector2(6, 9)), colour, false, 1.3)
		line(p + Vector2(-3, -11), p + Vector2(0, -17), colour, 1.6)
		line(p + Vector2(3, -11), p + Vector2(0, -17), colour, 1.6)
		line(p + Vector2(-4, 2), p + Vector2(4, 2), colour, 1.6)
	if g.reload_time > 0.:
		draw_rect(Rect2(x - 197, y + 5, 205 * (1. - g.reload_time / g.reload_total), 2), GOLD)


func mobile():
	var scale_ = g.controls.option(5)
	var left = g.controls.option(4)
	var joy = joystick_position()
	var r = 75. * scale_
	draw_circle(joy, r, Color("0b151f50"))
	ring(joy, r, Color("f0e8d081"), 1.6)
	for j in 4:
		var dir = Vector2.UP.rotated(j * PI / 2.)
		line(joy + dir * (r - 7), joy + dir * (r + 4), Color("f0e8d09f"), 2.)
	var thumb = joy + g.walk * r * .71
	draw_circle(thumb, r * .39, Color("0911179c"))
	ring(thumb, r * .39, GOLD if g.left_id >= 0 else Color("eae4cfbb"), 2.)
	draw_circle(thumb, r * .28, Color("f3e5bc69"))
	control_disc("back", Vector2(w - 78, 66), 30., "", false)
	var side = -1. if left else 1.
	var edge = w if left else 0.
	control_disc(
		"fire",
		Vector2(edge + side * (w - 105), h - 244),
		55. * scale_,
		(
			"ANNULÉ"
			if g.controls.trigger.canceled
			else ("RELÂCHER" if g.controls.trigger.fine() else "TIR")
		),
		g.kick > .52
	)
	control_disc("scope", Vector2(edge + side * (w - 251), h - 209), 46. * scale_, "VISÉE", g.scope)
	control_disc(
		"reload",
		Vector2(edge + side * (w - 110), h - 397),
		40. * scale_,
		feed_prompt(),
		g.reload_time > 0. or g.reload_pending
	)
	control_disc(
		"crouch",
		Vector2(edge + side * (w - 376), h - 171),
		39. * scale_,
		"DEBOUT" if g.crouch else "BAS",
		g.crouch
	)
	var aux = Vector2(edge + side * 150, h - 393)
	lean_buttons(left, scale_)
	if g.scope:
		if not g.album.prints.has(g.mission):
			control_disc(
				"photo", Vector2(edge + side * 282, h - 393), 36. * scale_, "PHOTO", g.album.ready
			)
		control_disc("hold", aux, 42. * scale_, "SOUFFLE", g.steady)
		control_disc("zoom", Vector2(edge + side * (w - 251), h - 351), 39. * scale_, "ZOOM", false)
	else:
		control_disc("run", aux, 42. * scale_, "COURIR", g.sprint)
		control_disc(
			"pebble",
			Vector2(edge + side * (w - 251), h - 351),
			36. * scale_,
			"GALET  ×%d" % g.lure.stock,
			g.lure.owner != -1
		)


func control_disc(key, p, r, caption, active):
	var down = key in g.controls.pressed.values()
	var accented = key == "fire" or active or down
	var ink = GOLD if accented else WHITE
	var tint = Color("674d28b5") if accented else Color("1019209c")
	if down or active:
		tint = GOLD
		ink = INK
	if key == "fire" and g.controls.trigger.canceled:
		tint = Color("ff9775")
	draw_circle(p, r, tint)
	ring(p, r, GOLD if accented else Color("f0eddf99"), 2. if accented else 1.4)
	if key == "fire":
		ring(p, r - 6, Color(ink, .52), 1.5)
	if caption != "":
		label(caption, p.x, p.y + r + 21, 16, GOLD if accented else WHITE, 1)
	var extent = maxf(r + 6., 36.)
	buttons[key] = Rect2(p - Vector2.ONE * extent, Vector2.ONE * extent * 2)
	var s = r / 42.
	draw_set_transform(p, 0., Vector2.ONE * s)
	var zero = Vector2.ZERO
	match key:
		"photo":
			draw_rect(Rect2(-21, -13, 42, 28), ink, false, 2.5)
			draw_rect(Rect2(-10, -19, 20, 6), ink)
			ring(zero, 9, ink, 2.5)
			draw_circle(Vector2(15, -7), 2, ink)
		"fire", "scope":
			ring(zero, 16. if key == "scope" else 13., ink, 2.)
			for j in 4:
				var dir = Vector2.RIGHT.rotated(j * PI / 2)
				line(dir * 7., dir * 22., ink, 2.4)
			draw_circle(zero, 3.2 if key == "fire" else 1.6, ink)
		"back":
			for x in [-8, 8]:
				line(Vector2(x, -15), Vector2(x, 15), ink, 5.)
		"reload" when caption in ["BOUSSOLE", "RANGER"]:
			ring(zero, 19., ink, 2.)
			var axis = Vector2.UP.rotated(-.45)
			var across = axis.orthogonal() * 5.
			draw_colored_polygon(PackedVector2Array([axis * 16, across, -across]), ink)
			draw_polyline(PackedVector2Array([across, -axis * 16, -across]), ink, 1.6, true)
		"reload":
			draw_arc(zero, 17., -.72, 4.35, 42, ink, 3., true)
			draw_polyline(
				PackedVector2Array([Vector2(12, -23), Vector2(14, -10), Vector2(1, -12)]),
				ink,
				3.,
				true
			)
			line(Vector2(0, -5), Vector2(0, 8), ink, 4.)
		"pebble":
			for j in 5:
				draw_circle(Vector2(-19. + 9. * j, 7. - 15. * sin(j * PI / 4.)), 2., ink)
			draw_circle(Vector2(18., 9.), 5., ink)
			line(Vector2(10., 18.), Vector2(25., 18.), ink, 2.)
		"zoom":
			label(g.controls.magnifier.caption(g.zoom), 0, 8, 22, ink, 1)
		"hold":
			draw_polyline(
				PackedVector2Array(
					[
						Vector2(-25, 0),
						Vector2(-14, 0),
						Vector2(-8, -12),
						Vector2(-1, 16),
						Vector2(7, -19),
						Vector2(13, 0),
						Vector2(25, 0)
					]
				),
				ink,
				2.7,
				true
			)
		"run", "crouch":
			var run = key == "run"
			draw_circle(Vector2(9, -17), 5.5, ink)
			var hip = Vector2(-5, 3 if run else 7)
			var chest = Vector2(4, -9)
			line(hip, chest, ink, 5.)
			draw_polyline(
				PackedVector2Array(
					[Vector2(-17, -4), Vector2(-7, -12), chest, Vector2(11, -1), Vector2(21, -5)]
				),
				ink,
				3.5,
				true
			)
			draw_polyline(
				PackedVector2Array(
					[
						Vector2(-23, 15 if run else 21),
						Vector2(-12, 14),
						hip,
						Vector2(9, 6),
						Vector2(12, 22)
					]
				),
				ink,
				4.,
				true
			)
	draw_set_transform(Vector2.ZERO)


func stick_meter(p, axis, look):
	var ctrl = g.controls
	draw_circle(p, 54, Color("0a1116"))
	ring(p, 54, Color("556465"), 1.5)
	for dir in [Vector2.RIGHT, Vector2.DOWN]:
		line(p - dir * 52, p + dir * 52, Color("38464b"))
	draw_circle(p, 54 * ctrl.option(2), Color("efc17d40"))
	ring(p, 54 * ctrl.option(2), GOLD, 1.)
	var raw = (
		Vector2(Input.get_joy_axis(g.pad, axis), Input.get_joy_axis(g.pad, axis + 1))
		if g.pad >= 0
		else Vector2.ZERO
	)
	draw_circle(p + raw.limit_length() * 54, 6, WHITE)
	ring(p + ctrl.stick(raw, look) * 54, 10, GOLD, 2.)


func controls_panel():
	var ctrl = g.controls
	draw_rect(Rect2(0, 0, w, h), Color("081116ec"))
	var base = c - Vector2(551, 322)
	var x = base.x
	var y = base.y
	label("L I G N E   D E   B R U M E     /     R É G L A G E S", x, y + 23, 16, GOLD)
	label("COMMANDES", x - 2, y + 84, 53)
	line(Vector2(x, y + 105), Vector2(x + 1102, y + 105), Color("c6ceca65"))
	for i in ctrl.KEYS.size():
		var top = y + 116 + 52 * i
		if i == ctrl.row:
			draw_rect(Rect2(x, top, 608, 52), Color("efc17d19"))
			draw_rect(Rect2(x, top, 3, 52), GOLD)
		label(ctrl.TITLES[i], x + 17, top + 34, 22, WHITE)
		for step in [-1, 1]:
			var left = x + (330 if step < 0 else 550)
			button("opt_%d_%d" % [i, step], "‹" if step < 0 else "›", left, top, 58, 52)
		label(ctrl.title(i), x + 469, top + 34, 23, GOLD, 1)
	var dx = x + 669
	var live = g.pad >= 0 and g.pad in Input.get_connected_joypads()
	label("MANETTE CONNECTÉE" if live else "MANETTE NON CONNECTÉE", dx, y + 156, 23, GOLD)
	for i in 2:
		var mid = dx + 94 + i * 226
		stick_meter(Vector2(mid, y + 250), i * 2, i == 1)
		label("DÉPLACEMENT" if i == 0 else "CAMÉRA", mid, y + 337, 17, WHITE, 1)
		var trigger = Input.get_joy_axis(g.pad, JOY_AXIS_TRIGGER_LEFT + i) if live else 0.
		draw_rect(Rect2(mid - 75, y + 366, 150, 6), Color("586160"))
		draw_rect(Rect2(mid - 75, y + 366, 150 * clampf(trigger, 0., 1.), 6), GOLD)
		label("LT    VISÉE" if i == 0 else "RT    TIR", mid, y + 402, 18, WHITE, 1)
	line(Vector2(dx, y + 430), Vector2(dx + 425, y + 430), Color("c6ceca65"))
	var help = [
		"Règle la vitesse de rotation de la caméra.",
		"Affinez le mouvement à la lunette sans ralentir la vue normale.",
		"Augmentez la zone dorée si la caméra dérive au repos.",
		"Inverse la visée verticale au doigt, à la souris et au stick.",
		"En mode gaucher, déplacez-vous à droite et visez à gauche.",
		"Modifie le diamètre du joystick et des boutons tactiles.",
		"En maintien, glissez depuis Visée pour ajuster le tir. Relâchez pour quitter.",
		"Retour de la manette au tir sur les appareils compatibles.",
		"Fine • RT à mi-course ralentit la visée. Sur écran, glissez depuis Tir. Relâchez pour tirer ou descendez pour annuler."
	]
	draw_multiline_string(
		plain,
		Vector2(dx, y + 472),
		help[ctrl.row],
		HORIZONTAL_ALIGNMENT_LEFT,
		424,
		19,
		4,
		Color("dde2df")
	)
	label(
		"Réglages enregistrés" if not g.write_failed else "Échec de la sauvegarde",
		x,
		y + 625,
		18,
		GOLD
	)
	button("defaults", "PAR DÉFAUT", dx, y + 574, 191, 60)
	button("controls", "RETOUR", dx + 207, y + 574, 218, 60, true)
	label(
		"↑ ↓   Choisir     /     ← →   Modifier     /     B ou Échap   Retour",
		x + 1102,
		y + 73,
		18,
		WHITE,
		2
	)


func flypast():
	var t = g.phase
	var end = g.ending
	var bar = roundf(h * .115)
	for y in [0., h - bar]:
		draw_rect(Rect2(0, y, w, bar), Color.BLACK)
	var last = g.cleared.size() == 25
	label(
		"L I G N E    D E    B R U M E" if last else "R E T O U R    D E    M I S S I O N",
		56,
		bar * .5 + 8.,
		20,
		GOLD
	)
	label(
		"%s     /     %s" % [Campaign.REGIONS[g.zone].to_upper(), Campaign.DATES[g.zone]],
		w - 58,
		bar * .5 + 8.,
		20,
		WHITE,
		2
	)
	var alpha = smoothstep(.25, .9, t)
	var text = end.NEWS[g.mission]
	if end.signal_shot and t < end.CUT:
		text = g.courier.NAMES[g.zone] + " est au point de repli. Le signal est donné."
		alpha *= 1. - smoothstep(end.CUT - .26, end.CUT, t)
	elif end.signal_shot:
		alpha = smoothstep(end.CUT, end.CUT + .32, t)
	if end.postroom and t >= end.CUT:
		var dest = end.postroom.next
		text = "Message reçu   •   Passage %02d   /   %s" % [dest + 1, Campaign.NAMES[dest]]
		alpha = smoothstep(end.CUT + .2, end.CUT + .65, t)
	label(text, 56, h - bar * .5 + 9., 22, Color(WHITE, alpha), 0, plain)
	label("PASSER    ›" if g.touch else "A    PASSER    ›", w - 58, h - bar * .5 + 9., 20, GOLD, 2)
	var fade = maxf(1. - smoothstep(0., .32, t), smoothstep(end.DURATION - .49, end.DURATION, t))
	if fade > 0.:
		draw_rect(Rect2(0, 0, w, h), Color(0, 0, 0, fade))
	buttons["accept"] = Rect2(w - 264, h - bar, 264, bar)


func overlay():
	if g.state == "win":
		victory()
		return
	draw_rect(Rect2(0, 0, w, h), Color("081114cc"))
	label(Campaign.NAMES[g.mission].to_upper(), c.x, 140, 26, GOLD, 1)
	label({"pause": "PAUSE", "lost": "MISSION ÉCHOUÉE"}[g.state], c.x, 238, 72, WHITE, 1)
	label(
		(
			"%d TIRS      /      %d ADVERSAIRES NEUTRALISÉS      /      %02d MIN %02d S"
			% [g.shots, g.downs, int(g.elapsed / 60), int(g.elapsed) % 60]
		),
		c.x,
		292,
		22,
		WHITE,
		1
	)
	if g.state == "pause":
		if w >= 1230:
			record_panel(29, 402, true)
			label(g.recon.status(), 51, 620, 18, GOLD)
		map_view()
		label(
			(
				"Message en route"
				if g.dispatch.sent
				else "Pigeon sur la carte   •   Accroupi face au panier, 1,25 s"
			),
			c.x,
			320,
			17,
			g.dispatch.INK,
			1
		)
		button("album", "ALBUM" if g.touch else "P / SELECT    ALBUM", 29, 42, 225, 56)
		button("controls", "COMMANDES" if g.touch else "RB   COMMANDES", w - 269, 42, 212, 56)
		label(
			(
				"Glissez pour regarder     •     Touchez Visée pour utiliser la lunette"
				if g.touch
				else "LT    Visée     •     RT    Tir     •     LB    Souffle     •     Y    Zoom     •     X    Recharge     •     B    Accroupi     •     L3    Course"
			),
			c.x,
			355,
			19,
			WHITE,
			1
		)
	button(
		"accept",
		{"pause": "REPRENDRE", "lost": "RÉESSAYER"}[g.state],
		c.x - 200,
		402,
		400,
		65,
		true
	)
	button("menu", "CAMPAGNE", c.x - 200, 482, 400, 61)
	if g.state == "pause":
		button("restart", "RECOMMENCER", c.x - 200, 557, 400, 61)


func map_view():
	var base = Vector2(w - 194, h - 169)
	buttons["map"] = Rect2(base - Vector2.ONE * 126, Vector2.ONE * 252)
	draw_rect(Rect2(base - Vector2.ONE * 126, Vector2.ONE * 252), Color("0c191cda"))
	draw_rect(Rect2(base - Vector2.ONE * 126, Vector2.ONE * 252), Color("eee3cb77"), false, 1)
	for j in range(-1, 2):
		for axis in [Vector2.RIGHT, Vector2.DOWN]:
			var p = base + axis * 72 * j
			line(p - axis.orthogonal() * 122, p + axis.orthogonal() * 122, Color("eae7cf33"), 2)
	for b in g.world.blocks:
		var q = b.get_center()
		draw_rect(
			Rect2(base + Vector2(q.x, q.z) * .6 - Vector2.ONE * 1.6, Vector2.ONE * 3.2),
			Color("86918b")
		)
	var player = base + Vector2(g.pos.x, g.pos.z) * .6
	var point = base + Vector2(g.target().x, g.target().z) * .6
	var dir = Vector2.UP.rotated(-g.yaw)
	draw_dashed_line(player, point, Color("f4d49b9f"), 1.3, 4.)
	draw_colored_polygon(
		PackedVector2Array(
			[
				player + dir * 11,
				player - dir * 6 + dir.orthogonal() * 5,
				player - dir * 6 - dir.orthogonal() * 5
			]
		),
		WHITE
	)
	ring(point, 7, GOLD, 2.4)
	draw_circle(point, 2, GOLD)
	label("N", base.x, base.y - 98, 17, WHITE, 1)
	label(
		"OUVRIR LA CARTE" if g.touch else "CARTE    •    HAUT / M",
		base.x,
		base.y + 111,
		18,
		GOLD,
		1
	)


func photo_overlay():
	var roll = g.album
	if roll.shown > 0:
		var x = w - 279.
		var y = 112. + 60. * pow(maxf(0., 1. - roll.shown * 3.), 2.)
		draw_rect(Rect2(x - 8, y - 8, 224, 200), WHITE)
		draw_texture_rect(roll.prints[g.mission], Rect2(x, y, 208, 156), false)
		draw_string(
			bold,
			Vector2(x + 6, y + 181),
			"ÉCHEC SAUVEGARDE" if roll.failed else "CLICHÉ   %02d     /     25" % (g.mission + 1),
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			18,
			INK
		)
		if roll.flash > 0.:
			draw_rect(Rect2(0, 0, w, h), Color(1., .95, .85, roll.flash * 2.4))
	elif g.scope and g.ads >= .99 and not roll.prints.has(g.mission):
		var what = roll.TITLES[roll.FRAMES[g.mission][0]]
		var tint = GOLD if roll.ready else WHITE
		draw_rect(Rect2(24, 169, 272, 73), PANEL)
		draw_rect(Rect2(24, 169, 3, 73), tint)
		label(what.to_upper(), 43, 197, 19, tint)
		var key = "PHOTO" if g.touch else "P / A"
		label(key + "    " + ("Déclencher" if roll.ready else roll.hint), 43, 225, 17, tint)
		if roll.ready:
			for k in 4:
				var a = Vector2.RIGHT.rotated(k * PI / 2.)
				var b = a.orthogonal()
				var corner = roll.point + (a + b) * 63
				line(corner, corner - a * 15, GOLD, 2)
				line(corner, corner - b * 15, GOLD, 2)


func album_view():
	var roll = g.album
	var idx = roll.page
	var front = int(idx / 5)
	var data = roll.FRAMES[idx]
	var done = roll.prints.has(idx)
	var left = c.x - 583.
	var top = c.y - 360.
	var x = left + 644.
	var paper = Color("eee7d4")
	var muted = Color("9aafad")
	draw_rect(Rect2(0, 0, w, h), Color("091115f8"))
	draw_texture_rect(preload("res://art/insigne.svg"), Rect2(left, top + 32, 45, 45), false)
	label("A L B U M    /    R E C O N N A I S S A N C E", left + 62, top + 62, 21, GOLD)
	label("%02d   /   25    CLICHÉS" % roll.prints.size(), left + 602, top + 62, 20, WHITE, 2)
	button("west", "‹", x, top + 26, 56, 55)
	button("east", "›", x + 264, top + 26, 56, 55)
	label(Campaign.REGIONS[front].to_upper(), x + 160, top + 62, 24, WHITE, 1)
	button("back", "RETOUR" if g.touch else "B    RETOUR", x + 350, top + 26, 172, 55, true)
	var frame = Rect2(left + 12, top + 118, 576, 432)
	draw_rect(frame.grow(12.), paper if done else Color("223134"))
	if done:
		draw_texture_rect(roll.prints[idx], frame, false)
	else:
		draw_rect(frame, Color("0d171b"))
		for j in 15:
			for y in [frame.position.y + 12, frame.end.y - 26]:
				draw_rect(Rect2(frame.position.x + 12 + 38 * j, y, 19, 14), Color("263638"))
		ring(frame.get_center(), 76, Color("405353"), 1.5)
		for j in 6:
			var dir = Vector2.UP.rotated(j * TAU / 6)
			line(
				frame.get_center() + dir * 76,
				frame.get_center() + dir.rotated(1.2) * 44,
				Color("405353")
			)
		label("%02d" % (idx + 1), left + 300, top + 350, 44, muted, 1)
		label("CLICHÉ À OBTENIR", left + 300, top + 468, 21, muted, 1)
	label("N° %02d     /     %s" % [idx + 1, Campaign.DATES[front]], x, top + 136, 20, GOLD)
	label(data[1], x, top + 195, 44)
	label(Campaign.NAMES[idx].to_upper(), x, top + 233, 19, muted)
	draw_rect(Rect2(x, top + 259, 522, 1), Color("415356"))
	label(roll.TITLES[data[0]].to_upper(), x, top + 305, 23, GOLD)
	draw_multiline_string(
		plain,
		Vector2(x, top + 347),
		data[2] if done else roll.HINTS[data[0]],
		HORIZONTAL_ALIGNMENT_LEFT,
		505,
		21,
		4,
		WHITE
	)
	draw_rect(Rect2(x, top + 470, 522, 92), Color("1a282b"))
	label(
		(
			("ÉPREUVE EN MÉMOIRE" if roll.unsaved.has(idx) else "ÉPREUVE CLASSÉE")
			if done
			else "PRISE DE VUE"
		),
		x + 20,
		top + 504,
		19,
		GOLD
	)
	label(
		(
			("Photo du terrain    /    " + Campaign.REGIONS[front])
			if done
			else (
				"Lunette    •    PHOTO"
				if g.touch
				else "Lunette    •    P au clavier ou A à la manette"
			)
		),
		x + 20,
		top + 539,
		21,
		WHITE
	)
	button("prev", "‹", left, top + 591, 66, 98)
	button("next", "›", left + 1100, top + 591, 66, 98)
	for j in 5:
		var index = front * 5 + j
		var slot = Rect2(left + 87 + 202 * j, top + 591, 184, 98)
		draw_rect(slot, Color("1a282b"))
		if roll.prints.has(index):
			draw_texture_rect(
				roll.prints[index], Rect2(slot.position + Vector2(4, 4), Vector2(120, 90)), false
			)
		else:
			draw_rect(Rect2(slot.position + Vector2(4, 4), Vector2(120, 90)), Color("101c20"))
			label("—", slot.position.x + 64, top + 648, 24, muted, 1)
		label(
			"%02d" % (index + 1),
			slot.position.x + 154,
			top + 649,
			23,
			GOLD if idx == index else WHITE,
			1
		)
		if index == idx:
			draw_rect(slot.grow(2), GOLD, false, 3)
		buttons["print_%d" % j] = slot


func lean_meter():
	var lean = g.controls.lean
	var p = Vector2(139, h - 166)
	var col = Color("ff9775") if lean.limited else GOLD
	var title = "←   SE PENCHER   →"
	if lean.active():
		title = "←   GAUCHE" if lean.side < 0 else ("DROITE   →" if lean.side > 0 else "RETOUR")
	if lean.limited:
		title = "MOUVEMENT LIMITÉ"
	draw_rect(Rect2(p - Vector2(104, 29), Vector2(208, 61)), PANEL)
	label(title, p.x, p.y, 19, col, 1)
	line(p + Vector2(-80, 16), p + Vector2(80, 16), Color("748183"), 2.)
	line(p + Vector2(0, 10), p + Vector2(0, 22), WHITE, 2.)
	draw_circle(p + Vector2(78. * lean.amount, 16), 5., col)


func lean_buttons(left, scale_):
	var lean = g.controls.lean
	var mid = Vector2(w - 350. if left else 350., h - 219.)
	var size = Vector2(82., 69.) * scale_
	var col = Color("ff9775") if lean.limited else GOLD
	for dir in [-1, 1]:
		var p = mid + Vector2(dir * (size.x * .5 + 4.), 0.)
		var rect = Rect2(p - size * .5, size)
		var picked = dir == lean.side
		var ink = INK if picked else WHITE
		buttons["lean_left" if dir < 0 else "lean_right"] = rect
		draw_rect(rect, col if picked else Color("101920ae"))
		draw_rect(rect, col if picked else Color("eae4cf99"), false, 1.5)
		draw_set_transform(p, 0., Vector2(dir * scale_, scale_))
		line(Vector2(-22, 17), Vector2(-22, -19), ink, 3.)
		line(Vector2(-11, 17), Vector2(1, -2), ink, 5.)
		line(Vector2(-15, 4), Vector2(6, 12), ink, 4.)
		draw_circle(Vector2(5, -11), 6.4, ink)
		line(Vector2(16, -8), Vector2(24, 0), ink, 2.6)
		line(Vector2(24, 0), Vector2(16, 8), ink, 2.6)
		draw_set_transform(Vector2.ZERO)
	var caption = "SE PENCHER"
	if lean.side != 0:
		caption = "SE REDRESSER"
	if lean.limited:
		caption = "MOUVEMENT LIMITÉ"
	label(caption, mid.x, mid.y + size.y * .5 + 22, 16, col if lean.active() else WHITE, 1)
