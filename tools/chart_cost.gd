extends SceneTree


## Compare the identical paused chart with the world rendered behind it,
## without it, then on return to play. No timing assumptions for mobile.
func _initialize():
	call_deferred("run")


func measure(log, zone, state):
	for i in 3:
		await RenderingServer.frame_post_draw
	var draws = RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME
	)
	var vertices = RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME
	)
	log.store_csv_line([zone + 1, state, draws, vertices])
	return vertices


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	if not dest.is_absolute_path() or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	var log = FileAccess.open(dest.path_join("carte.csv"), FileAccess.WRITE)
	log.store_csv_line(["région", "vue", "appels", "primitives"])
	var errors = []
	for zone in 5:
		g.change("menu")
		g.mission = zone * 5
		g.setup()
		g.deploy()
		g.change("play")
		g._process(1. / 24.)
		await RenderingServer.frame_post_draw
		g.action("map")
		g.chart.cursor = Vector2(-48, -56)
		g.action("place")
		g.hud.queue_redraw()
		root.disable_3d = false
		var control = await measure(log, zone, "carte avec monde")
		var before = root.get_texture().get_image().get_data()
		root.disable_3d = true
		var sheet = await measure(log, zone, "carte seule")
		var after = root.get_texture().get_image().get_data()
		g.action("resume")
		g._process(1. / 24.)
		var play = await measure(log, zone, "reprise")
		if before != after or sheet >= control or play <= sheet or root.disable_3d:
			errors.append([zone, before == after, control, sheet, play])
		print("COST ", zone, " ", control, " ", sheet, " ", play, " identical ", before == after)
	log.close()
	print("COST errors ", errors)
	await g.finish_recording(0 if errors.is_empty() else 1)
