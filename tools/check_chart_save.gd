extends SceneTree
## Three launches in one isolated save directory. See README.


func _initialize():
	call_deferred("run")


func run():
	var base = OS.get_environment("XDG_DATA_HOME")
	var args = OS.get_cmdline_user_args()
	if (
		not base.is_absolute_path()
		or not OS.get_user_data_dir().begins_with(base.path_join("godot/app_userdata/"))
		or args.size() != 1
		or args[0] not in ["mark", "clear", "check"]
		or FileAccess.file_exists("user://campagne.cfg") != (args[0] != "mark")
	):
		quit(2)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	var c = g.chart
	var ok = true
	match args[0]:
		"mark":
			g.cleared = [0]
			for m in [5, 18]:
				g.change("menu")
				g.mission = m
				g.setup()
				g.deploy()
				g.change("play")
				g.action("map")
				c.cursor = Vector2(m, 59)
				g.action("place")
			ok = c.pins == {5: Vector2i(5, 59), 18: Vector2i(18, 59)}
		"clear":
			ok = g.mission == 18 and c.pins == {5: Vector2i(5, 59), 18: Vector2i(18, 59)}
			g.deploy()
			g.change("play")
			ok = ok and c.path.size() >= 2 and g.elapsed == 0.
			g.action("map")
			g.action("erase")
		"check":
			ok = c.pins == {5: Vector2i(5, 59)} and g.mission == 18
			g.deploy()
			ok = ok and c.path.is_empty()
	ok = ok and not g.write_failed and g.cleared == [0]
	print("CHART SAVE ", args[0], " ", ok, " ", c.pins)
	g.finish_recording(0 if ok else 1)
