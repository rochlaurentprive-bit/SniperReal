extends "check_layout.gd"


## Touch-only path through skip, replay, album, deployment and last-operation replay.
func check_type():
	# Compare the longest lines with the narrowest supported layout.
	var hud = g.hud
	var news = g.ending.NEWS
	var catalog = g.Campaign
	var seen = {}
	for i in 25:
		if news[i].strip_edges().is_empty() or seen.has(news[i]):
			problems.append(["message", i])
		seen[news[i]] = true
		var region = catalog.REGIONS[int(i / 5)].to_upper()
		var title = "R A P P O R T     /     %02d     •     %s" % [i + 1, region]
		for line in [
			[hud.plain, news[i], 22, 960],
			[hud.bold, title, 20, 338],
			[hud.plain, catalog.NAMES[i], 29, 536],
			[hud.bold, catalog.NAMES[i], 36, 483],
		]:
			var width = line[0].get_string_size(line[1], HORIZONTAL_ALIGNMENT_LEFT, -1, line[2]).x
			if width > line[3]:
				problems.append(["width", i, line[1], width])
		var block = hud.plain.get_multiline_string_size(
			catalog.BRIEF[i], HORIZONTAL_ALIGNMENT_LEFT, 472, 20
		)
		if block.y > 157:
			problems.append(["height", i, block.y])
	print("REPORT TEXT ", seen.size(), " messages")


func signal_controls(format):
	g.change("menu")
	g.mission = 1
	g.cleared = [0]
	g.setup()
	g.deploy()
	g.change("play")
	g.tips = false
	await redraw()
	tap("escort")
	g.stage = g.route.size() - 1
	g.pos = g.world.floor_at(g.target())
	g.cam.position = g.pos + Vector3.UP * 1.65
	g.courier.body.position = g.world.floor_at(g.target() + Vector3(-3.95, 0, -5.45))
	g.objectives(4.1)
	if not g.ending.signal_shot or not g.courier.solved:
		problems.append("touch recruitment")
		return
	g._process(1.62)
	await redraw("signal-%dx%d" % [format.x, format.y])
	tap("accept")
	await redraw("agent-%dx%d" % [format.x, format.y])
	if g.ending.active or not g.courier.body.visible:
		problems.append("signal skip")
	tap("rewatch")
	g._process(1.64)
	await redraw()
	if not g.ending.signal_shot or not g.ending.signal_shot.fired:
		problems.append("signal replay")
	tap("accept")
	await redraw()
	if g.ending.active or not g.hud.buttons.has("accept") or g.record.escorted != [1]:
		problems.append("signal report")


func check():
	output = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not g.touch or not DirAccess.dir_exists_absolute(output):
		quit(2)
		return
	check_type()
	# Let the initial region reach the screen before replacing its world.
	await redraw()
	for format in [Vector2i(1280, 720), Vector2i(1600, 720), Vector2i(1280, 960)]:
		root.size = format
		await process_frame
		g.change("menu")
		await signal_controls(format)
		g.change("menu")
		g.mission = 4
		g.cleared = range(4)
		g.setup()
		g.deploy()
		g.change("play")
		g.stage = g.route.size() - 1
		g.elapsed = 95.
		g.cam.position = g.target() + Vector3.UP
		g.objectives(4.1)
		g._process(1.)
		await redraw()
		tap("accept")
		await redraw()
		if g.state != "win" or g.ending.active or not g.hud.buttons.has("rewatch"):
			problems.append("skip")
		tap("album")
		await redraw()
		if g.album.page != 4:
			problems.append("album")
		tap("back")
		await redraw()
		tap("rewatch")
		g._process(3.27)
		if not g.ending.active:
			problems.append("replay")
		await redraw()
		tap("accept")
		await redraw("passage-%dx%d" % [format.x, format.y])
		tap("accept")
		if g.state != "intro" or g.mission != 5 or g.zone != 1 or g.record.best.get(4) != 95.:
			problems.append("deploy")
		await redraw()
		tap("accept")
		if g.state != "play" or g.elapsed != 0.:
			problems.append("arrival")
		g.cleared = range(25)
		g.cleared.erase(5)
		g.stage = g.route.size() - 1
		g.elapsed = 90.
		g.cam.position = g.target() + Vector3.UP
		g.objectives(.1)
		g._process(g.ending.DURATION)
		await redraw("final-%dx%d" % [format.x, format.y])
		if not g.hud.buttons.has("restart") or g.cleared.size() != 25:
			problems.append("final")
		tap("restart")
		if g.state != "intro" or g.mission != 5 or g.ending.active:
			problems.append("restart")
		layouts += 1
	print("REPORT UI ", layouts, " formats, problems ", problems)
	# The last tap has just started a new intro. Retire its scene and
	# allow the renderer to release the queued resources before shutdown.
	g.change("menu")
	g.audio.finish()
	g.queue_free()
	g = null
	for i in 12:
		await process_frame
	quit(0 if problems.is_empty() else 1)
