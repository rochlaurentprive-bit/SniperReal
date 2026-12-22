extends "check_courier.gd"
## Compare the same uninterrupted reload on two signed versions and two renderers.
## Fire from the deployment point, without stepping the character or camera manually.
const FRAMES = [27, 29, 74, 76, 79, 109]


func run():
	var folder = OS.get_environment("CAPTURE_DIR")
	if not DirAccess.dir_exists_absolute(folder) or not "exercise" in OS.get_cmdline_user_args():
		quit(2)
		return
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.tips = false
	var report = FileAccess.open(folder.path_join("feed.csv"), FileAccess.WRITE)
	report.store_line("Vue,Front,Image,Magasin,Réserve,Position,Rotation,Focale,Main,Douille")
	var count = 0
	for zone in 5:
		for simple in [false, true]:
			start(zone * 5)
			g.economy = simple
			g.quality()
			g.controls.select_device(g, false, 3)
			g.crouch = true
			g.mag = 4
			for n in 120:
				if n == 16:
					g.action("fire")
				if n == 53:
					g.action("reload")
				g._process(1. / 24.)
				if n not in FRAMES:
					continue
				await RenderingServer.frame_post_draw
				var key = "%d-%s-%03d" % [zone, "eco" if simple else "normal", n]
				var frame = root.get_texture().get_image()
				expect(
					(
						frame.get_size() == Vector2i(1280, 720)
						and frame.save_png(folder.path_join(key + ".png")) == OK
					),
					"snapshot"
				)
				report.store_csv_line(
					[
						key,
						g.Campaign.REGIONS[zone],
						str(n),
						str(g.mag),
						str(g.reserve),
						str(g.cam.position),
						str(g.cam.rotation),
						str(g.cam.fov),
						str(int(g.gun.round_in.visible)),
						str(int(g.gun.spent.visible))
					]
				)
				count += 1
			expect(
				g.mag == 5 and g.reserve == 28 and g.state == "play" and not g.reload_time,
				"complete"
			)
			print("POSES ", zone, " ", simple, " ", count)
	report.close()
	print("RELOAD ", count, " views, issues ", issues)
	await g.finish_recording(0 if issues.is_empty() else 1)
