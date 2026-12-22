extends SceneTree
## Repeat identical gameplay and elevated diagnostic views across releases.


func _initialize():
	call_deferred("run")


func run():
	var folder = OS.get_environment("CAPTURE_DIR")
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var csv = FileAccess.open(folder.path_join("Vues.csv"), FileAccess.WRITE)
	csv.store_csv_line(["Front", "Vue", "Éco", "Appels", "Primitives", "Obstacles", "Sol"])
	for z in 5:
		g.change("menu")
		g.mission = z * 5
		g.economy = false
		g.setup()
		g.deploy()
		g.change("play")
		g.yaw = 0.
		g.pitch = .06
		g._process(1. / 24.)
		var heights = PackedFloat32Array()
		for x in range(-198, 199, 3):
			for y in range(-198, 199, 3):
				heights.append(g.world.height(x, y))
		for view in 4:
			var free = view > 0
			if free:
				g.hud.hide()
				g.gun.hide()
				g.cam.position = Vector3(0, 22, 46)
				g.cam.rotation = Vector3(.06, 0, 0)
			if view == 2:
				g.cam.position = Vector3(184, 14, -180)
				g.cam.rotation = Vector3(.075, -.68, 0)
			g.economy = view == 3
			g.quality()
			for i in 3:
				await RenderingServer.frame_post_draw
			var r = RenderingServer
			var calls = r.get_rendering_info(
				RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME
			)
			var prim = r.get_rendering_info(
				RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME
			)
			var name_ = "%d-%d.png" % [z, view]
			csv.store_csv_line(
				[
					g.Campaign.REGIONS[z],
					str(view),
					str(g.economy),
					str(calls),
					str(prim),
					str(hash(g.world.blocks)),
					str(hash(heights))
				]
			)
			if root.get_texture().get_image().save_png(folder.path_join(name_)) != OK:
				quit(1)
				return
			g.hud.show()
			g.gun.show()
		print("VIEWS ", z)
	csv.close()
	g.finish_recording()
