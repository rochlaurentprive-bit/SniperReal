extends "check_courier.gd"


## Review the actual ending at five exits. The fixture isolates the final
## objective. The separate escort_run driver plays through mission 02.
func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	var dest = OS.get_environment("CAPTURE_DIR")
	if not g.exercise or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	g.economy = "eco" in g.args
	var film = "signals" in g.args
	var pilot = "pilot" in g.args
	var frames = (
		[9, 18, 21, 25, 33, 45, 60, 70, 92, 114, 144, 170] if pilot else [18, 36, 59, 89, 121, 172]
	)
	if film or g.economy:
		frames = [10, 19, 26, 35, 45, 58]
		if g.economy:
			frames.append_array([84, 172])
	var frame = 0
	for region in 1 if pilot else 5:
		var c = start(region * 5 + 1)
		g.stage = g.route.size() - 1
		var p = g.target()
		place(g.world.floor_at(p))
		c.mode = c.FOLLOW
		var direction = Vector3(-3.95, 0, -5.45)
		c.body.position = g.world.floor_at(p + direction)
		print(
			"EXIT ",
			region,
			" initial distance ",
			p.distance_to(c.body.position),
			" clear ",
			g.clear_path(p + Vector3.UP * .65, c.body.position + Vector3.UP)
		)
		if (
			p.distance_to(c.body.position) > 7.
			or not g.clear_path(p + Vector3.UP * .65, c.body.position + Vector3.UP)
		):
			c.body.position = g.world.floor_at(p + direction.normalized() * 4.2)
		g.hold_time = 4.
		g.objectives(1. / 24.)
		if not c.solved or not g.ending.signal_shot or g.ending.signal_shot.reduced != g.economy:
			print("No shot ", region, c.solved, g.state)
			await g.finish_recording(3)
			return
		if "probe" in g.args:
			continue
		var length = (65 if region < 4 else 100) if film else 175
		if film and region == 4:
			frames.append_array([68, 84])
		for n in length:
			g._process(1. / 24.)
			if film or n in frames:
				await RenderingServer.frame_post_draw
			if n in frames:
				var file = dest.path_join("front-%d-%03d.png" % [region, n])
				if film:
					file = dest.path_join("signal-%03d.png" % frame)
				if root.get_texture().get_image().save_png(file) != OK:
					issues.append(file)
			frame += 1
		print("REGION ", region, " checks ", frames.size(), " errors ", issues)
	g.change("menu")
	await g.finish_recording(0 if issues.is_empty() else 1)
