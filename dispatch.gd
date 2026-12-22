extends RefCounted
## A message survives only a successful extraction. Each front is a loop,
## so its fifth flight also offers a different way to replay the opening.
const Carrier = preload("res://pigeon.gd")
const INK = Color("a8e8db")
const HOLD = 1.25
var selected = -1
var normal = Vector3.ZERO
var flank = Vector3.ZERO
var spot = Vector3.ZERO
var node
var rig
var sent = false
var earned = false
var progress = 0.
var age = 0.
var near = false
var player
var approach = Vector3.ZERO


static func following(index):
	return index - index % 5 + (index + 1) % 5


static func previous(index):
	return index - index % 5 + (index + 4) % 5


func allowed(g, index):
	return previous(index) in g.record.letters


func open(w, p, room):
	if maxf(absf(p.x), absf(p.z)) > 190.:
		return false
	for box in w.blocks:
		if box.grow(room).has_point(p + Vector3.UP * .64):
			return false
	for bed in w.reeds.beds:
		if p.distance_to(bed) < 3.1:
			return false
	return true


func airborne(v):
	return Vector3(.32 * v * v, 1.354 + v * (1.86 + .76 * v), -.045 - v * (1.62 + 2.04 * v))


# A swept margin around the arc covers the wingspan and the small vertical bob.
func clear_sky(w, point, facing):
	var arc = Basis(Vector3.UP, atan2(facing.x, facing.z))
	var last = point + arc * airborne(0.)
	for step in range(1, 15):
		var target = point + arc * airborne(.4 * step)
		for block in w.blocks:
			if block.grow(.55).intersects_segment(last, target) != null:
				return false
		if target.y < w.height(target.x, target.z) + .6:
			return false
		last = target
	return true


func plan(g, origin, offset):
	normal = g.world.floor_at(origin + offset)
	flank = normal
	spot = normal
	var out = Vector3(offset.x, 0, offset.z).normalized()
	var sign_ = 1. if g.mission % 2 == 0 else -1.
	var side = out.rotated(Vector3.UP, -sign_ * PI * .5)
	# Each alternate insertion is well away from the first guard group.
	for j in 60:
		var dir = out.rotated(Vector3.UP, sign_ * (1.38 + .097 * j))
		var p = g.world.floor_at(origin + dir * (48. + 2. * (g.mission % 4)))
		if absf(dir.dot(out)) < .8 and open(g.world, p, 1.6):
			flank = p
			break
	var preferred = normal - out * (10. + g.mission % 5 * 3.) + side * (4. + g.zone)
	for j in 80:
		var p = g.world.floor_at(
			preferred + Vector3.RIGHT.rotated(Vector3.UP, 2.4 * j) * (.155 * j)
		)
		if not open(g.world, p, 1.6):
			continue
		var dir = normal - p
		dir.y = 0
		if dir.length() < 6.:
			continue
		approach = dir.normalized()
		if not g.clear_path(p + Vector3.UP * .74, p + approach * 2. + Vector3.UP * 1.07):
			continue
		if not clear_sky(g.world, p, approach):
			continue
		spot = p
		break
	if selected != g.mission or not allowed(g, g.mission):
		selected = -1
	g.spawn = flank if selected == g.mission else normal


func toggle(g):
	if not allowed(g, g.mission):
		return
	selected = -1 if selected == g.mission else g.mission
	g.spawn = flank if selected == g.mission else normal
	g.pos = g.spawn
	g.briefing_camera()


func stop_audio():
	if is_instance_valid(player):
		player.stop()
		player.queue_free()
	player = null


func reset():
	stop_audio()
	if is_instance_valid(node):
		node.hide()
	sent = false
	earned = false
	progress = 0.
	near = false
	age = 0.


func deploy(g):
	reset()
	if not is_instance_valid(node) or node.get_parent() != g.world:
		rig = Carrier.new(g.model)
		node = g.model.group(g.world, spot)
		rig.create(node)
	node.position = spot
	node.rotation.y = atan2(approach.x, approach.z)
	node.show()
	rig.plate.text = "POSTE   %02d" % (g.mission + 1)
	animate(0.)


func transition(next):
	if is_instance_valid(player):
		player.stream_paused = next != "play"
	if next in ["win", "lost", "menu"]:
		stop_audio()
	if is_instance_valid(node):
		node.visible = next in ["intro", "play", "pause"]


func animate(t):
	var bird = rig.bird
	bird.visible = age < 6.
	if not bird.visible:
		return
	var lift = maxf(0., age - .31)
	var rise = smoothstep(0., .29, lift)
	var spread = smoothstep(.16, .34, lift)
	var phase = TAU * 6.6 * (age - .374)
	var v = maxf(0., lift - .22)
	rig.lid.rotation.x = -1.94 * smoothstep(.0, .32, age)
	rig.folded.visible = spread < .26
	rig.feet.visible = lift < .31
	for i in 2:
		var wing = rig.wings[i]
		var sign_ = float(2 * i - 1)
		wing.visible = spread > .003
		wing.scale.x = maxf(.01, spread)
		wing.rotation.z = sign_ * (.13 + 1.04 * cos(phase) * lerpf(1., .38, smoothstep(1.6, 4., v)))
	rig.head.rotation.y = (.44 * sin(t * 2.9) + .34 * sin(t * 5.1)) * (1. - rise)
	rig.head.rotation.x = .13 * sin(3.6 * t) * (1. - rise)
	bird.position = (
		airborne(v)
		+ Vector3(0., -.69 * (1. - rise) - .019 * spread * cos(phase), .045 * (1. - rise))
	)
	bird.rotation = Vector3(
		.18 * rise, -1.12 * (1. - rise) - .12 * rise, -.29 * sin(v * 1.76) * rise
	)


func tick(g, dt, speed):
	if sent:
		age += dt
		if is_instance_valid(player):
			player.position = rig.bird.global_position
	else:
		var to = spot + Vector3.UP * .74 - g.cam.position
		near = to.length() < 2.65 and g.clear_path(g.cam.position, g.cam.position + to)
		var valid = (
			near
			and g.crouch
			and not g.scope
			and speed < .08
			and g.cool <= 0.
			and g.reload_time <= 0.
			and not g.lure.busy()
			and to.normalized().dot(-g.cam.basis.z) > .915
		)
		progress = minf(HOLD, progress + dt) if valid else 0.
		if progress >= HOLD - .000001:
			sent = true
			progress = HOLD
			player = g.sound("plumes", -5., spot + Vector3.UP * .74)
			if player:
				player.unit_size = 4.
				player.max_distance = 28.
			g.msg("Message envoyé   •   Terminez la mission")
	animate(g.elapsed)


func finish(g):
	if sent and g.mission not in g.record.letters:
		g.record.letters.append(g.mission)
		earned = true


func icon(h, p):
	h.draw_circle(p, 12., Color("113d44"))
	for j in [-1., 1.]:
		h.line(p + Vector2(0, 4), p + Vector2(8 * j, -3), INK, 2.5)
		h.line(p + Vector2(0, 0), p + Vector2(6 * j, -5), INK, 1.5)


func draw(h):
	var g = h.g
	if sent or g.ads > .5:
		return
	var point = spot + Vector3.UP * 1.27
	var dist = spot.distance_to(g.pos)
	if near:
		var x = h.c.x - 157
		var p = Vector2(x, h.c.y + 69)
		h.draw_rect(Rect2(p, Vector2(314, 48)), h.PANEL)
		icon(h, p + Vector2(24, 22))
		var text = "ACCROUPISSEZ-VOUS" if not g.crouch else "REGARDEZ LE PANIER À L’ARRÊT"
		h.label("ENVOI DU MESSAGE" if progress > 0. else text, x + 48, p.y + 28, 17, INK)
		h.draw_rect(Rect2(x, p.y + 44, 314 * progress / HOLD, 4), INK)
	elif dist <= 35. and not g.cam.is_position_behind(point):
		var p = g.cam.unproject_position(point)
		if Rect2(58, 155, h.w - 116, h.h - 345).has_point(p) and p.distance_to(h.c) > 42.:
			icon(h, p)
			h.label("%d m" % roundi(dist), p.x, p.y - 18, 16, INK, 1)
