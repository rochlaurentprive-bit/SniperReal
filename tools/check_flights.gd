extends SceneTree
## Sample at 60 Hz including the handover. The camera centre is tested
## against solid objects. Foliage and the frame edges need visual review.


func _initialize():
	call_deferred("check")


func check():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	var errors = []
	var poses = 0
	var jumps = 0
	for index in 25:
		g.change("menu")
		g.mission = index
		g.setup()
		g.deploy()
		var guard = g.enemies[3 * g.site()].body
		var start = guard.position
		for frame in int(g.Cinema.DURATION * 60.) + 1:
			g.phase = frame / 60.
			g.briefing_camera()
			poses += 1
			var p = g.cam.position
			if p.y < g.world.height(p.x, p.z) + .25:
				errors.append(["ground", index + 1, frame])
			for box in g.world.blocks:
				if box.grow(.08).has_point(p):
					errors.append(["solid", index + 1, frame])
					break
			if g.phase >= g.Cinema.REVEAL and g.phase < g.Cinema.RETURN:
				var subject = g.cinema.subject(g)
				if not g.clear_path(p, subject) or not g.cam.is_position_in_frustum(subject):
					errors.append(["subject", index + 1, frame])
		var end = g.cam.transform
		var pose = Transform3D(
			Basis.from_euler(Vector3(g.pitch, g.yaw, 0.)), g.spawn + Vector3.UP * 1.65
		)
		if not end.is_equal_approx(pose) or not is_equal_approx(g.cam.fov, 54.):
			errors.append(["handover", index + 1])
		g._process(.016)
		if g.state != "play" or g.elapsed != 0. or guard.position != start:
			errors.append(["time", index + 1])
		for t in [.65, 4.2, 6.9]:
			g.deploy()
			g._process(t)
			g.action("accept")
			jumps += 1
			if g.state != "play" or not g.cam.transform.is_equal_approx(end) or g.cam.fov != 54.:
				errors.append(["skip", index + 1, t])
			if is_instance_valid(g.cinema.motor) or is_instance_valid(g.cinema.set_piece):
				errors.append(["cleanup", index + 1, t])
			if (
				g.delivery
				and (
					not g.delivery.visible
					or g.delivery.clock != 0.
					or not is_equal_approx(g.delivery.load_box.position.y, 14.5)
				)
			):
				errors.append(["preview", index + 1, t])
		await process_frame
	var counts = {}
	for item in errors:
		var key = str(item[0], " ", item[1])
		counts[key] = counts.get(key, 0) + 1
	print("BY MISSION ", counts)
	print(
		"CAMERA ",
		poses,
		" skips ",
		jumps,
		" issues ",
		errors.slice(0, 20),
		" total ",
		errors.size()
	)
	if errors.is_empty():
		g.finish_recording()
	else:
		quit(1)
