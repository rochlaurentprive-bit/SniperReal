extends "profile_landscape.gd"


## Complement the existing route profiles with views that deliberately fill
## the frame with the new assets. Use the same aim point in both versions.
func run():
	directory = OS.get_environment("CAPTURE_DIR")
	if not DirAccess.dir_exists_absolute(directory) or not "exercise" in OS.get_cmdline_user_args():
		quit(2)
		return
	results = FileAccess.open(directory.path_join("depots.csv"), FileAccess.WRITE)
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
			g.change("play")
			var dir = -1 if zone % 2 else 1
			var w = g.world
			var base = w.floor_at(Vector3(-5 * dir, 0, 17))
			for lens in [false, true]:
				g.scope = lens
				g.crouch = not lens
				g.zoom = 10
				g.pos = w.floor_at(
					base + (Vector3(dir * 2.1, 0, 18.) if lens else Vector3(dir * 1.04, 0, 2.46))
				)
				var v = (
					base + Vector3(0, .57, .683) - (g.pos + Vector3.UP * (1.65 if lens else 1.07))
				)
				g.yaw = atan2(-v.x, -v.z)
				g.pitch = atan2(v.y, Vector2(v.x, v.z).length())
				for i in 12:
					g._process(1. / 24.)
				await sample(g, "visee" if lens else "depot")
	results.close()
	print("DEPOTS ", samples)
	await g.finish_recording(0 if samples == 20 else 1)
