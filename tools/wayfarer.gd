extends "check_chart.gd"
## A simulated pad places a waypoint behind the lorry. The harness translates
## the guidance arrow into stick deflections. No position or camera assignments.
const RATE = 24.
const COUNT = 336
const WITNESS = [5, 30, 52, 84, 101, 126, 150, 177, 212, 245, 265, 288, 320]
var arrival = -1
var distance = 0.
var turns = 0


func button_run(n):
	match n:
		10:
			pad(JOY_BUTTON_DPAD_UP)
		24, 32:
			pad(JOY_BUTTON_RIGHT_SHOULDER)
		70:
			pad(JOY_BUTTON_A)
			turns = g.chart.path.size() - 2
			print("COURSE ", g.chart.path)
			expect(turns >= 1, "detour")
		94:
			pad(JOY_BUTTON_START)
	if n >= 34 and n < 66:
		pad(JOY_BUTTON_DPAD_UP)
	if n >= 46 and n < 58:
		pad(JOY_BUTTON_DPAD_RIGHT)


func walk(n):
	var move = Vector2.ZERO
	var look = Vector2.ZERO
	var c = g.chart
	if c.path.size() >= 2:
		var local = (c.path[1] - c.flat(g.pos)).rotated(g.yaw)
		var angle = Vector2.UP.angle_to(local)
		look.x = clampf(angle * 2.5, -.86, .86)
		look.y = clampf((g.pitch + .065) * 3., -.75, .75)
		move = local.normalized()
	else:
		if arrival < 0:
			arrival = n
		look = Vector2(-.57, -.23)
	g.walk = g.controls.poll(g, 1. / RATE, move, look, 0., 0., false, false)


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or g.mission != 10 or not dest.is_absolute_path():
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.tips = false
	for n in COUNT:
		if n < 95:
			button_run(n)
		else:
			walk(n)
		var old = g.pos
		g._process(1. / RATE)
		distance += old.distance_to(g.pos)
		if n % 40 == 0:
			print(n, " ", g.state, " ", g.pos, " ", g.chart.path)
		if not "proof" in g.args:
			await RenderingServer.frame_post_draw
			if (
				n in WITNESS
				and (
					root.get_texture().get_image().save_png(dest.path_join("trail-%03d.png" % n))
					!= OK
				)
			):
				errors.append("storage")
	expect(arrival > 94 and g.chart.pins.is_empty(), "arrival")
	expect(g.state == "play" and g.shots == 0 and distance > 31., "walk")
	print("TRAIL ", distance, " m, turns ", turns, ", arrival ", arrival, " errors ", errors)
	await g.finish_recording(0 if errors.is_empty() else 1)
