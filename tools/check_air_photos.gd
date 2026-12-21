extends "air_photo.gd"
## Replay the same thumb gestures at all five drop zones without moving the camera by hand.


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not g.touch or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	for mission in [3, 5, 13, 18, 23]:
		g.change("menu")
		g.mission = mission
		g.setup()
		g.deploy()
		g.change("play")
		g.tips = false
		for frame in 216:
			drive(frame)
			g._process(1. / 24.)
			if frame in [0, 34, 40, 58, 71, 72, 86, 88, 128, 135]:
				await RenderingServer.frame_post_draw
			if frame in [34, 71]:
				root.get_texture().get_image().save_png(
					dest.path_join("front-%02d-%02d.png" % [mission + 1, frame])
				)
		print(
			"DROP ",
			mission + 1,
			" accepted ",
			g.album.prints.has(mission),
			" alerts ",
			g.patrol.contacts,
			" shots ",
			g.shots
		)
		if (
			not g.album.prints.has(mission)
			or g.shots
			or g.patrol.contacts
			or not g.delivery.landed
			or g.state != "play"
			or not fingers.is_empty()
		):
			errors.append(mission + 1)
	print("DROPS ", actions, " events, ", g.album.prints.size(), " prints, errors ", errors)
	await g.finish_recording(0 if errors.is_empty() else 1)
