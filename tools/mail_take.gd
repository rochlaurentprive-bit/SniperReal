extends "touch_run.gd"
## Pre-fill three archived messages. After the menu, inject touch events only.
const FRAMES = [
	5,
	12,
	22,
	34,
	44,
	54,
	62,
	67,
	72,
	79,
	88,
	96,
	103,
	110,
	120,
	135,
	149,
	155,
	158,
	162,
	167,
	175,
	184,
	192,
	200,
	210,
	219,
	229,
	239,
	249,
	259,
	267,
	275,
	285,
	297,
	308,
	318,
	326,
	336,
	348,
	358,
	368
]


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	var folder = OS.get_environment("CAPTURE_DIR")
	var quick = "proof" in g.args
	g.economy = true
	g.quality()
	g.controls.select_device(g, true)
	g.record.letters = [0, 19, 24]
	g.cleared = g.record.letters.duplicate()
	var d = FileAccess.open(folder.path_join("archive.csv"), FileAccess.WRITE)
	d.store_line("Image,Mission,État,Pli,Encre,X,Z")
	for n in 384:
		match n:
			16:
				tap("letters")
			17, 107, 205, 265, 352:
				release(3)
			106:
				tap("next")
			204:
				tap("passage")
			264:
				tap("accept")
			270:
				touch(0, Vector2(158, 510), true)
			271:
				drag(0, Vector2(0, -96))
			313:
				release(0)
			314:
				tap("scope")
			353:
				touch(1, Vector2(720, 353), true)
			380:
				release(1)
		if n >= 354 and n < 380:
			drag(1, Vector2(3.2, -.8))
		g._process(1. / 24.)
		var room = g.mail.room
		d.store_csv_line(
			[
				str(n),
				str(g.mission + 1),
				g.state,
				str(room.index + 1 if room else 0),
				str(int(room and room.ink)),
				str(g.pos.x),
				str(g.pos.z)
			]
		)
		if not quick or n in FRAMES:
			await RenderingServer.frame_post_draw
			if n in FRAMES:
				if (
					root.get_texture().get_image().save_png(
						folder.path_join("archive-%03d.png" % n)
					)
					!= OK
				):
					errors.append(["capture", n])
	d.close()
	if (
		g.state != "play"
		or g.mission != 15
		or g.spawn != g.dispatch.flank
		or g.pos.distance_to(g.spawn) < 2.
		or not fingers.is_empty()
		or g.shots
		or g.record.letters != [0, 19, 24]
	):
		errors.append([g.state, g.mission, g.pos, g.spawn, fingers])
	print(
		"MAIL_TAKE ", actions, " events, ", g.pos.distance_to(g.spawn), " metres, issues ", errors
	)
	await g.finish_recording(0 if errors.is_empty() else 1)
