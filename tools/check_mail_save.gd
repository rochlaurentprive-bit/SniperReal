extends "check_courier.gd"
## Read a real 0.42.0 save in the new build, browse without writing it, then
## start mission 16 by touch-equivalent action and reopen the saved profile.


func run():
	var base = OS.get_environment("MAIL_TEST_DATA")
	var phase = OS.get_environment("MAIL_PHASE")
	if (
		not base.is_absolute_path()
		or not base.get_file().begins_with("mail-test-")
		or not OS.get_user_data_dir().begins_with(base + "/")
		or phase not in ["legacy", "browse", "reopen"]
		or FileAccess.file_exists("user://campagne.cfg") != (phase != "legacy")
	):
		quit(2)
		return
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if phase == "legacy":
		g.mission = 0
		g.cleared = [6, 19, 24]
		g.music_on = false
		g.record.letters = [6, 19, 24]
		g.record.escorted = [6]
		g.record.surveys = [24]
		g.save()
	else:
		expect(
			(
				g.record.letters == [6, 19, 24]
				and g.cleared == [6, 19, 24]
				and g.record.surveys == [24]
				and g.record.escorted == [6]
				and not g.music_on
			),
			"legacy"
		)
		var old = FileAccess.get_file_as_bytes(g.SAVE)
		var mission = g.mission
		var actor = g.world
		var mask = g.cam.cull_mask
		g.action("letters")
		expect(g.mail.room and g.mail.room.index == 24, "latest")
		g.action("next")
		expect(g.mail.room.index == 6, "wrap")
		g.action("next")
		expect(g.mail.room.index == 19 and g.mail.room.next == 15, "link")
		for n in 80:
			g._process(1. / 24.)
		expect(g.mail.room.ink and g.mail.room.voice != null, "stamp")
		g.action("back")
		expect(
			(
				not g.mail.room
				and g.world == actor
				and g.mission == mission
				and g.cam.cull_mask == mask
				and FileAccess.get_file_as_bytes(g.SAVE) == old
			),
			"unchanged"
		)
		if phase == "browse":
			expect(mission == 0, "initial")
			g.action("letters")
			g.action("prev")
			g.action("passage")
			expect(
				(
					g.mission == 15
					and g.state == "intro"
					and g.spawn == g.dispatch.flank
					and g.cam.cull_mask == mask
				),
				"launch"
			)
			g.save()
		else:
			expect(
				g.mission == 15 and g.spawn == g.dispatch.normal and g.dispatch.allowed(g, 15),
				"new start"
			)
	expect(not g.write_failed, "io")
	print("MAIL_PROFILE ", phase, " checks ", checks, " issues ", issues)
	g.change("menu")
	await g.finish_recording(0 if issues.is_empty() else 1)
