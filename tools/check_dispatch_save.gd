extends "check_courier.gd"
## Separate Godot processes and an isolated profile, including a pre-postal build.


func run():
	var base = OS.get_environment("POST_TEST_DATA")
	var phase = OS.get_environment("POST_PHASE")
	if (
		not base.is_absolute_path()
		or not base.get_file().begins_with("post-test-")
		or not OS.get_user_data_dir().begins_with(base + "/")
		or phase not in ["legacy", "release", "reopen"]
	):
		quit(2)
		return
	if FileAccess.file_exists("user://campagne.cfg") != (phase != "legacy"):
		quit(3)
		return
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if phase == "legacy":
		g.mission = 0
		g.cleared = [5, 6]
		g.record.surveys = [5]
		g.record.escorted = [6]
		g.music_on = false
		g.save()
	elif phase == "release":
		var p = g.dispatch
		expect(g.mission == 0 and g.cleared == [5, 6] and g.record.letters.is_empty(), "legacy")
		g.deploy()
		g.change("play")
		g.pos = g.world.floor_at(p.spot + p.approach * 1.47)
		g.crouch = true
		g.cam.position = g.pos + Vector3.UP * 1.07
		g.cam.look_at(p.spot + Vector3.UP * .76)
		g.pitch = g.cam.rotation.x
		g.yaw = g.cam.rotation.y
		for n in 31:
			g._process(1. / 24.)
		g.save()
		var file = ConfigFile.new()
		expect(
			file.load(g.SAVE) == OK and p.sent and file.get_value("campagne", "colombiers") == [],
			"in progress"
		)
		g.stage = g.route.size() - 1
		place(g.target())
		g.objectives(4.1)
		expect(g.state == "win" and p.earned, "award")
	else:
		expect(g.mission == 1 and g.cleared == [5, 6, 0] and g.record.letters == [0], "save")
		expect(g.spawn == g.dispatch.normal, "optional")
		g.action("passage")
		g.deploy()
		expect(g.spawn == g.dispatch.flank and g.pos == g.spawn, "flank")
	expect(
		(
			g.record.surveys == [5]
			and g.record.escorted == [6]
			and not g.music_on
			and not g.write_failed
		),
		"preservation"
	)
	print("POST_PROFILE ", phase, " checks ", checks, " issues ", issues)
	g.change("menu")
	await g.finish_recording(0 if issues.is_empty() else 1)
