extends "diversion_take.gd"
## Reuse the touch-only diversion, then photograph and consult the actual album.
const SHOTS = [132, 184, 241, 276, 299, 300, 301, 311, 336, 361, 389, 420]


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or g.mission != 0 or not g.touch or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.tips = false
	escort = g.enemies[1]
	for n in 432:
		if n < 328:
			drive(n)
		match n:
			300:
				tap("photo")
			301, 357, 367, 400, 413:
				release(3)
			327:
				release(1)
			356:
				tap("back")
			366:
				tap("album")
			399:
				tap("next")
			412:
				tap("prev")
		var previous = g.pos
		g._process(1. / 24.)
		journey += previous.distance_to(g.pos)
		if n == 299:
			print("PHOTO eligible ", g.album.ready, " ", g.album.hint)
		if (
			"proof" not in g.args
			or n in SHOTS
			or n in [0, 49, 155, 251, 275, 355, 356, 365, 366, 367, 399, 402, 412]
		):
			await RenderingServer.frame_post_draw
		if n in SHOTS or n == 402:
			if root.get_texture().get_image().save_png(dest.path_join("photo-%03d.png" % n)) != OK:
				errors.append("write")
		if n == 402 and g.album.page != 1:
			errors.append("navigation")
	if g.album.prints.has(0):
		g.album.prints[0].get_image().save_jpg(dest.path_join("Tirage.jpg"), .96)
	if (
		g.shots
		or g.lure.heard != 2
		or g.patrol.contacts
		or g.state != "pause"
		or not fingers.is_empty()
		or g.album.page != 0
		or not g.album.prints.has(0)
	):
		errors.append(
			[
				g.shots,
				g.lure.heard,
				g.patrol.contacts,
				g.state,
				fingers,
				g.album.page,
				g.album.prints.keys()
			]
		)
	print(
		"PHOTO ",
		actions,
		" events, ",
		journey,
		" m, ",
		g.shots,
		" shots, ",
		g.patrol.contacts,
		" contacts, errors ",
		errors
	)
	await g.finish_recording(0 if errors.is_empty() else 1)
