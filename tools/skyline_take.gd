extends "touch_run.gd"
## Five four-second deployments. Each starts at the real insertion point.
## In Provence the touch drag lowers the view from the airborne supply crate.


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not g.touch or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	var frames = 0
	var roam = "roam" in g.args
	for id in [0, 5, 10, 15, 20]:
		g.change("menu")
		g.mission = id
		g.setup()
		g.deploy()
		g.change("play")
		var origin = g.pos
		for n in 96:
			if roam:
				# Move across the road, pause for the flypast and walk towards town.
				match n:
					1, 64:
						touch(0, Vector2(153, 514), true)
					3:
						drag(0, Vector2(60 if id in [0, 10, 20] else -42, -53))
					31, 90:
						release(0)
					65:
						drag(0, Vector2(0, -78))
			if n == 2:
				touch(1, Vector2(692, 355), true)
			if n > 2 and n < 34:
				drag(
					1,
					Vector2(
						(g.yaw * 0.16 / .0033) if id == 5 else .16, (g.pitch - .06) * .155 / .0033
					)
				)
			if roam and n >= 34 and n < 88:
				var t = (n - 34) / 54.
				var heading = .19 * smoothstep(0., .77, t)
				drag(
					1, Vector2((g.yaw - heading) * .18, (g.pitch - .08 + .13 * t * t) * .15) / .0033
				)
			if n == (88 if roam else 34):
				release(1)
			g._process(1. / 24.)
			if g.state != "play" or g.audio.solo != g.audio.THEMES[g.zone]:
				errors.append([id, n])
			var still = n in [36, 46, 48, 54, 61, 64, 71, 83]
			if still or "proof" not in g.args:
				await RenderingServer.frame_post_draw
			if still:
				var path = dest.path_join("sky-%03d.png" % frames)
				if root.get_texture().get_image().save_png(path) != OK:
					errors.append("save")
			frames += 1
		if roam:
			var distance = origin.distance_to(g.pos)
			print("ROAM ", id, " ", distance, " m")
			if distance < 4. or not fingers.is_empty():
				errors.append([id, distance, fingers])
		print(
			"REGION ",
			id,
			" score ",
			g.audio.solo,
			" reported ",
			g.barrage.events[0].heard,
			" ",
			g.barrage.events[1].heard
		)
	print("FRONTS ", frames, " errors ", errors)
	g.finish_recording(0 if errors.is_empty() else 1)
