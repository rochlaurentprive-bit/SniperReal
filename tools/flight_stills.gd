extends SceneTree


## Preview the two shots on all five fronts. Set the last objective explicitly.
func _initialize():
	call_deferred("run")


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	var table = FileAccess.open(dest.path_join("Survols.csv"), FileAccess.WRITE)
	if not table:
		quit(4)
		return
	table.store_csv_line(
		["Mission", "Région", "Plan", "Image à 24 i/s", "Appels", "Primitives", "Nœuds"]
	)
	await RenderingServer.frame_post_draw
	for i in [0, 7, 11, 17, 23]:
		g.change("menu")
		g.mission = i
		g.setup()
		g.deploy()
		g.change("play")
		g.stage = g.route.size() - 1
		g.cam.position = g.target() + Vector3.UP
		g.elapsed = 92.61
		g.objectives(4.1)
		if not g.ending.active:
			quit(3)
			return
		for frame in [12, 38, 60, 68, 94, 122, 148, 184]:
			g.phase = frame / 24.
			g._process(0.)
			for k in 3:
				await RenderingServer.frame_post_draw
			var draws = RenderingServer.get_rendering_info(
				RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME
			)
			var primitives = RenderingServer.get_rendering_info(
				RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME
			)
			var nodes = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
			var plan = (
				"Rapport"
				if not g.ending.active
				else ("Avant" if g.phase < g.ending.CUT else "Arrière")
			)
			if draws <= 0 or primitives <= 0 or (frame < 162) != g.ending.active:
				quit(5)
				return
			table.store_csv_line(
				[
					str(i + 1),
					g.Campaign.REGIONS[g.zone],
					plan,
					str(frame),
					str(draws),
					str(primitives),
					str(nodes)
				]
			)
			if not "counts" in g.args:
				var path = dest.path_join("flight-%02d-%03d.png" % [i + 1, frame])
				if root.get_texture().get_image().save_png(path) != OK:
					quit(6)
					return
		if "draft" in g.args:
			break
	table.close()
	print("FLIGHT PROFILE OK")
	await g.finish_recording()
