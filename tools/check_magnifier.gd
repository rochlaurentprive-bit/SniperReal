extends SceneTree
## Hardware-free control paths. Only the touch rectangles are emulated here.
var f = preload("res://check_controls.gd").new()
var errors = []
var checks = 0
var g
var c
var m


func _initialize():
	call_deferred("run")


func expect(ok, why):
	checks += 1
	if not ok and errors.size() < 15:
		errors.append(why)


func press(down, pad = 7):
	var e = InputEventJoypadButton.new()
	e.button_index = JOY_BUTTON_RIGHT_STICK
	e.device = pad
	e.pressed = down
	g._input(e)


func axis(value, hz = 60, lt = 1.):
	return c.poll(g, 1. / hz, Vector2.UP, value, lt, 0., false, false)


func pad_cases():
	c.select_device(g, false, 7)
	press(true)
	expect(not m.clutch, "hip")
	for hz in [24, 30, 60, 90, 120]:
		for dead in c.OPTIONS[2].size():
			c.values[2] = dead
			g.zoom = 6.
			axis(Vector2.ZERO)
			press(true)
			press(false, 9)
			expect(m.clutch, "wrong release")
			var angle = Vector2(g.yaw, g.pitch)
			for i in hz:
				var walk = axis(Vector2.UP, hz)
				expect(walk.y < -.99, "walk")
			expect(is_equal_approx(g.zoom, 9.2), ["rate", hz, g.zoom])
			for i in hz:
				axis(Vector2.UP, hz)
			expect(g.zoom == 10., "upper limit")
			press(false)
			axis(Vector2.DOWN, hz)
			expect(Vector2(g.yaw, g.pitch) == angle and g.zoom == 10., "coast")
			axis(Vector2(.03, .03), hz)
			axis(Vector2(.6, .7), hz)
			expect(Vector2(g.yaw, g.pitch) != angle, "aim returns")
			press(true)
			for i in hz * 2:
				axis(Vector2.DOWN, hz)
			expect(g.zoom == 6., "lower limit")
			axis(Vector2.UP, hz, 0.)
			expect(not g.scope and not m.clutch and g.zoom == 6., "LT released")
			axis(Vector2.ZERO, hz, 0.)
	axis(Vector2.ZERO)
	press(true)
	c.select_device(g, true)
	expect(not m.clutch and not m.returning and not g.scope, "device")


func mobile_cases():
	for left in 2:
		c.values[4] = left
		var p = Vector2(251 if left else 1029, 369)
		var q = p + Vector2.DOWN * 142.
		var aim = Vector2(640, 350)
		g.hud.buttons["zoom"] = Rect2(p - Vector2.ONE * 39, Vector2.ONE * 78)
		g.hud.buttons["scope"] = Rect2(q - Vector2.ONE * 46, Vector2.ONE * 92)
		for hold in 2:
			c.values[6] = hold
			for size in 3:
				c.values[5] = size
				g.zoom = 6
				f.finger(g, 1, aim, true)
				f.finger(g, 2, q, true)
				expect(g.scope, "scope")
				f.finger(g, 3, p, true)
				f.finger(g, 4, p, true)
				f.drag(g, 4, p + Vector2.UP * 200.)
				f.finger(g, 4, p, false)
				expect(g.zoom == 6 and m.owner == 3 and g.right_id == 1, "owner")
				var angle = g.yaw
				f.drag(g, 3, p + Vector2.UP * 94.)
				expect(g.zoom == 8. and g.yaw == angle and m.tracking, "half")
				f.drag(g, 1, aim + Vector2.RIGHT * 20.)
				expect(g.yaw != angle and g.zoom == 8., "simultaneous aim")
				f.finger(g, 3, p, false, true)
				expect(g.zoom == 6. and m.owner < 0, "cancel")
				f.finger(g, 3, p, true)
				f.finger(g, 3, p + Vector2.UP * 5., false)
				expect(g.zoom == 10., "tap")
				f.finger(g, 3, p, true)
				f.drag(g, 3, p + Vector2.DOWN * 230.)
				expect(g.zoom == 6., "bottom")
				f.drag(g, 3, p + Vector2.DOWN * 73.)
				f.finger(g, 3, p + Vector2.DOWN * 73., false)
				expect(g.zoom == 8.5 and m.caption(g.zoom) == "×8,5", "fraction")
				f.finger(g, 3, p, true)
				f.finger(g, 2, q, false)
				if not hold:
					f.finger(g, 2, q, true)
					f.finger(g, 2, q, false)
				f.finger(g, 3, p, false)
				f.finger(g, 1, aim, false)
				expect(
					not g.scope and g.zoom == 8.5 and m.owner < 0 and c.pressed.is_empty(), "close"
				)
	g.scope = true
	m.begin(g, 4, Vector2.ZERO)
	g.action("map")
	expect(g.chart.active and m.owner < 0, "chart")
	g.change("play")
	g.scope = true
	m.begin(g, 5, Vector2.ZERO)
	g.mag = 2
	g.action("reload")
	expect(not g.scope and m.owner < 0 and g.shots == 0, "reload")


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	g.deploy()
	g.change("play")
	c = g.controls
	m = c.magnifier
	pad_cases()
	mobile_cases()
	print("MAGNIFIER ", checks, " checks, errors ", errors)
	await g.finish_recording(0 if errors.is_empty() else 1)
