extends "return_take.gd"
## Plan an approach and complete the opening operation by touch alone.
const LEAD = 120
const FRAMES = 360
const WITNESS = [6, 25, 50, 80, 101, 123, 156, 162, 185, 210, 248, 275, 301, 325, 344]


func plot(n):
	match n:
		12:
			tap("map")
		13, 41, 64, 86, 113:
			release(3)
		40, 63:
			tap("plus")
		52:
			touch(2, g.chart.screen(g.hud, Vector2(-14, 49)), true)
		58, 82:
			release(2)
		74:
			touch(2, g.chart.screen(g.hud, Vector2(-26, 41)), true)
		85:
			tap("place")
		112:
			tap("resume")
	if n in range(75, 82):
		drag(2, Vector2(-3, -2.))


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not g.touch or g.mission != 0 or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.tips = false
	var start = g.pos
	for n in FRAMES:
		if n < LEAD:
			plot(n)
		else:
			drive(n - LEAD)
		var old = g.pos
		g._process(1. / 24.)
		distance += old.distance_to(g.pos)
		if n in [40, 85, 110, 114, 181, 296]:
			print(
				"STEP ",
				n,
				" ",
				g.state,
				" marks ",
				g.chart.pins,
				" route ",
				g.chart.path,
				" pos ",
				g.pos
			)
		if n >= 12 and n < 112:
			if not is_equal_approx(g.elapsed, .5) or not g.chart.active or g.pos != start:
				errors.append(["pause", n, g.elapsed])
		if n == 114 and not g.chart.pins.has(0):
			errors.append("waypoint")
		if won < 0 and g.state == "win":
			won = n - LEAD
		if (
			"proof" not in g.args
			or n in WITNESS
			or n in [0, 11, 39, 51, 62, 73, 84, 111, 132, 144, 161, 171, 175, 178]
		):
			await RenderingServer.frame_post_draw
		if n in WITNESS:
			if root.get_texture().get_image().save_png(dest.path_join("chart-%03d.png" % n)) != OK:
				errors.append("png")
	if (
		g.state != "win"
		or won < 0
		or g.shots != 1
		or g.downs != 1
		or g.chart.pins.has(0)
		or not fingers.is_empty()
	):
		errors.append([g.state, won, g.shots, g.downs, g.chart.pins, fingers])
	print("CHART ", actions, " events, ", distance, " m, victory ", won + LEAD, " errors ", errors)
	await g.finish_recording(0 if errors.is_empty() else 1)
