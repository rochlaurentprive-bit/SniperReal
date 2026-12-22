extends RefCounted
## Magnification set by one finger or R3. The lens follows the requested
## value through the existing optical interpolation, including direct swaps.
const MIN_POWER = 6.
const MAX_POWER = 10.
const ARC = .19
const INDEX = -.72
const SLOP = 10.
const TRAVEL = 168.
var owner = -1
var origin = Vector2.ZERO
var initial = MIN_POWER
var tracking = false
var clutch = false
var returning = false
var next_click = 0.


func reset():
	next_click = 0.
	owner = -1
	tracking = false
	clutch = false
	returning = false


func begin(g, finger, point):
	if owner == -1 and g.scope:
		owner = finger
		origin = point
		initial = g.zoom
		tracking = false


func drag(g, point):
	var travel = origin.y - point.y
	if not tracking and absf(travel) < SLOP:
		return
	tracking = true
	var amount = signf(travel) * maxf(0., absf(travel) - SLOP)
	adjust(g, initial + amount * (MAX_POWER - MIN_POWER) / TRAVEL)


func release(g, e):
	if owner != e.index:
		return
	if e.canceled or not g.scope:
		g.zoom = initial
	else:
		drag(g, e.position)
		if not tracking:
			g.action("zoom")
	reset()


func button(g, e):
	if e.pressed and g.scope and not g.touch:
		clutch = true
	elif not e.pressed and e.device == g.pad:
		clutch = false


func adjust(g, power):
	var before = roundi(g.zoom)
	g.zoom = clampf(power, MIN_POWER, MAX_POWER)
	if before == roundi(g.zoom) or g.elapsed < next_click:
		return
	next_click = g.elapsed + .085
	var click = g.sound("detent", -14)
	if click:
		click.pitch_scale = .9 + .05 * (roundi(g.zoom) - 6)
	if (
		clutch
		and g.controls.option(7)
		and g.cool <= 0
		and not (g.exercise or g.testing or g.replay)
		and g.pad in Input.get_connected_joypads()
	):
		Input.start_joy_vibration(g.pad, .15, 0., .032)


func filter_look(g, dt, stick):
	# Never convert the tail of a magnification gesture into a sudden pan.
	if not g.scope:
		clutch = false
	if clutch:
		adjust(g, g.zoom - stick.y * dt * 3.2)
		returning = not stick.is_zero_approx()
		return Vector2.ZERO
	if returning:
		returning = not stick.is_zero_approx()
		return Vector2.ZERO
	return stick


func caption(power):
	var tenths = roundi(power * 10.)
	return (
		"×%d" % (tenths / 10) if tenths % 10 == 0 else ("×%.1f" % (tenths * .1)).replace(".", ",")
	)


func draw(h, radius, settle):
	# Use the actual field of view so the knurling and engraved scale turn
	# together, with the windage lines and pointer fixed to the housing.
	var power = clampf(54. / h.g.cam.fov, MIN_POWER, MAX_POWER)
	var turn = (MIN_POWER - power) * ARC
	h.grain.material.set_shader_parameter("turn", turn)
	h.grain.material.set_shader_parameter("rotation_cs", Vector2.from_angle(turn))
	if settle < .6:
		return
	var fade = smoothstep(.6, 1., settle)
	var active = owner >= 0 or clutch
	var ticks = PackedVector2Array()
	var white = Color("e9dbba", fade * (1. if active else .78))
	for i in 41:
		var angle = INDEX + (MIN_POWER + i * .1 - power) * ARC
		var dir = Vector2.RIGHT.rotated(angle)
		var major = i % 10 == 0
		ticks.append(h.c + dir * (radius + 10.))
		ticks.append(h.c + dir * (radius + (21. if major else (18. if i % 5 == 0 else 14.))))
		if major:
			h.draw_set_transform(h.c + dir * (radius + 30.), angle)
			h.label(str(6 + i / 10), 0, 6, 17, white, 1)
	h.draw_set_transform(Vector2.ZERO)
	h.draw_multiline(ticks, white, 1.5, true)
	var axis = Vector2.RIGHT.rotated(INDEX)
	var base = h.c + axis * (radius + 1.)
	var side = axis.orthogonal() * 5.
	h.draw_colored_polygon(
		PackedVector2Array([base + side, base - side, base + axis * 9.]), Color(h.GOLD, fade)
	)
	if active or (h.g.tips and h.g.elapsed < 12. and (h.g.touch or h.g.pad >= 0)):
		var hint = "GLISSER" if h.g.touch else "R3  +"
		var p = h.c + axis * (radius + 67.)
		var tint = Color(h.GOLD, fade)
		h.label(hint, p.x, p.y + 5, 17, tint)
		p.x += 61. if h.g.touch else 42.
		h.line(p + Vector2.UP * 8, p + Vector2.DOWN * 8, tint, 1.8)
		for sign_ in [-1., 1.]:
			var tip = p + Vector2.DOWN * sign_ * 8
			h.line(tip, tip + Vector2(-4, -4 * sign_), tint, 1.8)
			h.line(tip, tip + Vector2(4, -4 * sign_), tint, 1.8)
