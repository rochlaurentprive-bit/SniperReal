extends "profile_landscape.gd"
## The common route benchmark rarely passes close to a trunk. Add two fixed
## viewing angles near the five starting positions used in the walks.
const TAKE = preload("grove_take.gd")


func run():
	directory = OS.get_environment("CAPTURE_DIR")
	if not DirAccess.dir_exists_absolute(directory) or not "exercise" in OS.get_cmdline_user_args():
		quit(2)
		return
	results = FileAccess.open(directory.path_join("trees.csv"), FileAccess.WRITE)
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
		g.controls.select_device(g, false, 3)
		for eco in [false, true]:
			g.change("menu")
			g.economy = eco
			g.quality()
			g.deploy()
			g.change("play")
			g.pos = g.world.floor_at(TAKE.ANCHOR[zone] + Vector3(.82, 0., 2.3))
			g.cam.position = g.pos + Vector3.UP * 1.65
			g.yaw = .19
			g.pitch = -.16
			for i in 12:
				g._process(TAKE.DT)
			await sample(g, "bark")
			g.pitch = .88
			g._process(TAKE.DT)
			await sample(g, "crown")
	results.close()
	print("TREES ", samples)
	await g.finish_recording(0 if samples == 20 else 1)
