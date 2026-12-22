extends RefCounted
## Hardware-free input regressions, run on source and exported builds.
var failures = []
var checks = 0


func expect(ok, case):
	checks += 1
	if not ok:
		failures.append(case)


func finger(g, index, p, down, canceled = false):
	var e = InputEventScreenTouch.new()
	e.position = p
	e.index = index
	e.pressed = down
	e.canceled = canceled
	g._input(e)


func drag(g, index, p):
	var e = InputEventScreenDrag.new()
	e.index = index
	e.position = p
	e.relative = Vector2(13., -6.)
	g._input(e)


func button(g, id, code):
	var e = InputEventJoypadButton.new()
	e.device = id
	e.button_index = code
	e.pressed = true
	g._input(e)


func run(g):
	var c = g.controls
	var previous = g.pad
	var touch = g.touch
	var original = c.values.duplicate()
	g.change("menu")
	button(g, 4, JOY_BUTTON_X)
	expect(c.editing, "pad editor")
	button(g, 4, JOY_BUTTON_DPAD_UP)
	expect(c.row == 8, "wrap")
	button(g, 4, JOY_BUTTON_DPAD_UP)
	button(g, 4, JOY_BUTTON_A)
	expect(not c.option(7), "toggle")
	button(g, 4, JOY_BUTTON_B)
	expect(not c.editing and g.state == "menu", "close")
	var cfg = ConfigFile.new()
	for i in c.KEYS.size():
		c.values[i] = c.OPTIONS[i].size() - 1
	var saved = c.values.duplicate()
	c.write(cfg)
	c.values = c.DEFAULTS.duplicate()
	c.read(cfg)
	expect(saved == c.values, "round trip")
	cfg = ConfigFile.new()
	cfg.set_value("jeu", "sensitivity", .65)
	cfg.set_value("commandes", "dead", .999)
	c.read(cfg)
	expect(c.option(0) == .65 and c.option(2) == .16, "migration")
	c.values = c.DEFAULTS.duplicate()
	g.deploy()
	g.change("play")
	var zero = Vector2.ZERO
	for dead in 5:
		c.values[2] = dead
		expect(c.stick(Vector2.RIGHT * (c.option(2) - .001), true) == zero, "drift")
		expect(is_equal_approx(c.stick(Vector2.ONE, false).length(), 1.), "diagonal")
		expect(c.stick(Vector2(.5, 0), true).x < c.stick(Vector2(.5, 0), false).x, "fine motion")
	c.values = c.DEFAULTS.duplicate()
	for hz in [24, 30, 60, 90]:
		g.yaw = 0.
		for i in hz:
			c.poll(g, 1. / hz, zero, Vector2.RIGHT, 0., 0., false, false)
		expect(absf(g.yaw + 2.35) < .0001, ["fps", hz])
	for zoom in [6, 10]:
		g.yaw = 0.
		g.ads = 1.
		g.cam.fov = 54. / zoom
		g.aim(Vector2.RIGHT)
		expect(
			absf(g.yaw + .85 * tan(deg_to_rad(27. / zoom)) / tan(deg_to_rad(27.))) < .0001, "optics"
		)
	g.pitch = 0.
	c.values[3] = 1
	g.aim(Vector2.DOWN)
	expect(g.pitch > 0., "inversion")
	c.values = c.DEFAULTS.duplicate()
	g.change("pause")
	button(g, 4, JOY_BUTTON_RIGHT_SHOULDER)
	expect(c.editing and g.state == "pause", "settings while paused")
	button(g, 4, JOY_BUTTON_B)
	button(g, 4, JOY_BUTTON_A)
	c.poll(g, .02, zero, zero, .55, .8, true, false)
	expect(g.shots == 0 and g.scope and g.steady, "held on resume")
	c.poll(g, .02, zero, zero, .32, .1, false, false)
	expect(g.scope and c.armed, "LT hysteresis")
	c.poll(g, .02, zero, zero, .15, .8, false, true)
	expect(not g.scope and g.shots == 1 and g.sprint, "first shot")
	g.cool = 0.
	for rt in [.39, .22, .58, .95]:
		c.poll(g, .02, zero, zero, 0., rt, false, false)
	expect(g.shots == 1, "RT bounce")
	for rt in [.1, .8]:
		c.poll(g, .02, zero, zero, 0., rt, false, false)
	expect(g.shots == 2, "RT reset")
	g.controller(7, false)
	expect(g.state == "play" and g.pad == 4, "secondary disconnect")
	g.controller(4, false)
	expect(g.state == "pause" and not c.armed and not g.sprint, "active disconnect")
	g.change("play")
	for mirror in 2:
		c.values[4] = mirror
		c.values[6] = 1
		var width = g.get_viewport().get_visible_rect().size.x
		var start = Vector2(width - 120 if mirror else 120, 320)
		var other = Vector2(width - start.x, 320)
		finger(g, 0, start, true)
		finger(g, 1, other, true)
		finger(g, 2, start, true)
		finger(g, 3, other, true)
		expect(g.left_id == 0 and g.right_id == 1, "ownership")
		drag(g, 0, start + Vector2(0, -2))
		expect(g.walk == zero, "thumb drift")
		drag(g, 0, start + Vector2(0, -140))
		var initial = g.yaw
		drag(g, 1, other)
		expect(g.walk.y < -.99 and initial != g.yaw, "look and walk")
		var axis = InputEventJoypadMotion.new()
		axis.device = 3
		axis.axis = JOY_AXIS_RIGHT_X
		axis.axis_value = .9
		g._input(axis)
		expect(
			g.touch and c.poll(g, .1, Vector2.ONE, zero, 0., 1., true, true) == zero,
			"touch priority"
		)
		g.hud.buttons["scope"] = Rect2(430, 120, 70, 70)
		finger(g, 4, Vector2(441, 140), true)
		expect(g.scope and g.right_id == 1, "hold aim")
		finger(g, 4, zero, false, true)
		expect(not g.scope and c.scope_id == -1, "cancel aim")
		finger(g, 0, zero, false, true)
		expect(g.walk == zero and g.right_id == 1, "cancel motion")
		finger(g, 1, zero, false)
		g._input(axis)
		expect(not g.touch and g.pad == 3 and g.right_id == -1, "back to pad")
		g.hud.buttons.clear()
	c.values = original
	c.row = 0
	g.pad = previous
	g.touch = touch
	g.change("menu")
	g.setup()
	g.deploy()
	print("CONTROLS ", checks, " errors ", failures)
	return failures
