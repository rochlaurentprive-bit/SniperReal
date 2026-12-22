extends SceneTree


## Fixed diagnostic cameras. Only the wind clock advances between shots.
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
	for i in 5:
		g.change("menu")
		g.mission = i * 5
		g.setup()
		g.deploy()
		g.change("play")
		g.hud.hide()
		g.gun.hide()
		var w = g.world.weather
		for view in ["sun", "soil", "eco"]:
			g.economy = view == "eco"
			g.quality()
			w.reset()
			g.cam.position = Vector3(0, 65, 44)
			g.cam.look_at(g.cam.position + (Vector3(.2, -1, -.6) if view == "soil" else w.solar))
			g.cam.fov = 48.
			for j in 3:
				w.update(0. if j == 0 else 12., g.cam.position)
				for _frame in 3:
					await RenderingServer.frame_post_draw
				var key = "%s-%d-%d.png" % [view, i, j]
				if root.get_texture().get_image().save_png(folder.path_join(key)) != OK:
					quit(3)
					return
		print("WEATHER ", i, " sun ", w.solar)
	await g.finish_recording(0)
