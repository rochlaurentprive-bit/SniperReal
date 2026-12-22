extends SceneTree
## On Linux, run twice in a fresh XDG_DATA_HOME, with -- write then -- read.
## The legacy fixture and all subsequent saves must stay inside that directory.


func _initialize():
	call_deferred("check")


func check():
	var base = OS.get_environment("XDG_DATA_HOME")
	var mode = OS.get_cmdline_user_args()
	var data = OS.get_user_data_dir()
	var path = "user://campagne.cfg"
	if (
		not base.is_absolute_path()
		or not data.begins_with(base.path_join("godot/app_userdata/"))
		or mode.size() != 1
		or mode[0] not in ["write", "read"]
	):
		push_error("Use an isolated XDG_DATA_HOME and -- write or -- read")
		quit(2)
		return
	if mode[0] == "write":
		if FileAccess.file_exists(path):
			push_error("Refusing to overwrite existing campaign")
			quit(3)
			return
		var legacy = ConfigFile.new()
		legacy.set_value("campagne", "missions", [0, 1, 4])
		legacy.set_value("campagne", "next", 2)
		legacy.set_value("jeu", "sensitivity", .65)
		legacy.set_value("jeu", "musique", false)
		legacy.set_value("jeu", "eco", true)
		if legacy.save(path) != OK:
			quit(4)
			return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if mode[0] == "write":
		g.action("controls")
		for row in range(1, 9):
			g.action("opt_%d_1" % row)
		g.action("controls")
	var ok = (
		not g.write_failed
		and g.cleared == [0, 1, 4]
		and g.mission == 2
		and not g.music_on
		and g.economy
		and g.controls.values == [0, 3, 3, 1, 1, 2, 1, 1, 1]
	)
	print("SETTINGS ", mode[0], " ", g.controls.values, " campaign preserved ", ok)
	if ok:
		g.finish_recording()
	else:
		quit(1)
