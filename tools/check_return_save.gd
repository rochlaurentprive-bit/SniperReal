extends SceneTree
## Close during the flight out of Normandy, then read the campaign in a new process.


func _initialize():
	call_deferred("run")


func run():
	var base = OS.get_environment("XDG_DATA_HOME")
	var args = OS.get_cmdline_user_args()
	var save = "user://campagne.cfg"
	if (
		not base.is_absolute_path()
		or not OS.get_user_data_dir().begins_with(base.path_join("godot/app_userdata/"))
		or args.size() != 1
		or args[0] not in ["leave", "resume"]
		or FileAccess.file_exists(save) != (args[0] == "resume")
	):
		push_error("Use -- leave then -- resume in an isolated XDG_DATA_HOME.")
		quit(2)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	var ok = false
	if args[0] == "leave":
		g.cleared = range(4)
		g.mission = 4
		g.setup()
		g.deploy()
		g.change("play")
		g.stage = g.route.size() - 1
		g.elapsed = 91.25
		g.cam.position = g.target() + Vector3.UP
		g.objectives(4.1)
		g._process(1.25)
		ok = (
			g.ending.active
			and not g.write_failed
			and FileAccess.file_exists(save)
			and g.elapsed == 91.25
		)
	else:
		ok = (
			g.mission == 5
			and g.zone == 1
			and g.state == "menu"
			and not g.ending.active
			and g.cleared == range(5)
			and g.record.best.get(4) == 91.25
			and g.record.count() == 2
		)
		g.action("accept")
		ok = ok and g.state == "intro" and g.elapsed == 0.
	print("RETURN SAVE ", args[0], " ", ok, " mission ", g.mission + 1, " best ", g.record.best)
	g.finish_recording(0 if ok else 1)
