extends SceneTree
## Check the live transition, including out-of-order completion and all four front boundaries.
var g
var errors = []
var poses = 0
var minimum = 999.
var skips = 0
var boundaries = 0


func _initialize():
	call_deferred("run")


func pad(button):
	var event = InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = true
	g._input(event)


func expect(ok, detail):
	if not ok and errors.size() < 20:
		errors.append([g.mission + 1, detail])


func win(index):
	g.change("menu")
	g.mission = index
	g.setup()
	g.deploy()
	g.change("play")
	g.stage = g.route.size() - 1
	g.pos = g.world.floor_at(g.target())
	g.cam.position = g.pos + Vector3.UP * 1.65
	g.elapsed = 70. + index
	g.objectives(4.1)
	expect(g.state == "win" and g.ending.active and index in g.cleared, "victory")


func inspect(index):
	var end = g.ending
	var origin = g.pos
	var time = g.elapsed
	var planes = end.aircraft.duplicate()
	var closest = 999.
	var gap = 999.
	var previous = null
	for frame in int(end.DURATION * 60.):
		g.phase = frame / 60.
		end.advance(g)
		poses += 1
		for node in [g.cam, planes[0], planes[1]]:
			var eye = node.global_position
			closest = minf(closest, eye.y - g.world.height(eye.x, eye.z))
			expect(
				eye.is_finite() and maxf(absf(eye.x), absf(eye.z)) < 297., ["bounds", frame, eye]
			)
		gap = minf(gap, planes[0].position.distance_to(planes[1].position))
		var p = planes[0].global_position
		expect(g.cam.is_position_in_frustum(p), ["off screen", frame])
		if previous != null and frame != int(end.CUT * 60.):
			expect(previous.distance_to(g.cam.position) < 1.4, ["jump", frame])
		previous = g.cam.position
	minimum = minf(minimum, closest)
	expect(closest > 20., ["clearance", closest])
	expect(gap > 13., "overlap")
	expect(g.elapsed == time and g.pos == origin, "time")
	g._process(.04)
	expect(not end.active and not is_instance_valid(planes[0]) and end.motors.is_empty(), "cleanup")
	expect(g.state == "win" and g.elapsed == time, "report")
	pad(JOY_BUTTON_BACK)
	expect(g.album.page == index, "album")
	pad(JOY_BUTTON_B)
	expect(g.album.page == -1 and g.state == "win", "back")
	var saved = g.record.best.duplicate()
	pad(JOY_BUTTON_Y)
	expect(g.ending.active and g.phase == 0., "replay")
	g._process(.47)
	pad(JOY_BUTTON_START)
	expect(
		not g.ending.active and g.elapsed == time and g.record.best == saved and g.state == "win",
		"replay skip"
	)
	var file = ConfigFile.new()
	g.store_progress(file)
	var next = g.record.next_open(index, g.cleared)
	expect(file.get_value("campagne", "next") == next, "save")
	pad(JOY_BUTTON_A)
	if index < 24:
		expect(
			g.state == "intro" and g.mission == index + 1 and g.zone == int((index + 1) / 5), "next"
		)
		if index % 5 == 4:
			boundaries += 1
		pad(JOY_BUTTON_A)
		expect(
			g.state == "play" and g.elapsed == 0. and g.shots == 0 and g.hp == 100 and g.stage == 0,
			"deploy"
		)
	else:
		expect(g.state == "menu" and g.cleared.size() == 25, "finale")


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for i in 25:
		win(i)
		inspect(i)
		await process_frame
	# All wins are now replays. Each skip must stop on the report only.
	for i in 25:
		for t in [.29, 3.2, 6.55]:
			win(i)
			g._process(t)
			pad(JOY_BUTTON_A if t < 3. else JOY_BUTTON_B)
			expect(
				(
					g.state == "win"
					and not g.ending.active
					and not is_instance_valid(g.ending.formation)
					and g.ending.motors.is_empty()
				),
				"skip"
			)
			skips += 1
			await process_frame
	g.cleared = [0, 1, 3, 4]
	win(24)
	pad(JOY_BUTTON_A)
	pad(JOY_BUTTON_A)
	expect(g.mission == 2 and g.state == "intro", "wrap to first incomplete")
	print(
		"ENDINGS ",
		poses,
		" poses, minimum ",
		minimum,
		" m, ",
		skips,
		" skips ",
		boundaries,
		" changes, failures ",
		errors
	)
	await g.finish_recording(0 if errors.is_empty() else 1)
