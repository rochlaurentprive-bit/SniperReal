extends SceneTree
## Render each shot against the actual map. Set CAPTURE_DIR to a writable folder.


func _initialize():
	call_deferred("run")


func run():
	var out = OS.get_environment("CAPTURE_DIR")
	if out.is_empty() or not DirAccess.dir_exists_absolute(out):
		quit(2)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	for i in 25:
		g.change("menu")
		g.mission = i
		g.setup()
		g.deploy()
		var moments = [1.7, 4.65, 6.5]
		if i % 5 == 0:
			moments = [.68, 1.7, 2.65, 3.65, 4.65, 6.5, 7.42]
		for moment in moments:
			g.phase = moment
			g.briefing_camera()
			if g.flakes:
				g.flakes.position = g.cam.position + Vector3.UP * 8
			g.hud.queue_redraw()
			await RenderingServer.frame_post_draw
			var filename = "op-%02d-%03d.png" % [i + 1, roundi(moment * 100.)]
			if root.get_texture().get_image().save_png(out.path_join(filename)) != OK:
				quit(1)
				return
		print("STORYBOARD ", i + 1)
	g.finish_recording()
