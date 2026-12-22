extends RefCounted
## Optional field agents. Follow orders use ordinary navigation, never a warp.
const MESHES = [preload("res://art/courier_near.res"), preload("res://art/courier_far.res")]
const NAMES = ["Marcel", "André", "Lucien", "Émile", "Henri"]
const INK = Color("102024eb")
const MINT = Color("99e3ca")
enum { WAITING, FOLLOW, HOLD }
var body
var unit = {}
var mode = WAITING
var solved = false
var clock = 0.
var greeting = 0.
var destination = Vector3.ZERO
var walking = false
var distance = 0.
var at_exit = false
var traveled = 0.


func reset():
	if is_instance_valid(body):
		body.free()
	body = null
	unit = {}
	mode = WAITING
	walking = false
	solved = false
	at_exit = false
	clock = 0.
	greeting = 0.
	distance = 0.
	traveled = 0.


func open(g, p, q):
	for box in g.world.blocks:
		if box.grow(.27).intersects_segment(p + Vector3.UP * .64, q + Vector3.UP * .64) != null:
			return false
	return true


func deploy(g):
	reset()
	if not g.record.has_agent(g.mission):
		return
	var forward = g.target() - g.spawn
	forward.y = 0
	forward = forward.normalized()
	for radius in [6., 4., 3.]:
		for angle in [.32, -.32, .52, -.52, .92, -.92, 1.72, -1.72, PI]:
			var spot = g.world.floor_at(g.spawn + forward.rotated(Vector3.UP, angle) * radius)
			if not open(g, g.spawn, spot):
				continue
			body = preload("res://sentry.gd").new()
			body.unarmed = true
			g.world.add_child(body)
			body.position = spot
			body.rotation.y = atan2(g.spawn.x - spot.x, g.spawn.z - spot.z)
			g.model.actors.soldier(body, false, MESHES)
			unit = {"body": body, "stride": 0., "path": []}
			body.crouching = true
			body.animate(.5, 0., 0., false, 0.)
			distance = spot.distance_to(g.pos)
			return
	push_error("No courier rendezvous")


func command(g):
	if not body or g.state != "play" or g.chart.active:
		return
	if (
		mode == WAITING
		and (
			body.position.distance_to(g.pos) > 8.
			or not g.clear_path(g.cam.position, body.position + Vector3.UP)
		)
	):
		g.msg("Approchez à moins de 8 m")
		return
	mode = HOLD if mode == FOLLOW else FOLLOW
	unit.path.clear()
	clock = 0.
	greeting = .55
	g.sound("kit", -12., body.position + Vector3.UP)
	g.msg(NAMES[g.zone] + (" reste à couvert" if mode == HOLD else " vous suit"))


func move(g, dt):
	if mode != FOLLOW or greeting > 0.:
		return false
	var p = body.position
	var direct = distance < 12. and open(g, p, g.pos)
	if direct:
		unit.path.clear()
		if distance < (2.15 if walking else 2.7):
			return false
		unit.path.append(g.pos)
	elif clock <= 0. and (unit.path.is_empty() or destination.distance_to(g.pos) > 2.):
		clock = .62
		destination = g.pos
		unit.path.clear()
		g.patrol.route(g, unit, destination)
	if unit.path.is_empty():
		return false
	var speed = clampf((distance - 1.8) * 1.6, 1.5, 4.25)
	return g.patrol.move(g, unit, dt, speed)


func step(g, dt):
	if not body:
		return
	clock = maxf(0., clock - dt)
	greeting = maxf(0., greeting - dt)
	var old = body.position
	distance = old.distance_to(g.pos)
	walking = move(g, dt)
	distance = body.position.distance_to(g.pos)
	traveled += body.position.distance_to(old)
	if not walking:
		g.patrol.turn(unit, g.pos, dt)
	body.signalling = greeting > .08 or (mode == WAITING and fmod(g.elapsed, 4.) < .82)
	body.crouching = (
		not walking and (mode != FOLLOW or g.crouch or g.patrol.status == g.patrol.CONTACT)
	)
	body.animate(dt, g.elapsed, unit.stride, walking, 0.)
	if body.gait.contact >= 0 and body.gait.last_length > .2:
		var foot = body.gait.feet[body.gait.contact].origin
		if distance < 24.:
			g.audio.boots.contact(
				g, body.gait.feet[body.gait.contact], body.gait.contact, -19., 1., false
			)
		if walking:
			g.patrol.noise(g, foot, 8. if distance > 4. else 3., 3.)


func finish(g):
	if not body or mode == WAITING:
		return true
	solved = (
		body.position.distance_to(g.target()) <= 7.
		and g.clear_path(g.target() + Vector3.UP * .65, body.position + Vector3.UP)
	)
	at_exit = not solved and mode == FOLLOW
	if solved and g.mission not in g.record.escorted:
		g.record.escorted.append(g.mission)
	return not at_exit


func obstructs(cam):
	if not body:
		return false
	var center = body.position + Vector3.UP * (.97 - body.drop_height() * .5)
	var local = cam.to_local(center)
	return local.z < 0. and absf(local.x) < .36 and absf(local.y) < .78 - body.drop_height() * .5


func draw(h):
	if not body:
		return
	var g = h.g
	var y = 162. if g.goal() in ["H", "A", "X"] else 119.
	var box = Rect2(24, y, 318, 52)
	var key = "" if g.touch else ("↓  " if g.pad >= 0 else "E  ")
	var order = ["GUIDER", "HALTE", "SUIVRE"][mode]
	var near = mode != WAITING or distance <= 8.
	h.buttons["escort"] = box
	h.draw_rect(box, INK)
	h.draw_rect(Rect2(24, y, 4, 52), MINT)
	var diff = (body.position - g.pos).rotated(Vector3.UP, -g.yaw)
	var aim = Vector2(diff.x, diff.z).normalized()
	var mid = Vector2(53, y + 26)
	h.ring(mid, 16, MINT, 1.4)
	h.line(mid - aim * 7, mid + aim * 9, MINT, 2.)
	for side in [-1, 1]:
		h.line(mid + aim * 9, mid + aim * 2 + aim.orthogonal() * side * 5, MINT, 2.)
	h.label(NAMES[g.zone].to_upper() + "   ·   %d m" % roundi(distance), 80, y + 23, 17, MINT)
	h.label(["LIAISON", "EN ROUTE", "À COUVERT"][mode], 80, y + 42, 14, h.WHITE)
	h.draw_rect(Rect2(223, y + 6, 111, 40), MINT if near else h.WHITE)
	h.label(key + order if near else "8 m MAX", 278, y + 33, 18, INK, 1)
	if g.ads < .74:
		var top = body.position + Vector3.UP * (1.94 - body.drop_height())
		if (
			distance < 26.
			and not g.cam.is_position_behind(top)
			and g.clear_path(g.cam.position, body.position + Vector3.UP)
		):
			var point = g.cam.unproject_position(top)
			if point.y > 92 and point.y < h.h - 120 and not box.grow(12).has_point(point):
				for s in [-1, 1]:
					h.line(point, point + Vector2(9 * s, -7), INK, 5.)
					h.line(point, point + Vector2(9 * s, -7), MINT, 2.)
