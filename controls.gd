extends RefCounted
## Device arbitration, per-finger ownership and configurable analogue response.
const KEYS = [
	"sensitivity", "lens", "dead", "invert", "left", "size", "hold", "rumble", "trigger_scale"
]
const OPTIONS = [
	[.65, 1., 1.25, 1.5],
	[.4, .65, .85, 1., 1.25],
	[.08, .12, .16, .2, .25],
	[false, true],
	[false, true],
	[.88, 1., 1.16],
	[false, true],
	[true, false],
	[1., .5, .25]
]
const DEFAULTS = [1, 2, 2, 0, 0, 1, 0, 0, 0]
const TITLES = [
	"Sensibilité générale",
	"Sensibilité à la lunette",
	"Zone morte des sticks",
	"Axe vertical",
	"Disposition tactile",
	"Taille des commandes",
	"Visée tactile",
	"Vibration manette",
	"Détente à la lunette"
]
const LABELS = [
	[],
	[],
	[],
	["Normal", "Inversé"],
	["Droitier", "Gaucher"],
	["Petite", "Normale", "Grande"],
	["Appui", "Maintien"],
	["Oui", "Non"],
	["Directe", "Fine 50 %", "Fine 25 %"]
]
var magnifier = preload("res://magnifier.gd").new()
var lean = preload("res://lean.gd").new()
var trigger = preload("res://trigger.gd").new()
var values = DEFAULTS.duplicate()
var editing = false
var row = 0
var scope_id = -1
var armed = false
var trigger_aim = false
var pressed = {}


func option(i):
	return OPTIONS[i][values[i]]


func title(i):
	if i < 3:
		return "%d %%" % roundi(100 * option(i))
	return LABELS[i][values[i]]


func read(data):
	for i in KEYS.size():
		var section = "jeu" if i == 0 else "commandes"
		var saved = data.get_value(section, KEYS[i], OPTIONS[i][DEFAULTS[i]])
		values[i] = DEFAULTS[i]
		for j in OPTIONS[i].size():
			var value = OPTIONS[i][j]
			if typeof(value) == TYPE_BOOL and typeof(saved) == TYPE_BOOL and saved == value:
				values[i] = j
			elif (
				typeof(value) == TYPE_FLOAT
				and typeof(saved) in [TYPE_INT, TYPE_FLOAT]
				and is_equal_approx(value, float(saved))
			):
				values[i] = j


func write(data):
	for i in KEYS.size():
		data.set_value("jeu" if i == 0 else "commandes", KEYS[i], option(i))


func adjust(g, index, step):
	row = index
	values[index] = posmod(values[index] + step, OPTIONS[index].size())
	g.save()


func reset_input(g):
	magnifier.reset()
	lean.reset(g)
	trigger.reset()
	g.lure.cancel()
	g.walk = Vector2.ZERO
	g.left_id = -1
	g.right_id = -1
	scope_id = -1
	pressed.clear()
	g.steady = false
	g.sprint = false
	g.scope = false
	g.turn_delta = Vector2.ZERO
	armed = false
	trigger_aim = false


func select_device(g, is_touch, id = -1):
	if g.touch != is_touch or (id >= 0 and id != g.pad):
		reset_input(g)
	g.touch = is_touch
	if id >= 0:
		g.pad = id


func use_pad(g, e):
	if e is InputEventJoypadMotion:
		if e.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]:
			if e.axis_value < .48:
				return
		elif absf(e.axis_value) < .48:
			return
		if g.left_id >= 0 or g.right_id >= 0 or not pressed.is_empty():
			return
	select_device(g, false, e.device)


func stick(v, look):
	var dead = option(2)
	if v.length() <= dead:
		return Vector2.ZERO
	var t = clampf((v.length() - dead) / (1. - dead), 0., 1.)
	return v.normalized() * pow(t, 1.8 if look else 1.16)


func poll(g, dt, move, look, lt, rt, lb, l3):
	if g.touch or g.state != "play":
		return Vector2.ZERO
	# Separate on/off thresholds prevent repeated clicks at the edge.
	trigger_aim = lt > (.23 if trigger_aim else .42)
	g.scope = trigger_aim and g.reload_time <= 0 and not g.reload_pending
	if option(8) < 1.:
		trigger.pad(g, rt)
	elif rt < .21:
		armed = true
	elif rt > .44 and armed:
		armed = false
		g.shoot()
	var gain = option(8) if trigger.fine() or trigger.pending else 1.
	g.aim(magnifier.filter_look(g, dt, stick(look, true)) * dt * 2.35 * gain)
	g.steady = lb
	g.sprint = l3
	return stick(move, false)


func sample(g, dt):
	var id = g.pad
	return poll(
		g,
		dt,
		Vector2(Input.get_joy_axis(id, JOY_AXIS_LEFT_X), Input.get_joy_axis(id, JOY_AXIS_LEFT_Y)),
		Vector2(Input.get_joy_axis(id, JOY_AXIS_RIGHT_X), Input.get_joy_axis(id, JOY_AXIS_RIGHT_Y)),
		Input.get_joy_axis(id, JOY_AXIS_TRIGGER_LEFT),
		Input.get_joy_axis(id, JOY_AXIS_TRIGGER_RIGHT),
		Input.is_joy_button_pressed(id, JOY_BUTTON_LEFT_SHOULDER),
		Input.is_joy_button_pressed(id, JOY_BUTTON_LEFT_STICK)
	)


func finger(g, e):
	if not e.pressed or e.canceled:
		if e.canceled and pressed.get(e.index, "") in ["lean_left", "lean_right"]:
			lean.side = 0
		magnifier.release(g, e)
		trigger.release(g, e)
		g.lure.release(g, e.index, e.canceled)
		pressed.erase(e.index)
		if e.index == g.left_id:
			g.left_id = -1
			g.walk = Vector2.ZERO
		if e.index == g.right_id:
			g.right_id = -1
		if e.index == scope_id:
			scope_id = -1
			magnifier.reset()
			trigger.reset()
			g.scope = false
			g.steady = false
		return
	select_device(g, true)
	if g.state != "play":
		g.hud.tap(e.position)
		return
	var key = g.hud.at_point(e.position)
	if key != "":
		pressed[e.index] = key
		if key == "fire" and g.scope and option(8) < 1.:
			trigger.begin(g, e)
		elif key == "zoom":
			magnifier.begin(g, e.index, e.position)
		elif key == "pebble":
			g.lure.begin(g, e.index)
			if g.lure.owner == e.index and g.right_id < 0:
				g.right_id = e.index
		elif key == "scope":
			if option(6):
				if scope_id != -1:
					return
				scope_id = e.index
				g.scope = g.reload_time <= 0 and not g.reload_pending
			else:
				g.action("scope")
			if g.right_id < 0:
				g.right_id = e.index
		else:
			g.action(key)
		return
	var width = g.get_viewport().get_visible_rect().size.x
	var x = width - e.position.x if option(4) else e.position.x
	if x < width * .39:
		if g.left_id < 0:
			g.left_id = e.index
			g.origin = e.position
	elif g.right_id < 0:
		g.right_id = e.index


func drag(g, e):
	if g.state != "play" or not g.touch:
		return
	if e.index == magnifier.owner:
		magnifier.drag(g, e.position)
	elif e.index == trigger.owner:
		trigger.track(g, e.position)
		if trigger.fine():
			g.aim(e.relative * .0033 * option(8))
	elif e.index == g.left_id:
		var radius = 76. * option(5)
		var offset = (e.position - g.origin).limit_length(radius)
		g.origin = e.position - offset
		var amount = clampf((offset.length() / radius - .08) / .92, 0., 1.)
		g.walk = offset.normalized() * amount
	elif e.index == g.right_id:
		g.aim(e.relative * .0033 * (option(8) if trigger.fine() else 1.))


func navigate(g, e):
	var key = e.button_index if e is InputEventJoypadButton else e.keycode
	var pad = e is InputEventJoypadButton
	if key in ([JOY_BUTTON_B, JOY_BUTTON_START] if pad else [KEY_ESCAPE, KEY_K]):
		g.action("controls")
	elif key == (JOY_BUTTON_DPAD_UP if pad else KEY_UP):
		row = posmod(row - 1, KEYS.size())
	elif key == (JOY_BUTTON_DPAD_DOWN if pad else KEY_DOWN):
		row = posmod(row + 1, KEYS.size())
	elif key == (JOY_BUTTON_DPAD_LEFT if pad else KEY_LEFT):
		adjust(g, row, -1)
	elif key in ([JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_A] if pad else [KEY_RIGHT, KEY_ENTER]):
		adjust(g, row, 1)
