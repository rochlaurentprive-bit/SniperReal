extends SceneTree
## Render controls with actual HUD hitboxes. Use -- exercise 10 touch.
var g
var problems = []
var layouts = 0
var markers = 0
var gestures = 0
var zoom_gestures = 0
var leans = 0
var closures = 0
var readings = 0
var output


func _initialize():
	call_deferred("check")


func tap(key):
	if not g.hud.buttons.has(key):
		problems.append(["missing", key])
		return
	var finger = InputEventScreenTouch.new()
	finger.position = g.hud.buttons[key].get_center()
	finger.index = 7
	finger.pressed = true
	g._input(finger)
	finger.pressed = false
	g._input(finger)


func redraw(name = ""):
	g.hud.queue_redraw()
	await RenderingServer.frame_post_draw
	if (
		name != ""
		and root.get_texture().get_image().save_png(output.path_join(name + ".png")) != OK
	):
		problems.append(["storage", name])
	var buttons = g.hud.buttons
	var viewport = Rect2(Vector2.ZERO, Vector2(g.hud.w, g.hud.h))
	for key in buttons:
		if not viewport.encloses(buttons[key]):
			problems.append(["clipped", key])
		for other in buttons:
			if other != key and buttons[key].intersects(buttons[other]):
				problems.append(["overlap", key, other])


func try_dial():
	var ctrl = g.controls
	var p = g.hud.buttons["zoom"].get_center()
	var events = preload("res://check_controls.gd").new()
	var start = g.zoom
	g.zoom = 6.
	events.finger(g, 5, p, true)
	var end = p + Vector2.UP * 115.
	events.drag(g, 5, end)
	events.finger(g, 5, end, false)
	if not is_equal_approx(g.zoom, 8.5) or ctrl.magnifier.owner >= 0:
		problems.append(["dial", layouts, g.zoom])
	tap("zoom")
	if g.zoom != 6 or not g.scope or g.shots:
		problems.append(["quick swap", layouts])
	tap("zoom")
	if g.zoom != 10 or not ctrl.pressed.is_empty():
		problems.append(["zoom release", layouts])
	zoom_gestures += 3
	g.zoom = start


func try_trigger():
	var ctrl = g.controls
	var t = ctrl.trigger
	var p = g.hud.buttons["fire"].get_center()
	var events = preload("res://check_controls.gd").new()
	for mode in [1, 2]:
		ctrl.values[8] = mode
		events.finger(g, 5, p, true)
		if t.owner != 5 or not t.fine():
			problems.append(["capture", layouts, mode])
		var beyond = p + Vector2.DOWN * (t.CANCEL * ctrl.option(5) + 2.)
		events.drag(g, 5, beyond)
		events.finger(g, 5, p, false)
		if t.pending or t.owner != -1 or g.shots > 0:
			problems.append(["abort", layouts, mode])
		events.finger(g, 5, p, true)
		events.finger(g, 5, p, false)
		if not t.pending:
			problems.append(["release", layouts, mode])
		t.reset()
		gestures += 2
	ctrl.values[8] = 0


func check_lean():
	var ctrl = g.controls
	var buttons = g.hud.buttons
	var stick = g.hud.joystick_position()
	var width = 75. * ctrl.option(5) + 6.
	var joystick = Rect2(stick - Vector2.ONE * width, Vector2.ONE * width * 2.)
	var previous = 0.
	for side in [-1, 1]:
		var key = "lean_left" if side < 0 else "lean_right"
		if not buttons.has(key):
			problems.append(["absent", layouts, key])
			continue
		var rect = buttons[key]
		var x = rect.get_center().x
		if x <= previous or (x > g.hud.w * .5) != ctrl.option(4):
			problems.append(["direction", layouts, key])
		if rect.intersects(joystick) or minf(rect.size.x, rect.size.y) < 60.:
			problems.append(["thumb reach", layouts, key])
		previous = x
		var before = g.scope
		tap(key)
		if ctrl.lean.side != side or g.scope != before:
			problems.append(["press", layouts, key])
		tap(key)
		if ctrl.lean.side or g.shots > 0 or not ctrl.pressed.is_empty():
			problems.append(["release", layouts, key])
		leans += 2


func try_compass(snapshot):
	var original = g.hud.buttons["reload"]
	if g.hud.feed_prompt() != "BOUSSOLE":
		problems.append(["compass prompt", layouts])
	tap("reload")
	for i in 15:
		g.elapsed += 1. / 24.
		g.present_weapon(1. / 24., 0.)
	await redraw("boussole-" + snapshot if snapshot else "")
	if (
		g.hud.feed_prompt() != "RANGER"
		or g.gun.compass.progress != 1.
		or g.hud.buttons["reload"] != original
	):
		problems.append(["bearing", layouts])
	tap("reload")
	for i in 10:
		g.present_weapon(1. / 24., 0.)
	if g.gun.compass.progress != 0. or g.mag != 5 or g.reserve != 30 or g.controls.pressed:
		problems.append(["stow", layouts])
	readings += 1


func try_reload():
	var original = g.hud.buttons["reload"]
	g.mag = 2
	g.reserve = 30
	tap("reload")
	g.advance_weapon(.96)
	g.present_weapon(.04, 0.)
	await redraw()
	if g.hud.feed_prompt() != "FERMER" or g.hud.buttons["reload"] != original:
		problems.append(["reload", layouts])
	var meter = Rect2(g.hud.w - 262., g.hud.h - 120., 205., 39.)
	for key in g.hud.buttons:
		if meter.intersects(g.hud.buttons[key]):
			problems.append(["meter overlap", layouts, key])
	var before = g.gun.glove.transform
	tap("reload")
	g.present_weapon(0., 0.)
	if g.feed_count != 1 or not g.gun.glove.transform.is_equal_approx(before):
		problems.append(["catch", layouts])
	g.advance_weapon(.54)
	g.present_weapon(.04, 0.)
	await redraw()
	if g.hud.feed_prompt() != "FERMETURE" or g.hud.buttons["reload"] != original:
		problems.append(["closing", layouts])
	g.advance_weapon(.6)
	g.present_weapon(.04, 0.)
	if g.reload_time > 0. or g.mag != 3 or g.reserve != 29 or g.controls.pressed:
		problems.append(["release", layouts])
	g.mag = 5
	g.reserve = 30
	closures += 1


func check():
	output = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not DirAccess.dir_exists_absolute(output):
		quit(2)
		return
	await redraw("menu")
	tap("controls")
	await redraw("commandes")
	tap("opt_8_1")
	await redraw("detente")
	if g.controls.option(8) != .5:
		problems.append("trigger")
	tap("opt_4_1")
	tap("opt_5_1")
	if not g.controls.option(4) or g.controls.option(5) < 1.1:
		problems.append("adjust")
	tap("defaults")
	if g.controls.option(8) != 1.:
		problems.append("defaults")
	tap("controls")
	await redraw()
	tap("accept")
	await redraw()
	tap("accept")
	g._process(.1)
	if g.state != "play":
		problems.append("deployment")
	for format in [Vector2i(1280, 720), Vector2i(1600, 720), Vector2i(1280, 960)]:
		root.size = format
		await process_frame
		for left in 2:
			for size in 3:
				g.controls.values[4] = left
				g.controls.values[5] = size
				for scope in 2:
					g.scope = bool(scope)
					g.ads = float(scope)
					g.present_weapon(.25, 0.)
					var name = ""
					if size == 1 and format.x == 1280 and format.y == 720:
						name = "jeu-%d-%d" % [left, scope]
					await redraw(name)
					check_lean()
					if g.hud.w != format.x or g.hud.h != format.y:
						problems.append(["viewport", format, g.hud.w, g.hud.h])
					if scope:
						try_dial()
						try_trigger()
					if not scope:
						await try_compass(name)
						await try_reload()
						var hud = g.hud
						var excluded = hud.marker_exclusions()
						for col in 21:
							for row in 15:
								var point = Vector2(hud.w * col / 20., hud.h * row / 14.)
								var marker = hud.safe_marker(point, excluded)
								var box = Rect2(marker - Vector2(36., 44.), Vector2(72., 68.))
								if not hud.free_marker(marker, excluded):
									problems.append(["unsafe", marker])
								for rect in hud.buttons.values():
									if box.intersects(rect):
										problems.append(["button", marker])
								markers += 1
					var x = g.hud.buttons["fire"].get_center().x
					if (x < g.hud.w * .5) != bool(left):
						problems.append("mirror")
					layouts += 1
		print("MARKERS ", markers)
		print("VIEWPORT ", g.hud.w, " ", g.hud.h)
	root.size = Vector2i(1280, 720)
	await process_frame
	tap("back")
	await redraw("pause")
	tap("controls")
	await redraw()
	tap("controls")
	if g.state != "pause" or g.controls.editing:
		problems.append("pause")
	print("TOUCH BEARINGS ", readings)
	print("TOUCH CLOSURES ", closures)
	print("TRIGGER GESTURES ", gestures)
	print("ZOOM GESTURES ", zoom_gestures)
	print("LEAN GESTURES ", leans)
	print("TOUCH LAYOUTS ", layouts, " problems ", problems)
	if problems.is_empty():
		g.finish_recording()
	else:
		quit(1)
