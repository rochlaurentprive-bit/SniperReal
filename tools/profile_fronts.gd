extends SceneTree
## Reproducible 1280 x 720 workload at fixed viewpoints. No timings or frame-rate estimates.
var rows = []
var dest


func _initialize():
	call_deferred("run")


func sample(g, label):
	if g.model.get("actors") != null:
		g.model.actors.detail(g.cam)
	g.hud.queue_redraw()
	for i in 3:
		await RenderingServer.frame_post_draw
	var draws = RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME
	)
	var primitives = RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME
	)
	var objects = RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME
	)
	var nodes = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var name = "%d-%s" % [g.zone, label]
	print("SAMPLE ", name, " ", draws, " ", primitives, " ", objects, " ", int(nodes))
	rows.append([name, draws, primitives, objects, int(nodes)])
	if (
		draws <= 0
		or primitives <= 0
		or root.get_texture().get_image().save_png(dest.path_join(name + ".png")) != OK
	):
		quit(1)
		return


func run():
	dest = OS.get_environment("CAPTURE_DIR")
	if not DirAccess.dir_exists_absolute(dest) or not "exercise" in OS.get_cmdline_user_args():
		push_error("Choose CAPTURE_DIR and run with -- exercise 0 touch")
		quit(2)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.tips = false
	for m in [0, 5, 10, 15, 20]:
		g.change("menu")
		g.mission = m
		g.economy = false
		g.setup()
		g.quality()
		g.deploy()
		g.phase = 1.45
		g.briefing_camera()
		await sample(g, "intro")
		g.change("play")
		for i in 12:
			g._process(1. / 24.)
		await sample(g, "play")
		g.economy = true
		g.quality()
		await sample(g, "eco")
		g.economy = false
		g.quality()
		g.scope = true
		g.zoom = 10
		g.present_weapon(1., 0.)
		g.cam.look_at(g.enemies[0].body.position + Vector3.UP * 1.45)
		await sample(g, "zoom")
	var f = FileAccess.open(dest.path_join("profile.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(rows, "  "))
	f.close()
	g.finish_recording()
