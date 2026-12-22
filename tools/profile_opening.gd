extends SceneTree


## Compare the two Android asset packs in the same driver and viewport. Allow
## two complete draw cycles before collecting visible geometry, never wall time.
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
	var table = FileAccess.open(dest.path_join("Ouverture.csv"), FileAccess.WRITE)
	if not table:
		quit(3)
		return
	table.store_csv_line(["Front", "Mode", "Temps en s", "Appels", "Primitives", "Nœuds"])
	var rows = 0
	for zone in 5:
		g.change("menu")
		g.mission = zone * 5
		g.setup()
		for eco in [false, true]:
			g.economy = eco
			g.quality()
			g.deploy()
			var t = [1.75, 1.5, .94, 1.39, 1.2][zone]
			g._process(t)
			for draw in 3:
				await RenderingServer.frame_post_draw
			var calls = RenderingServer.get_rendering_info(
				RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME
			)
			var primitives = RenderingServer.get_rendering_info(
				RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME
			)
			if g.state != "intro" or calls < 1 or primitives < 1:
				quit(4)
				return
			table.store_csv_line(
				[
					g.Campaign.REGIONS[zone],
					"Éco" if eco else "Normal",
					str(t),
					str(calls),
					str(primitives),
					str(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
				]
			)
			rows += 1
			g.action("accept")
	table.close()
	print("PROFILE ", rows, " samples")
	await g.finish_recording()
