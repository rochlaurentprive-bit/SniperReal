extends SceneTree
## Take comparable screenshots from the five sector entrances.
## The reported counts include the entire frame (HUD, weapon, shadows).
## These are renderer workload counters, not timing measurements.


func _initialize():
	call_deferred("run")


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	if dest.is_empty() or not DirAccess.dir_exists_absolute(dest):
		push_error("Choose an existing output directory with CAPTURE_DIR.")
		quit(2)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	for m in [0, 5, 10, 15, 20]:
		g.change("menu")
		g.mission = m
		g.setup()
		g.deploy()
		g.phase = 1.1
		for frame in 2:
			await RenderingServer.frame_post_draw
		if not capture(dest, "front", m):
			return
		g.change("play")
		g.tips = false
		for frame in 3:
			await RenderingServer.frame_post_draw
		if not capture(dest, "play", m):
			return
		print(
			m,
			" draws ",
			RenderingServer.get_rendering_info(
				RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME
			),
			" triangles ",
			RenderingServer.get_rendering_info(
				RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME
			)
		)
	g.finish_recording()


func capture(dest, kind, mission):
	var path = dest.path_join("%s-%02d.png" % [kind, mission])
	if root.get_texture().get_image().save_png(path) != OK:
		push_error("Capture failed for " + path)
		quit(1)
		return false
	return true
