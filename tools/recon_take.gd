extends "air_watch.gd"
## Follow the second aircraft, inspect the report, then return to the road.
## All steering and touch injection are confined to this test driver.
const REPORT = [132, 153, 176, 188, 205, 218, 229, 241, 258, 275, 286, 294, 308, 322]


func inspect(n):
	if n in [155, 184, 221, 242, 256, 287, 311]:
		release(3)
	match n:
		110:
			touch(0, Vector2(154, 526), true)
		111:
			drag(0, Vector2(-87, -10))
		140:
			release(0)
			print("ROAD ", g.pos)
		154:
			tap("map")
		183:
			tap("plus")
		220:
			tap("resume")
		226:
			touch(1, Vector2(708, 340), true)
		241, 310:
			tap("scope")
		255:
			tap("hold")
		286:
			tap("fire")
		306:
			release(1)
	if n > 226 and n < 286:
		var delta = g.target() - g.cam.position
		pan(
			wrapf(g.yaw - atan2(-delta.x, -delta.z), -PI, PI),
			g.pitch - atan2(delta.y, Vector2(delta.x, delta.z).length()),
			.26
		)


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not g.touch or g.mission != 0 or not dest.is_absolute_path():
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.tips = false
	var maps = 0
	var ticks = 0
	var received = -1
	for n in 336:
		if n <= 151:
			follow(n)
		inspect(n)
		g._process(1. / 24.)
		if g.recon.tracking > 0.:
			ticks += 1
		if received < 0 and g.recon.complete():
			received = n
		if g.chart.active:
			maps += 1
			if g.chart.ratio != (2. if n < 183 else 4.):
				errors.append("map zoom")
		if (
			n in STILLS
			or n in REPORT
			or "proof" not in g.args
			or n in [0, 41, 49, 70, 96, 154, 183, 220, 254]
		):
			await RenderingServer.frame_post_draw
		if n in STILLS or n in REPORT:
			if root.get_texture().get_image().save_png(dest.path_join("recon-%03d.png" % n)) != OK:
				errors.append("save")
	if (
		g.state != "play"
		or g.shots != 1
		or g.stage != 1
		or g.scope
		or not fingers.is_empty()
		or maps != 66
		or received < 0
		or ticks != 11
		or g.recon.contacts.size() != 3
	):
		errors.append(
			[
				g.state,
				g.stage,
				g.shots,
				g.scope,
				fingers,
				maps,
				received,
				ticks,
				g.recon.contacts.size()
			]
		)
	print(
		"REPORT ",
		received,
		" map ",
		maps,
		" touch ",
		actions,
		" shot ",
		g.shots,
		" stage ",
		g.stage,
		" errors ",
		errors
	)
	await g.finish_recording(0 if errors.is_empty() else 1)
