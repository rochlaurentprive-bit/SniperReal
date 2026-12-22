extends "escort_run.gd"
## Run the three phases in separate engine processes, with a disposable profile.
## The legacy phase can run from a previous APK with no courier implementation.


func run():
	var base = OS.get_environment("ESCORT_TEST_DATA")
	var phase = OS.get_environment("ESCORT_PHASE")
	if (
		not base.is_absolute_path()
		or not base.get_file().begins_with("escort-test-")
		or not OS.get_user_data_dir().begins_with(base + "/")
		or phase not in ["legacy", "rescue", "reopen"]
	):
		quit(2)
		return
	var existing = FileAccess.file_exists("user://campagne.cfg")
	if existing != (phase != "legacy"):
		quit(3)
		return
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.tips = false
	if phase == "legacy":
		g.mission = 1
		g.cleared = [0, 5]
		g.music_on = false
		g.save()
		if g.write_failed:
			quit(4)
			return
	elif phase == "rescue":
		if g.mission != 1 or g.music_on or g.cleared != [0, 5] or not g.record.escorted.is_empty():
			quit(5)
			return
		g.deploy()
		g.change("play")
		g.controls.select_device(g, false, 3)
		grid = g.navigation_grid(.55)
		grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		for n in 792:
			if g.state != "play":
				break
			drive(n)
			g._process(1. / 24.)
		if g.state != "win" or not g.courier.solved or g.write_failed:
			quit(6)
			return
	else:
		if (
			g.mission != 2
			or g.music_on
			or g.cleared != [0, 5, 1]
			or g.record.escorted != [1]
			or g.record.support(1)
		):
			quit(7)
			return
		g.deploy()
		if g.lure.stock != 4:
			quit(8)
			return
		print("Reopened mission 03 with ", g.lure.stock, " stones, cleared ", g.cleared)
	print("PROFILE ", phase, " OK")
	g.change("menu")
	await g.finish_recording(0)
