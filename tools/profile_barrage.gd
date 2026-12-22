extends SceneTree
## Compare paired views with and without the effects, same camera and actors.


func _initialize():
	call_deferred("run")


func workload():
	for n in 3:
		await RenderingServer.frame_post_draw
	return [
		RenderingServer.get_rendering_info(
			RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME
		),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	]


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	var table = FileAccess.open(dest.path_join("Barrage.csv"), FileAccess.WRITE)
	table.store_csv_line(
		[
			"Front",
			"Éco",
			"Image",
			"Appels sans",
			"Appels avec",
			"Primitives sans",
			"Primitives avec"
		]
	)
	await RenderingServer.frame_post_draw
	for z in 5:
		for eco in [false, true]:
			g.change("menu")
			g.mission = z * 5
			g.economy = eco
			g.setup()
			g.quality()
			g.deploy()
			g.change("play")
			g.pitch = .06
			g.yaw = 0.
			for frame in 66:
				g._process(1. / 24.)
				if frame in [48, 61, 65]:
					var b = g.barrage
					var on = await workload()
					b.root.hide()
					var off = await workload()
					b.root.show()
					if on[1] <= off[1] or off[0] <= 0:
						push_error(str([z, eco, frame, on, off]))
						quit(1)
						return
					table.store_csv_line(
						[
							g.Campaign.REGIONS[z],
							"Oui" if eco else "Non",
							str(frame),
							str(off[0]),
							str(on[0]),
							str(off[1]),
							str(on[1])
						]
					)
		print("COST ", z)
	table.close()
	g.finish_recording()
