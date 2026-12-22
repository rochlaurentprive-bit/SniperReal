extends SceneTree
## Hardware-free checks for final camera pose, trigger hysteresis and cancellation.
var g
var c
var t
var problems = []
var checks = 0
var f = preload("res://check_controls.gd").new()
var fire
var lens
var thumb
var look_area


func _initialize():
	call_deferred("run")


func expect(ok, context):
	checks += 1
	if not ok and problems.size() < 15:
		problems.append([g.mission, context])


func fresh(mobile):
	var width = g.get_viewport().get_visible_rect().size.x
	fire = Vector2(105 if c.option(4) else width - 105, 475)
	lens = Vector2(251 if c.option(4) else width - 251, 511)
	thumb = Vector2(width - 154 if c.option(4) else 154, 473)
	look_area = Vector2(width * .5, 381)
	g.deploy()
	g.change("play")
	c.select_device(g, mobile, -1 if mobile else 7)
	g.hud.buttons["fire"] = Rect2(fire - Vector2(51, 51), Vector2(102, 102))
	g.hud.buttons["scope"] = Rect2(lens - Vector2(45, 45), Vector2(90, 90))


func poll(rt, lt = 1., stick = Vector2.ZERO, dt = .016):
	c.poll(g, dt, Vector2.ZERO, stick, lt, rt, false, false)


func touch_cases():
	fresh(true)
	g.scope = true
	for size in 3:
		c.values[5] = size
		f.finger(g, 0, thumb, true)
		f.finger(g, 1, look_area, true)
		f.finger(g, 2, fire, true)
		f.finger(g, 3, fire, true)
		f.finger(g, 3, fire, false)
		expect(t.owner == 2 and t.fine() and g.right_id == 1 and g.left_id == 0, "ownership")
		f.drag(g, 0, thumb + Vector2.UP * 181)
		expect(g.walk.y < -.98, "movement")
		var down = fire + Vector2.DOWN * t.CANCEL * c.option(5)
		f.drag(g, 2, down - Vector2.DOWN * 2)
		expect(t.fine(), "inside")
		f.drag(g, 2, down + Vector2.DOWN * 2)
		f.drag(g, 2, fire)
		expect(t.canceled and not t.fine(), "latched")
		f.finger(g, 2, fire, false)
		f.finger(g, 0, Vector2.ZERO, false)
		f.finger(g, 1, Vector2.ZERO, false)
		t.commit(g)
		expect(g.shots == 0 and not t.pending, "abort")
	f.finger(g, 2, fire, true)
	f.finger(g, 2, fire, false, true)
	t.commit(g)
	expect(g.shots == 0 and not t.pending, "android canceled")
	f.finger(g, 2, fire, true)
	f.finger(g, 2, fire + Vector2.DOWN * 150, false)
	t.commit(g)
	expect(g.shots == 0, "coalesced cancel")
	f.finger(g, 2, fire, true)
	f.finger(g, 2, fire, false)
	g.change("pause")
	g.change("play")
	t.commit(g)
	expect(g.shots == 0 and t.owner == -1, "pause during release")
	c.values[6] = 1
	g.hud.buttons["scope"] = Rect2(lens - Vector2(45, 45), Vector2(90, 90))
	g.hud.buttons["fire"] = Rect2(fire - Vector2(51, 51), Vector2(102, 102))
	f.finger(g, 4, lens, true)
	f.finger(g, 2, fire, true)
	expect(g.scope and t.fine(), "scope hold")
	f.finger(g, 4, lens, false)
	f.finger(g, 2, fire, false)
	t.commit(g)
	expect(g.shots == 0 and not g.scope, "scope first")
	g.scope = true
	f.finger(g, 2, fire, true)
	c.select_device(g, false, 7)
	f.finger(g, 2, fire, false)
	t.commit(g)
	expect(g.shots == 0 and not g.touch, "handover")
	c.select_device(g, true)
	g.scope = true
	f.finger(g, 2, fire, true)
	f.drag(g, 2, fire + Vector2(13, -6))
	f.finger(g, 2, fire, false)
	expect(t.pending and g.shots == 0, "wait for camera")
	g.tick(1. / 60.)
	expect(g.shots == 1 and not t.pending, "dispatch")
	f.finger(g, 2, fire, true)
	g.cool = 0.
	f.finger(g, 2, fire, false)
	t.commit(g)
	expect(g.shots == 1, "no buffered shot")
	f.finger(g, 2, fire, true)
	g.reload_gun()
	f.finger(g, 2, fire, false)
	t.commit(g)
	expect(g.shots == 1 and not t.fine(), "reload")
	c.values[6] = 0


func pad_cases():
	fresh(false)
	poll(1.)
	expect(not t.pending, "fully depressed at start")
	poll(0.)
	for value in [.24, .5, .81, .18, .79]:
		poll(value)
		expect(t.staged and g.shots == 0 and not t.pending, "stage")
	poll(.52, 0.)
	poll(1., 0.)
	expect(g.shots == 0 and not c.armed, "LT first")
	poll(0.)
	poll(.65)
	g.controller(7, false)
	expect(g.state == "pause" and not c.armed and not t.staged, "disconnect")
	g.change("play")
	c.select_device(g, false, 7)
	poll(1.)
	t.commit(g)
	expect(g.shots == 0, "reconnect")
	poll(0.)
	poll(.4)
	poll(.85)
	g.tick(.016)
	expect(g.shots == 1, "break")
	g.cool = 0.
	for value in [1., .7, .19, .87]:
		poll(value)
		t.commit(g)
		expect(g.shots == 1, "bounce")
	poll(.12)
	poll(1.)
	t.commit(g)
	expect(g.shots == 2, "digital trigger")


func sensitivity():
	fresh(false)
	for hz in [24, 30, 60, 90, 120]:
		for mag in [6, 10]:
			g.ads = 1.
			g.cam.fov = 54. / mag
			var optical = tan(deg_to_rad(27. / mag)) / tan(deg_to_rad(27.))
			for mode in [1, 2]:
				c.values[8] = mode
				poll(0.)
				g.yaw = 0.
				for n in hz:
					poll(.5, 1., Vector2.RIGHT, 1. / hz)
				var expected = optical * c.option(1) * c.option(8)
				expect(absf(g.yaw + expected * 2.35) < .00001, [hz, mag, mode, "stick"])
				c.select_device(g, true)
				g.scope = true
				g.yaw = 0.
				f.finger(g, 2, fire, true)
				f.drag(g, 2, fire + Vector2(13, -6))
				expect(absf(g.yaw + expected * 13 * .0033) < .000001, [hz, mag, mode, "touch"])
				f.finger(g, 2, fire, false, true)
				c.select_device(g, false, 7)


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	g.testing = true
	c = g.controls
	t = c.trigger
	var cfg = ConfigFile.new()
	c.read(cfg)
	expect(c.option(8) == 1., "legacy")
	cfg.set_value("commandes", "trigger_scale", "invalid")
	c.read(cfg)
	expect(c.option(8) == 1., "invalid")
	for i in 25:
		g.change("menu")
		g.mission = i
		g.setup()
		c.values[8] = 1 + i % 2
		c.values[4] = i % 2
		touch_cases()
		pad_cases()
		if i % 5 == 0:
			sensitivity()
		await process_frame
	print("TRIGGER ", checks, " checks, 25 missions, 5 rates, issues ", problems)
	await g.finish_recording(0 if problems.is_empty() else 1)
