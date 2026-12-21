extends SceneTree


## Inspect the live surfaces at 24 Hz, from a fixed camera without the HUD.
## The actual mission and gun code own the shot, hit selection and particles.
func _initialize():
	call_deferred("run")


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	if not DirAccess.dir_exists_absolute(dest) or not "exercise" in OS.get_cmdline_user_args():
		quit(2)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	var errors = []
	for kind in 5:
		g.mission = [0, 5, 20, 10, 15][kind]
		g.deploy()
		g.change("play")
		g.hud.hide()
		g.gun.hide()
		var w = g.world
		var point
		var offset
		match kind:
			0, 1:
				point = (
					w.floor_at(Vector3(-5 if kind == 0 else 5, 0, 17))
					+ Vector3(.45 if kind == 1 else -.07, .45, .695 if kind == 1 else .683)
				)
				offset = Vector3(-.74, .33, 1.48) if kind == 0 else Vector3(.42, .14, 1.04)
			2:
				point = w.floor_at(Vector3(-10, 0, 5)) + Vector3(.32, .68, .3)
				offset = Vector3(-.75, .39, 1.29)
			3:
				point = w.floor_at(Vector3(.73, 0, 17.4))
				offset = Vector3(.37, .84, 1.32)
			4:
				point = w.floor_at(Vector3(5, 0, 17)) + Vector3(.14, 1.044, .28)
				offset = Vector3(-.48, .67, 1.)
		g.cam.position = point + offset
		g.cam.look_at(point)
		g.cam.fov = 33.
		g.pos = w.floor_at(g.cam.position)
		if g.flakes:
			g.flakes.position = g.cam.position + Vector3.UP * 8.
		var hit = w.impacts.trace(w, g.cam.position, -g.cam.global_basis.z)
		var name_ = w.impacts.TYPES[kind]
		print("SURFACE ", name_, " ", hit)
		if hit.get("kind") != kind:
			errors.append([name_, hit])
		for frame in range(-2, 24):
			if frame == 0:
				g.shoot()
			await RenderingServer.frame_post_draw
			if frame in [-1, 2, 5, 23]:
				var path = dest.path_join("%s-%02d.jpg" % [name_, frame + 1])
				if root.get_texture().get_image().save_jpg(path, .938) != OK:
					errors.append(path)
		if g.mag != 4 or w.impacts.marks.size() != 1:
			errors.append([name_, g.mag, w.impacts.marks.size()])
	print("SURFACES failures ", errors)
	if errors.is_empty():
		await g.finish_recording()
	else:
		quit(1)
