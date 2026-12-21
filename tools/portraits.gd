extends SceneTree


## Inspect the actual runtime meshes at the sentry post. No added lights.
func _initialize():
	call_deferred("run")


func run():
	var out = OS.get_environment("CAPTURE_DIR")
	if not DirAccess.dir_exists_absolute(out) or not "exercise" in OS.get_cmdline_user_args():
		quit(2)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.deploy()
	g.change("play")
	g.hud.hide()
	g.gun.hide()
	g.cam.fov = 19.
	g.world.focus(1.)
	for i in 2:
		var body = g.enemies[i].body
		for j in 3:
			body.rotation.y = [.04, -.5, .25][j]
			if body.has_method("animate"):
				body.reset_pose(0.)
				body.animate(.7, .16, 1.25, j == 1, [0., .25, 1.][j])
			var focus = body.position + Vector3.UP * [1.448, .94, 1.45][j]
			g.cam.position = focus + Vector3([.34, 1.8, -.52][j], .024, [2.37, 5.77, 2.75][j])
			g.cam.look_at(focus)
			g.model.actors.detail(g.cam)
			for frame in 2:
				await RenderingServer.frame_post_draw
			if root.get_texture().get_image().save_png(out.path_join("%d-%d.png" % [i, j])) != OK:
				quit(1)
				return
	g.finish_recording()
