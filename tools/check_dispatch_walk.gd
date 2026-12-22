extends "check_courier.gd"
## Follow the paths in the offline handbook with a simulated controller.
## Start with all shortcuts unlocked, keep the guards and failure rules active.
var controller = preload("res://check_controls.gd").new()
var quiet = false
var frames = 0
var flights = [0, 0]
var alerts = [0, 0]
var dt = 1. / 15.


func approach(points):
	var todo = points.duplicate(true)
	var basket = g.dispatch.spot
	var aim = basket + Vector3.UP * .74
	if quiet:
		controller.button(g, 3, JOY_BUTTON_B)
	for frame in 1200:
		if g.state != "play" or g.dispatch.sent:
			break
		var here = Vector2(g.pos.x, g.pos.z)
		while todo.size() > 1 and here.distance_to(Vector2(todo[0][0], todo[0][1])) < .54:
			todo.pop_front()
		var delta = aim - g.cam.position
		var angle = Vector2(
			wrapf(g.yaw - atan2(-delta.x, -delta.z), -PI, PI),
			g.pitch - atan2(delta.y, Vector2(delta.x, delta.z).length())
		)
		var strength = pow(minf(1., angle.length() * .45 / (dt * 2.35)), 1. / 1.8)
		var look = angle.normalized() * lerpf(g.controls.option(2), 1., strength)
		var dist = here.distance_to(Vector2(basket.x, basket.z))
		var motion = Vector2.ZERO
		if dist > 1.63:
			motion = (Vector2(todo[0][0], todo[0][1]) - here).normalized().rotated(g.yaw)
		elif not g.crouch:
			controller.button(g, 3, JOY_BUTTON_B)
		g.walk = g.controls.poll(g, dt, motion, look, 0., 0., false, not quiet and dist > 4.)
		g._process(dt)
		frames += 1


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	g.tips = false
	g.record.letters = range(25)
	var input = OS.get_environment("POST_PATHS")
	var routes = JSON.parse_string(FileAccess.get_file_as_string(input))
	if not routes is Array or routes.size() != 25:
		quit(3)
		return
	var dir = OS.get_environment("CAPTURE_DIR")
	var csv
	quiet = "quiet" in g.args
	if dir != "":
		csv = FileAccess.open(
			dir.path_join("discret.csv" if quiet else "course.csv"), FileAccess.WRITE
		)
		csv.store_line("Mission,Départ bis,Envoi,Contacts,Vie,Secondes")
	for index in 25:
		for mode in 2:
			g.dispatch.selected = -1
			g.change("menu")
			g.mission = index
			g.setup()
			g.controls.select_device(g, false, 3)
			if mode:
				controller.button(g, 3, JOY_BUTTON_RIGHT_STICK)
			controller.button(g, 3, JOY_BUTTON_A)
			controller.button(g, 3, JOY_BUTTON_A)
			expect(
				(
					g.state == "play"
					and g.pos == (g.dispatch.normal if mode == 0 else g.dispatch.flank)
				),
				"spawn"
			)
			approach(routes[index][mode])
			expect(g.shots == 0 and g.record.letters.size() == 25, "inputs")
			if g.dispatch.sent:
				flights[mode] += 1
			if g.patrol.contacts > 0:
				alerts[mode] += 1
			if csv:
				csv.store_csv_line(
					[
						str(index + 1),
						str(mode),
						str(int(g.dispatch.sent)),
						str(g.patrol.contacts),
						str(maxi(0, roundi(g.hp))),
						str(snappedf(g.elapsed, .1))
					]
				)
			print(
				"WALK ",
				index + 1,
				" ",
				mode,
				" ",
				g.state,
				" sent ",
				g.dispatch.sent,
				" hp ",
				g.hp,
				" at ",
				g.pos,
				" time ",
				g.elapsed
			)
			expect(g.dispatch.sent or g.state == "lost", ["stalled", mode, g.pos])
			await process_frame
	if csv:
		csv.close()
	if not quiet:
		expect(flights == [25, 25], "access")
	print("ACCESS ", frames, " ticks, arrivals ", flights, ", alerts ", alerts, " issues ", issues)
	await g.finish_recording(0 if issues.is_empty() else 1)
