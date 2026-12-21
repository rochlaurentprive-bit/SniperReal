extends SceneTree


## Fixed-time close-up of the live objective. "proof" samples a handful of
## frames. Without it, the same script records a continuous 6 second insert.
func _initialize():
	call_deferred("run")


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	var args = OS.get_cmdline_user_args()
	if "exercise" not in args or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.deploy()
	if g.goal() != "R":
		quit(2)
		return
	g.change("play")
	g.hud.hide()
	g.gun.hide()
	var rig = g.radios[g.site()]
	var point = rig.position + Vector3.UP * 1.23
	var report = g.model.actors.library.radio[0][1]
	for mesh in report:
		var triangles = 0
		for i in mesh.get_surface_count():
			triangles += int(mesh.surface_get_array_index_len(i) / 3.)
		print(
			"RADIO mesh ",
			mesh.get_aabb(),
			" tris ",
			triangles,
			" surfaces ",
			mesh.get_surface_count()
		)
	var shots = [0, 36, 41, 42, 43, 46, 50, 57, 71, 94, 143]
	for frame in 144:
		var t = frame / 143.
		var u = smoothstep(.19, .64, t)
		g.cam.position = point + Vector3(-.91 + 1.84 * t, .38 + .51 * u, 2.21 + 1.42 * u)
		g.cam.look_at(point + Vector3(0., -.1 * u, .24))
		g.cam.fov = 29. + u * 5.
		g.pos = g.world.floor_at(g.cam.position)
		if g.flakes:
			g.flakes.position = g.cam.position + Vector3.UP * 8.
		g.model.actors.detail(g.cam)
		if frame == 42:
			g.shoot()
			g.objectives(1. / 24.)
		elif frame > 42:
			for remains in g.model.field.ruins:
				remains.step(1. / 24.)
		g.audio.update(g, 1. / 24.)
		g.audio.log_frame(g)
		if "proof" in args and frame not in shots:
			continue
		await RenderingServer.frame_post_draw
		if frame in shots:
			var result = root.get_texture().get_image().save_png(
				dest.path_join("set-%03d.png" % frame)
			)
			if result != OK:
				quit(1)
				return
	print("INSERT shots ", g.shots, " stage ", g.stage, " wrecks ", g.model.field.ruins.size())
	if g.shots != 1 or g.stage != 1 or rig.visible or g.model.field.ruins.size() != 1:
		quit(1)
		return
	await g.finish_recording()
