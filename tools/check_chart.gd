extends "touch_run.gd"
## Isolated exercise. Test the actual event path and sample each turn against
## the collision boxes used in move_player, independently of the route grid.
var checks = 0
var detours = 0
var samples = 0
var routes = 0
var longest = 0
var sheets = 0


func expect(ok, note):
	checks += 1
	if not ok and errors.size() < 18:
		errors.append([g.mission + 1, note])


func pad(button):
	var e = InputEventJoypadButton.new()
	e.device = 3
	e.pressed = true
	e.button_index = button
	g._input(e)
	e.pressed = false
	g._input(e)


func key(code):
	var e = InputEventKey.new()
	e.pressed = true
	e.keycode = code
	g._input(e)


func stick(v):
	var e = InputEventJoypadMotion.new()
	e.device = 3
	e.axis = JOY_AXIS_LEFT_X
	e.axis_value = v
	g._input(e)


func devices():
	var c = g.chart
	pad(JOY_BUTTON_DPAD_UP)
	var initial = c.cursor
	var start = g.pos
	stick(.04)
	g.tick(.1)
	expect(c.cursor == initial and c.active and not g.touch, "dead zone")
	stick(.9)
	for i in 4:
		g.tick(.1)
	expect(c.cursor.x > initial.x + 24 and g.elapsed == 0. and g.pos == start, "pause")
	pad(JOY_BUTTON_RIGHT_SHOULDER)
	expect(c.ratio == 2 and g.lure.owner == -1, "zoom")
	pad(JOY_BUTTON_DPAD_LEFT)
	pad(JOY_BUTTON_A)
	expect(c.pins.has(0) and c.pins[0].x > 10, "stick")
	g.controller(3, false)
	var at = c.cursor
	g.tick(.07)
	expect(c.active and c.cursor == at and c.axis == Vector2.ZERO, "disconnect")
	pad(JOY_BUTTON_Y)
	expect(c.cursor == initial, "center")
	pad(JOY_BUTTON_X)
	expect(c.pins.is_empty(), "erase")
	pad(JOY_BUTTON_B)
	expect(g.state == "play" and not g.controls.armed, "trigger gate")
	g.controls.poll(g, .1, Vector2.ZERO, Vector2.ZERO, 0., 1., false, false)
	expect(g.shots == 0, "held trigger")
	g.change("pause")
	key(KEY_M)
	key(KEY_RIGHT)
	key(KEY_ENTER)
	key(KEY_ESCAPE)
	expect(g.state == "pause" and not c.active and c.pins.get(0) == Vector2i(4, 58), "keys")
	g.action("map")
	g.hud.c = Vector2(640, 360)
	var mid = c.box(g.hud).get_center()
	touch(0, mid - Vector2(60, 0), true)
	touch(1, mid + Vector2(60, 0), true)
	drag(1, Vector2(100, 0))
	expect(c.ratio == 2 and c.cursor.is_zero_approx(), "spread")
	drag(1, Vector2(-100, 0))
	expect(c.ratio == 1, "pinch")
	release(1)
	drag(0, Vector2(4, 5))
	release(0)
	expect(c.cursor.is_zero_approx() and c.fingers.is_empty(), "release")
	g.action("back")
	expect(g.state == "pause" and not c.active, "system back")
	c.erase(g)


func route(destination):
	var c = g.chart
	var t = Time.get_ticks_usec()
	var ok = c.rebuild(g, destination)
	longest = maxi(longest, Time.get_ticks_usec() - t)
	expect(ok, ["route", destination])
	if not ok:
		return
	routes += 1
	if c.path.size() > 2:
		detours += 1
	for i in range(1, c.path.size()):
		var a = c.path[i - 1]
		var b = c.path[i]
		var n = ceili(a.distance_to(b) * 4)
		for j in n + 1:
			var p = a.lerp(b, float(j) / n)
			var step = Vector3(p.x, g.world.height(p.x, p.y) + .64, p.y)
			samples += 1
			for block in g.world.blocks:
				if block.grow(.33).has_point(step):
					expect(false, ["collision", p, destination])
					return


func render(name):
	g.hud.queue_redraw()
	await RenderingServer.frame_post_draw
	var h = g.hud
	var view = Rect2(Vector2.ZERO, Vector2(h.w, h.h))
	expect(view.encloses(g.chart.box(h).grow(29)), "border")
	for button in h.buttons:
		var rect = h.buttons[button]
		expect(view.encloses(rect) and not rect.intersects(g.chart.box(h)), ["bounds", button])
		for other in h.buttons:
			if other != button:
				expect(not rect.intersects(h.buttons[other]), ["overlap", button, other])
	expect(h.buttons.size() == 7, "buttons")
	var dest = OS.get_environment("CAPTURE_DIR")
	expect(root.get_texture().get_image().save_png(dest.path_join(name + ".png")) == OK, "PNG")
	sheets += 1


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or g.mission != 0:
		quit(2)
		return
	var c = g.chart
	var malformed = ConfigFile.new()
	malformed.set_value(
		"campagne",
		"reperes",
		{0: "a", 1: Vector2(1, 1), 2: Vector2i(-196, 1), 25: Vector2i.ZERO, 5: Vector2i(195, -195)}
	)
	c.read(malformed)
	expect(c.pins == {5: Vector2i(195, -195)}, "invalid data")
	c.pins.clear()
	var pictures = "pictures" in g.args
	if pictures:
		await RenderingServer.frame_post_draw
	for m in 25:
		g.change("menu")
		g.mission = m
		g.setup()
		g.deploy()
		g.change("play")
		if m == 0:
			devices()
			g.change("play")
		g.action("map")
		expect(root.disable_3d and c.sheet.get_width() == 1024 and c.region == g.zone, "sheet")
		expect(c.path.is_empty() and not c.pins.has(m), "mission isolation")
		var goal = c.flat(g.target())
		route(goal)
		route(Vector2(-194, 194))
		route(Vector2(194, -194))
		route(-c.flat(g.spawn))
		var building = g.world.blocks[0]
		for b in g.world.blocks:
			if b.size.x * b.size.z > building.size.x * building.size.z:
				building = b
		var interior = c.flat(building.get_center())
		route(interior)
		expect(not c.grid.is_point_solid(c.pins[m]), "snap")
		route(Vector2(-48, -56))
		c.cursor = Vector2(c.pins[m])
		if pictures and m % 5 == 0:
			for format in [Vector2i(1280, 720), Vector2i(1600, 720), Vector2i(1280, 960)]:
				root.size = format
				await process_frame
				if format.x == 1600:
					pad(JOY_BUTTON_RIGHT_SHOULDER)
				elif format.y == 960:
					pad(JOY_BUTTON_RIGHT_SHOULDER)
				else:
					g.controls.select_device(g, true)
				await render("sheet-%02d-%dx%d" % [m + 1, format.x, format.y])
		g.action("resume")
		expect(
			not c.active and g.state == "play" and g.shots == 0 and not root.disable_3d, "resume"
		)
		var old = c.last
		g.pos = g.world.floor_at(g.pos + Vector3(-4, 0, 3))
		c.guide(g)
		expect(c.last != old and c.pins.has(m), "reroute")
		if m % 5 == 4:
			g.pos = g.world.floor_at(Vector3(-48, 0, -56))
			c.guide(g)
			expect(not c.pins.has(m) and c.path.is_empty(), "arrival")
		await process_frame
	expect(detours > 10 and c.pins.size() == 20, "coverage")
	print(
		"CHART checks ",
		checks,
		" routes ",
		routes,
		" detours ",
		detours,
		" sampled ",
		samples,
		" max us ",
		longest,
		" sheets ",
		sheets,
		" errors ",
		errors
	)
	await g.finish_recording(0 if errors.is_empty() else 1)
