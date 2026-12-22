extends RefCounted
## A map in metres, north up. Paper and navigation share the same XZ bounds.
const Campaign = preload("res://campaign.gd")
const SEA = Color("80ecdb")
const BLUE = Color("105961")
const RUST = Color("973815")
const SIDE = 600.
const LIMIT = 195.
const VOID = Vector2i(999, 999)
const MOVES = {
	"north": Vector2.UP, "south": Vector2.DOWN, "west": Vector2.LEFT, "east": Vector2.RIGHT
}
const PAD = {
	JOY_BUTTON_A: "place",
	JOY_BUTTON_B: "back",
	JOY_BUTTON_Y: "locate",
	JOY_BUTTON_X: "erase",
	JOY_BUTTON_START: "resume",
	JOY_BUTTON_LEFT_SHOULDER: "minus",
	JOY_BUTTON_RIGHT_SHOULDER: "plus",
	JOY_BUTTON_DPAD_UP: "north",
	JOY_BUTTON_DPAD_DOWN: "south",
	JOY_BUTTON_DPAD_LEFT: "west",
	JOY_BUTTON_DPAD_RIGHT: "east"
}
const KEYS = {
	KEY_ESCAPE: "back",
	KEY_M: "back",
	KEY_ENTER: "place",
	KEY_SPACE: "resume",
	KEY_DELETE: "erase",
	KEY_HOME: "locate",
	KEY_MINUS: "minus",
	KEY_EQUAL: "plus",
	KEY_PLUS: "plus",
	KEY_UP: "north",
	KEY_DOWN: "south",
	KEY_LEFT: "west",
	KEY_RIGHT: "east"
}
var pins = {}
var active = false
var previous = ""
var cursor = Vector2.ZERO
var center = Vector2.ZERO
var ratio = 1.
var drag_id = -1
var fingers = {}
var pinch = 0.
var axis = Vector2.ZERO
var message = ""
var sheet
var region = -1
var grid
var path = PackedVector2Array()
var remaining = 0.
var last = Vector2(999, 999)
var anchor = last


func read(data):
	pins.clear()
	var raw = data.get_value("campagne", "reperes", {})
	if raw is Dictionary:
		for m in 25:
			var p = raw.get(m)
			if p is Vector2i and p.x >= -195 and p.x <= 195 and p.y >= -195 and p.y <= 195:
				pins[m] = p


func write(data):
	data.set_value("campagne", "reperes", pins.duplicate())


func flat(p):
	return Vector2(p.x, p.z)


func deploy(g):
	path.clear()
	last = Vector2(999, 999)
	if region != g.zone:
		sheet = null
		grid = null
		region = g.zone
	if pins.has(g.mission):
		rebuild(g, pins[g.mission])


func open(g):
	previous = g.state
	g.change("pause")
	active = true
	# Opaque map only. Skip the hidden world and restore the viewport on every exit.
	g.get_viewport().disable_3d = true
	if not sheet:
		sheet = load("res://art/charts/%d.jpg" % g.zone)
	ratio = 1.
	center = Vector2.ZERO
	cursor = Vector2(pins.get(g.mission, flat(g.pos)))
	message = ""
	if g.recon.fresh(g) and not pins.has(g.mission):
		var post = flat(g.World.SITES[g.recon.sector])
		cursor = flat(g.pos).lerp(post, .5)
		ratio = 2.
		recenter()
	if pins.has(g.mission):
		rebuild(g, pins[g.mission])


func close(g):
	if active:
		g.get_viewport().disable_3d = false
	active = false
	fingers.clear()
	axis = Vector2.ZERO
	drag_id = -1


func nearest(p):
	var seed = Vector2i(p.round())
	var best = VOID
	var distance = INF
	for r in 13:
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var tile = seed + Vector2i(dx, dy)
				var d = Vector2(tile).distance_squared_to(p)
				if d < distance and grid.is_in_boundsv(tile) and not grid.is_point_solid(tile):
					best = tile
					distance = d
		if distance < (r + .5) * (r + .5):
			break
	return best


# Walk through every grid cell touched by this segment, including both sides
# of a corner. Never shorten a route through a solid diagonal.
func clear_segment(start: Vector2i, end: Vector2i):
	var travel = (end - start).abs()
	var step = (end - start).sign()
	var index = Vector2i.ZERO
	var cell = start
	while cell != end:
		var diff = (2 * index.x + 1) * travel.y - (2 * index.y + 1) * travel.x
		if (
			diff == 0
			and (
				grid.is_point_solid(cell + Vector2i(step.x, 0))
				or grid.is_point_solid(cell + Vector2i(0, step.y))
			)
		):
			return false
		if diff <= 0:
			cell.x += step.x
			index.x += 1
		if diff >= 0:
			cell.y += step.y
			index.y += 1
		if grid.is_point_solid(cell):
			return false
	return true


func rebuild(g, destination):
	if not grid:
		# The extra half-cell covers thin walls between adjacent sample points.
		grid = g.navigation_grid(.85)
		grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	last = flat(g.pos)
	anchor = last
	var source = nearest(last)
	var goal = nearest(Vector2(destination))
	path.clear()
	remaining = 0.
	if source == VOID or goal == VOID:
		return false
	var cells = (
		[source, goal]
		if clear_segment(source, goal) and source != goal
		else grid.get_id_path(source, goal)
	)
	if cells.is_empty():
		return false
	var i = 0
	path.append(Vector2(source))
	while i < cells.size() - 1:
		var j = i + 1
		# Exponentially probe, then refine the first obstructed stretch.
		var step = 2
		while j < cells.size() - 1:
			var next = mini(i + step, cells.size() - 1)
			if not clear_segment(cells[i], cells[next]):
				while next - j > 1:
					var mid = (j + next) >> 1
					if clear_segment(cells[i], cells[mid]):
						j = mid
					else:
						next = mid
				break
			j = next
			step *= 2
		i = j
		path.append(Vector2(cells[i]))
	for k in range(2, path.size()):
		remaining += path[k - 1].distance_to(path[k])
	pins[g.mission] = goal
	return true


func erase(g):
	path.clear()
	if pins.erase(g.mission):
		g.save()


func guide(g):
	if not pins.has(g.mission):
		return
	var here = flat(g.pos)
	if here.distance_to(Vector2(pins[g.mission])) < 2.5:
		erase(g)
		if g.ttl <= 0:
			g.msg("Repère atteint")
	elif (
		last.distance_squared_to(here) > 4.
		or (
			path.size() > 2
			and here.distance_squared_to(path[1]) < 1.
			and last.distance_squared_to(here) > .25
		)
	):
		# Reuse the next leg during an ordinary walk. A turn, a blocked
		# sight line or leaving the planned corridor warrants a fresh search.
		if path.size() >= 2 and here.distance_squared_to(path[1]) > 4.:
			var tile = nearest(here)
			var foot = Geometry2D.get_closest_point_to_segment(here, anchor, path[1])
			if (
				tile != VOID
				and foot.distance_squared_to(here) < 9.
				and clear_segment(tile, Vector2i(path[1]))
			):
				last = here
				path[0] = Vector2(tile)
				return
		rebuild(g, pins[g.mission])


func length_m(g):
	if path.size() < 2:
		return 0
	return roundi(remaining + flat(g.pos).distance_to(path[1]))


func recenter():
	var extent = LIMIT - LIMIT / ratio
	center = cursor.clamp(-Vector2.ONE * extent, Vector2.ONE * extent)


func move_cursor(p):
	cursor = p.clamp(-Vector2.ONE * LIMIT, Vector2.ONE * LIMIT)
	var edge = LIMIT * .86 / ratio
	var limit = LIMIT - LIMIT / ratio
	center = (cursor + (center - cursor).clamp(-Vector2.ONE * edge, Vector2.ONE * edge)).clamp(
		-Vector2.ONE * limit, Vector2.ONE * limit
	)
	message = ""


func command(g, key):
	match key:
		"place":
			if rebuild(g, cursor):
				cursor = Vector2(pins[g.mission])
				g.save()
				message = (
					"Repère temporaire • échec de sauvegarde" if g.write_failed else "Repère placé"
				)
			else:
				message = "Accès impossible"
				if pins.has(g.mission):
					rebuild(g, pins[g.mission])
		"erase":
			erase(g)
			message = "Repère retiré"
		"plus", "minus":
			ratio = clampf(ratio * (2. if key == "plus" else .5), 1., 4.)
			recenter()
		"locate":
			cursor = flat(g.pos)
			message = ""
			recenter()
		"resume", "back":
			g.change("play" if key == "resume" else previous)
		_:
			if key in MOVES:
				move_cursor(cursor + MOVES[key] * 4. / ratio)


func box(h):
	return Rect2(h.c - Vector2(584, 300), Vector2.ONE * SIDE)


func screen(h, point):
	return box(h).get_center() + (point - center) * SIDE * ratio / (LIMIT * 2.)


func point_at(h, p):
	return center + (p - box(h).get_center()) * (2. * LIMIT) / (SIDE * ratio)


func press(g, p, id):
	if g.hud.tap(p):
		return
	if box(g.hud).has_point(p):
		drag_id = id
		move_cursor(point_at(g.hud, p))


func touch(g, e):
	if e is InputEventScreenTouch:
		if not e.pressed or e.canceled:
			if fingers.erase(e.index):
				drag_id = -1
			return
		axis = Vector2.ZERO
		g.controls.select_device(g, true)
		if not box(g.hud).has_point(e.position):
			g.hud.tap(e.position)
			return
		if fingers.size() >= 2:
			return
		fingers[e.index] = e.position
		if fingers.size() == 1:
			press(g, e.position, e.index)
		else:
			drag_id = -1
			var ends = fingers.values()
			pinch = maxf(24., ends[0].distance_to(ends[1]))
			move_cursor(point_at(g.hud, (ends[0] + ends[1]) * .5))
	elif fingers.has(e.index):
		fingers[e.index] = e.position
		if fingers.size() == 2:
			var ends = fingers.values()
			var gap = maxf(24., ends[0].distance_to(ends[1]))
			if gap > pinch * 1.45 or gap < pinch * .69:
				command(g, "plus" if gap > pinch else "minus")
				pinch = gap
		elif e.index == drag_id:
			move_cursor(point_at(g.hud, e.position))


func handle(g, e):
	if e is InputEventJoypadMotion or e is InputEventJoypadButton:
		var pad = g.pad
		g.controls.use_pad(g, e)
		if not g.touch:
			fingers.clear()
			drag_id = -1
		if g.pad != pad:
			axis = Vector2.ZERO
		if g.touch or e.device != g.pad:
			return
		if e is InputEventJoypadMotion:
			if e.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
				axis[e.axis] = e.axis_value
		elif e.pressed:
			command(g, PAD.get(e.button_index, ""))
	elif e is InputEventKey and e.pressed and (not e.echo or KEYS.get(e.keycode, "") in MOVES):
		command(g, KEYS.get(e.keycode, ""))
	elif e is InputEventScreenTouch or e is InputEventScreenDrag:
		touch(g, e)
	elif e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				press(g, e.position, -2)
			else:
				drag_id = -1
		elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP]:
			command(g, "plus" if e.button_index == MOUSE_BUTTON_WHEEL_UP else "minus")
	elif e is InputEventMouseMotion and drag_id == -2:
		move_cursor(point_at(g.hud, e.position))


func tick(g, dt):
	var vel = g.controls.stick(axis, false)
	if not vel.is_zero_approx() and not g.touch and drag_id == -1:
		move_cursor(cursor + vel * 152. * minf(dt, .1) / ratio)


func arrow(h, p, dir, col, scale_):
	for size in [scale_ + 4, scale_]:
		var left = p - dir * size * .63 + dir.orthogonal() * size * .77
		var right = p - dir * size * .63 - dir.orthogonal() * size * .77
		h.draw_colored_polygon(
			PackedVector2Array([p + dir * size * 1.32, left, p - dir * size * .27, right]),
			col if size == scale_ else h.INK
		)


func ribbon(h):
	var g = h.g
	if path.size() < 2 or g.lure.owner != -1:
		return
	var p = Vector2(h.c.x, h.h - 94)
	h.draw_rect(Rect2(p - Vector2(105, 19), Vector2(210, 38)), h.PANEL)
	var bearing = (path[1] - flat(g.pos)).rotated(g.yaw).normalized()
	if not bearing.is_zero_approx():
		arrow(h, p - Vector2(82, 1), bearing, SEA, 10.)
	h.label("REPÈRE    %d m" % length_m(g), p.x + 14, p.y + 7, 20, SEA, 1)


func square(v):
	var col = clampi(floori((v.x + 195) / 65.), 0, 5)
	var row = clampi(floori((v.y + 195) / 65.), 0, 5)
	return "ABCDEF"[col] + str(row + 1)


func symbol(h, p, kind):
	match kind:
		0:
			arrow(h, p, Vector2.UP.rotated(-h.g.yaw), h.WHITE, 12.)
		1:
			for size in [15, 12]:
				h.draw_colored_polygon(
					PackedVector2Array(
						[
							p + Vector2.UP * size,
							p + Vector2.LEFT * size,
							p + Vector2.DOWN * size,
							p + Vector2.RIGHT * size
						]
					),
					RUST if size == 15 else h.GOLD
				)
			h.draw_circle(p, 4, RUST)
		2:
			h.draw_circle(p, 10, BLUE)
			h.ring(p, 10, SEA, 3)
			h.draw_circle(p, 3, SEA)
		3:
			h.draw_rect(Rect2(p - Vector2.ONE * 9, Vector2.ONE * 18), h.INK)
			h.draw_rect(Rect2(p - Vector2.ONE * 9, Vector2.ONE * 18), h.WHITE, false, 1.8)
			for i in [-4, 0, 4]:
				h.line(p + Vector2(i, 4), p + Vector2(i, -4), h.WHITE, 2.)


func grass_icon(h, p):
	h.draw_circle(p, 10., Color("173e32"))
	h.ring(p, 10., Color("d3ddb0"), 1.)
	for j in range(-1, 2):
		h.line(p + Vector2(j, 5.), p + Vector2(5 * j, -6. + abs(j) * 3.), Color("d9f5b4"), 2.)


func grass_at(g, point):
	if ratio >= 2.:
		for p in g.world.reeds.beds:
			if flat(p).distance_to(point) <= g.world.reeds.RADIUS:
				return true
	return false


func draw_sheet(h):
	var g = h.g
	var frame = box(h)
	var top = frame.position
	h.draw_rect(frame.grow(29), Color("182e30"))
	h.draw_rect(frame.grow(27), Color("b39e704d"), false, 1.)
	var span = sheet.get_width() / ratio
	var src = (center / 390. + Vector2.ONE * .5) * sheet.get_width() - Vector2.ONE * span * .5
	h.draw_texture_rect_region(sheet, frame, Rect2(src, Vector2.ONE * span))
	var edge = Vector2.ONE * LIMIT / ratio
	for i in 6:
		var u = i * 65. - 195.
		var x = screen(h, Vector2(u, 0)).x
		var y = screen(h, Vector2(0, u)).y
		if x > top.x and x < frame.end.x:
			h.line(Vector2(x, top.y), Vector2(x, frame.end.y), Color("333d3c77"), 1.5)
		if y > top.y and y < frame.end.y:
			h.line(Vector2(top.x, y), Vector2(frame.end.x, y), Color("333d3c77"), 1.5)
		var a = Vector2(u, u).max(center - edge)
		var b = Vector2(u + 65., u + 65.).min(center + edge)
		var p = screen(h, (a + b) * .5)
		if b.x - a.x > 6.:
			for v in [top.y - 7, frame.end.y + 21]:
				h.label("ABCDEF"[i], p.x, v, 19, h.GOLD, 1)
		if b.y - a.y > 6.:
			for v in [top.x - 14, frame.end.x + 14]:
				h.label(str(i + 1), v, p.y + 7, 19, h.GOLD, 1)
	var corners = PackedVector2Array(
		[top, top + Vector2(SIDE, 0), frame.end, top + Vector2(0, SIDE)]
	)
	if ratio >= 2.:
		for plant in g.world.reeds.beds:
			var icon = screen(h, flat(plant))
			if frame.grow(-11.).has_point(icon):
				grass_icon(h, icon)
	if path.size() > 1:
		var points = PackedVector2Array()
		for p in path:
			points.append(screen(h, p))
		for segment in Geometry2D.intersect_polyline_with_polygon(points, corners):
			if segment.size() > 1:
				h.draw_polyline(segment, BLUE, 6., true)
				h.draw_polyline(segment, SEA, 2.4, true)
	if g.recon.fresh(g):
		g.recon.plot(h, frame, corners)
	if g.courier.body:
		var agent = screen(h, flat(g.courier.body.position))
		if frame.grow(-14).has_point(agent):
			h.draw_circle(agent, 12., h.INK)
			h.ring(agent, 12., g.courier.MINT, 2.)
			h.label("L", agent.x, agent.y + 6, 16, g.courier.MINT, 1)
	var markers = {3: flat(g.spawn), 1: flat(g.target()), 0: flat(g.pos)}
	if pins.has(g.mission):
		markers[2] = Vector2(pins[g.mission])
	for k in markers:
		var at = screen(h, markers[k])
		if frame.grow(.1).has_point(at):
			symbol(h, at, k)
	# Keep a visible pointer when the player and supply symbols cover the basket.
	if not g.dispatch.sent:
		var post = screen(h, flat(g.dispatch.spot))
		var inside = frame.grow(-14.)
		if inside.has_point(post):
			var badge = post
			var gap = post - screen(h, flat(g.pos))
			if gap.length() < 36.:
				var dir = gap.normalized() if gap.length() > .1 else Vector2.UP
				badge = screen(h, flat(g.pos)) + dir.rotated(.28) * 52.
				if not inside.has_point(badge):
					badge = post + post.direction_to(frame.get_center()) * 54.
				h.line(post, badge, h.INK, 4.)
				h.line(post, badge, g.dispatch.INK, 2.)
				h.draw_circle(post, 3., g.dispatch.INK)
			g.dispatch.icon(h, badge)
	# An objective diamond can cover the guard standing at its centre.
	if g.recon.fresh(g):
		var aim = screen(h, markers[1])
		for contact in g.recon.contacts:
			var p = screen(h, contact[0])
			if frame.has_point(p) and p.distance_to(aim) < 13.:
				h.ring(aim, 17., g.recon.INK, 2.)
				h.line(aim + contact[1] * 16., aim + contact[1] * 24., g.recon.INK, 3.)
	var cross = screen(h, cursor)
	for i in 4:
		var dir = Vector2.UP.rotated(i * PI / 2)
		h.line(cross + dir * 14, cross + dir * 31, h.WHITE, 4.)
		h.line(cross + dir * 14, cross + dir * 31, h.INK, 2.)
	h.ring(cross, 17, h.INK, 2.)
	h.ring(cross, 19, h.WHITE, 1.3)
	h.draw_circle(cross, 2, h.INK)


func draw(h):
	var g = h.g
	var x = h.c.x + 81
	var y = h.c.y - 300
	var pad = not g.touch and g.pad >= 0
	h.draw_rect(Rect2(0, 0, h.w, h.h), Color("081316"))
	h.draw_rect(Rect2(x - 24, y - 29, 548, 658), Color("111f23"))
	h.draw_rect(Rect2(x - 24, y - 29, 548, 3), h.GOLD)
	draw_sheet(h)
	h.label(
		"CARTE TACTIQUE     /     %02d     •     %s" % [g.mission + 1, Campaign.DATES[g.zone]],
		x,
		y + 12,
		19,
		h.GOLD
	)
	h.label(Campaign.REGIONS[g.zone].to_upper(), x, y + 65, 50, h.WHITE)
	var compass = Vector2(x + 458, y + 41)
	h.ring(compass, 35, Color("bda17199"), 1.4)
	for i in 16:
		var vec = Vector2.UP.rotated(i * TAU / 16)
		h.line(compass + vec * (25 if i % 4 == 0 else 31), compass + vec * 35, h.GOLD, 1.2)
	arrow(h, compass + Vector2(0, 6), Vector2.UP, h.GOLD, 13.)
	h.label("N", compass.x, compass.y - 12, 16, h.WHITE, 1)
	if g.recon.fresh(g):
		var report = g.recon
		var pos = flat(g.World.SITES[report.sector])
		h.draw_circle(Vector2(x + 7, y + 93), 6, report.RED)
		h.label(
			(
				"POSTE %s    •    GARDES  %d    •    IL Y A %d s"
				% [square(pos), report.contacts.size(), int(g.elapsed - report.reported)]
			),
			x + 23,
			y + 99,
			18,
			report.RED
		)
		h.label(report.status(), x + 499, y + 99, 18, h.GOLD, 2)
	else:
		h.label(Campaign.NAMES[g.mission], x, y + 99, 24, h.WHITE, 0, h.plain)
	h.line(Vector2(x, y + 119), Vector2(x + 500, y + 119), Color("c2c5af55"))
	var here = flat(g.pos)
	var goal = flat(g.target())
	var marked = pins.has(g.mission)
	var text = ["Votre position", Campaign.ORDERS[g.goal()], "Repère personnel", "Ravitaillement"]
	var info = [
		square(here),
		"%s    /    %d m" % [square(goal), here.distance_to(goal)],
		"—",
		"%s    /    %d m" % [square(flat(g.spawn)), here.distance_to(flat(g.spawn))]
	]
	if marked:
		info[2] = "%s    /    %d m" % [square(Vector2(pins[g.mission])), length_m(g)]
	for k in 4:
		var row = y + 146 + 30 * k
		var color = [h.WHITE, h.GOLD, SEA, h.WHITE][k]
		symbol(h, Vector2(x + 15, row - 7), k)
		h.label(text[k], x + 44, row, 21, color)
		h.label(info[k], x + 499, row, 21, color, 2)
	grass_icon(h, Vector2(x + 15, y + 259))
	h.label(
		"Herbes  •  Zoom ×2" if ratio < 2. else "Herbes  •  Rester accroupi",
		x + 38,
		y + 266,
		18,
		Color("d9f5b4")
	)
	g.dispatch.icon(h, Vector2(x + 277, y + 259))
	var basket = flat(g.dispatch.spot)
	h.label(
		(
			"Message envoyé"
			if g.dispatch.sent
			else "Pigeon   %s   /   %d m" % [square(basket), roundi(here.distance_to(basket))]
		),
		x + 499,
		y + 266,
		19,
		g.dispatch.INK,
		2
	)
	h.line(Vector2(x, y + 276), Vector2(x + 500, y + 276), Color("c2c5af55"))
	h.label(
		"CURSEUR    %s    /    %d m" % [square(cursor), here.distance_to(cursor)],
		x,
		y + 307,
		19,
		h.WHITE
	)
	var length = 50. / ratio
	var p = Vector2(x + 423, y + 301)
	h.line(p, p + Vector2(77, 0), h.GOLD, 3)
	for dx in [0, 38, 77]:
		h.line(p + Vector2(dx, -7), p + Vector2(dx, 4), h.GOLD, 2)
	h.label("%s m" % str(length).replace(".", ","), x + 405, y + 307, 18, h.GOLD, 2)
	h.button("minus", "LB   −" if pad else "−", x, y + 327, 95, 58)
	h.label("×%d" % ratio, x + 144, y + 364, 23, h.GOLD, 1)
	h.button("plus", "RB   +" if pad else "+", x + 193, y + 327, 95, 58)
	h.button("locate", "Y    CENTRER" if pad else "CENTRER", x + 304, y + 327, 196, 58)
	var hint = "Glissez pour viser   •   Pincez pour zoomer"
	if not g.touch:
		hint = (
			"Stick gauche ou croix pour déplacer le curseur."
			if pad
			else "Flèches ou clic   •   Entrée pour poser le repère"
		)
	if not g.dispatch.sent and flat(g.dispatch.spot).distance_to(cursor) < 3.:
		hint = "Pigeon voyageur  •  Accroupissez-vous face au panier"
	elif grass_at(g, cursor):
		hint = "Hautes herbes  •  Un garde proche peut vous voir"
	h.label(
		message if message != "" else hint,
		x + 250,
		y + 422,
		19,
		SEA if message != "" else h.WHITE,
		1,
		h.plain
	)
	h.button(
		"place",
		("A   " if pad else "") + ("DÉPLACER" if marked else "POSER UN REPÈRE"),
		x,
		y + 444,
		288,
		64,
		not marked
	)
	h.button("erase", "X   RETIRER" if pad else "RETIRER", x + 304, y + 444, 196, 64)
	h.button("back", "B   RETOUR" if pad else "RETOUR", x, y + 537, 186, 64)
	h.button(
		"resume", "START   REPRENDRE" if pad else "REPRENDRE", x + 202, y + 537, 298, 64, marked
	)
