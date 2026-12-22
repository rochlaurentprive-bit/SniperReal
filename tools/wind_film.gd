extends SceneTree


## Five travelling shots. Only the wind runs at 12× speed, audio stays at 24 fps.
func _initialize():
	call_deferred("run")


func run():
	var folder = OS.get_environment("CAPTURE_DIR")
	if not DirAccess.dir_exists_absolute(folder) or not "exercise" in OS.get_cmdline_user_args():
		quit(2)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	var frames = 0
	for region in 5:
		g.change("menu")
		g.mission = region * 5
		g.setup()
		g.deploy()
		g.change("play")
		g.gun.hide()
		g.hud.hide()
		var w = g.world.weather
		var altitude = [12., 18., 28., 39., 18.][region]
		var elevation = deg_to_rad([7., 31., 13., 12., 7.][region])
		var bearing = atan2(w.solar.x, -w.solar.z)
		for i in 72:
			var t = float(i) / 71.
			var angle = bearing + (t - .5) * .12
			var forward = Vector3(sin(angle), 0., -cos(angle))
			g.cam.position = Vector3(0., altitude + t * 2., 48.) + forward * (t * 9.)
			g.cam.look_at(g.cam.position + forward + Vector3.UP * tan(elevation))
			g.cam.fov = 55.
			w.update(.5 if i > 0 else 0., g.cam.position)
			g.audio.update(g, 1. / 24.)
			await RenderingServer.frame_post_draw
			if i in [0, 36, 71]:
				var file = folder.path_join("wind-%03d.png" % frames)
				if root.get_texture().get_image().save_png(file) != OK:
					quit(3)
					return
			frames += 1
		print("WIND ", region, " ", frames, " ", g.audio.solo)
	g.finish_recording(0)
