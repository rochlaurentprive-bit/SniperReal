extends "return_take.gd"
## One continuous shot sequence, menu deployment through the handover and
## first objective. Only the test driver supplies steering and touch gestures.
const KEY = [
	12,
	24,
	37,
	46,
	57,
	65,
	90,
	103,
	117,
	125,
	143,
	155,
	167,
	178,
	185,
	190,
	193,
	196,
	201,
	211,
	221,
	232,
	242,
	248,
	255,
	261,
	264,
	268,
	270,
	276,
	284,
	300,
	322
]


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not g.touch or g.mission != 0 or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	g.deploy()
	g.tips = false
	var start = -1
	var fire = -1
	for n in 336:
		if start >= 0 and n >= start + 35 and n < 332:
			drive(n - start - 35)
		if n == 332:
			release(0)
			release(1)
		g._process(1. / 24.)
		if start < 0 and g.state == "play":
			start = n
			if g.elapsed != 0. or g.cinema.opening != null:
				errors.append("handover")
		if fire < 0 and g.shots > 0:
			fire = n
		if n in KEY or "proof" not in g.args or n in [0, 192, 236, 251, 270, 278]:
			await RenderingServer.frame_post_draw
		if n in KEY:
			var path = dest.path_join("dawn-%03d.png" % n)
			if root.get_texture().get_image().save_png(path) != OK:
				errors.append("save")
	if (
		start not in [191, 192]
		or g.state != "play"
		or g.shots != 1
		or g.stage != 1
		or not fingers.is_empty()
		or g.pos.distance_to(g.spawn) < 9.
		or g.barrage.masked_shots != 1
	):
		errors.append([start, g.state, g.stage, g.shots, fingers, g.pos, g.barrage.masked_shots])
	print(
		"DAWN ",
		start,
		" shot ",
		fire,
		" touches ",
		actions,
		" distance ",
		g.pos.distance_to(g.spawn),
		" errors ",
		errors
	)
	await g.finish_recording(0 if errors.is_empty() else 1)
