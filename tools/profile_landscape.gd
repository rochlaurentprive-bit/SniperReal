extends SceneTree
## Identical scripted camera poses for two Android packs. Use a real renderer.
var directory
var results
var samples = 0


func _initialize():
	call_deferred("run")


func sample(g, pose):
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
	var mode = "eco" if g.economy else "normal"
	var key = "%d-%s-%s" % [g.zone, mode, pose]
	var picture = root.get_texture().get_image()
	if (
		draws <= 0
		or primitives <= 0
		or picture.get_size() != Vector2i(1280, 720)
		or picture.save_png(directory.path_join(key + ".png")) != OK
	):
		push_error(key)
		quit(3)
		return
	results.store_csv_line(
		[
			key,
			g.Campaign.REGIONS[g.zone],
			str(draws),
			str(primitives),
			str(g.cam.position),
			str(g.cam.rotation),
			str(g.cam.fov)
		]
	)
	samples += 1
	print("VIEW ", key, " ", draws, " ", primitives)


func run():
	directory = OS.get_environment("CAPTURE_DIR")
	if not DirAccess.dir_exists_absolute(directory) or not "exercise" in OS.get_cmdline_user_args():
		quit(2)
		return
	results = FileAccess.open(directory.path_join("landscape.csv"), FileAccess.WRITE)
	results.store_csv_line(
		["Vue", "Région", "Appels", "Primitives", "Position", "Rotation", "Angle"]
	)
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.tips = false
	for zone in 5:
		g.change("menu")
		g.mission = zone * 5
		g.setup()
		for eco in [false, true]:
			g.change("menu")
			g.economy = eco
			g.quality()
			g.deploy()
			g._process(1.5)
			await sample(g, "intro")
			g.change("play")
			for i in 12:
				g._process(1. / 24.)
			await sample(g, "route")
			var previous = g.cam.global_transform
			g.cam.look_at(g.enemies[0].body.position + Vector3.UP * 1.45)
			g.scope = true
			for z in [6, 10]:
				g.zoom = z
				g.present_weapon(1., 0.)
				await sample(g, "x%d" % z)
			g.cam.global_transform = previous
			g.scope = false
			g.present_weapon(1., 0.)
			g.cam.rotate_y(1.32)
			await sample(g, "flanc")
	results.close()
	print("LANDSCAPE ", samples)
	await g.finish_recording(0 if samples == 50 else 1)
