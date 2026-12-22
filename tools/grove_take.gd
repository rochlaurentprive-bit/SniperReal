extends "check_courier.gd"
## Five three-second walks. Only the initial position and view are placed.
## Every subsequent step uses the controller response of the shipped game.
const DT = 1. / 24.
const ANCHOR = [
	Vector3(-15, 0, 43),
	Vector3(-6.62, 0, 40),
	Vector3(-7.24768, 0, 52.32417),
	Vector3(-8.59755, 0, 38.89128),
	Vector3(-12, 0, 41)
]
const STILLS = [5, 18, 32, 45, 55, 61, 69]


func run():
	var folder = OS.get_environment("CAPTURE_DIR")
	if not DirAccess.dir_exists_absolute(folder) or not "exercise" in OS.get_cmdline_user_args():
		quit(2)
		return
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.tips = false
	var quick = "probe" in g.args
	var dry = DisplayServer.get_name() == "headless"
	var trace = FileAccess.open(folder.path_join("grove.csv"), FileAccess.WRITE)
	trace.store_line("Image,Mission,X,Y,Z,Lacet,Phase,Troncs")
	for zone in 5:
		start(zone * 5)
		g.controls.select_device(g, false, 3)
		place(ANCHOR[zone] + Vector3(1.45, 0, 4.9))
		var origin = g.pos
		g.yaw = .44
		g.pitch = .115
		for k in 72:
			var n = zone * 72 + k
			var pan = sin(PI * k / 72.)
			g.walk = g.controls.poll(
				g,
				DT,
				Vector2(.27, -.67),
				Vector2(.26 + .31 * pan, .084 * pan),
				0.,
				0.,
				false,
				false
			)
			g._process(DT)
			trace.store_csv_line(
				[
					str(n),
					str(g.mission + 1),
					str(g.pos.x),
					str(g.pos.y),
					str(g.pos.z),
					str(g.yaw),
					str(g.world.weather.gust_phase),
					str(g.world.grove.live.size())
				]
			)
			if not dry and (not quick or k in STILLS):
				await RenderingServer.frame_post_draw
				if k in STILLS:
					expect(
						(
							root.get_texture().get_image().save_png(
								folder.path_join("grove-%03d.png" % n)
							)
							== OK
						),
						"write"
					)
		var travel = origin.distance_to(g.pos)
		expect(travel > 2. and g.state == "play" and g.yaw < .1, "walk")
		print("ROUTE ", zone, " distance ", travel, " end ", g.pos, " yaw ", g.yaw)
	trace.close()
	print("GROVE WALK ", issues)
	await g.finish_recording(0 if issues.is_empty() else 1)
