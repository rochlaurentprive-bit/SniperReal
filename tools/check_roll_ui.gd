extends "check_layout.gd"
## Exercise thumbnails, front selection, back events and interrupted exposures
## on the real HUD. Mission 06 starts with an airborne crate.


func key(code):
	var event = InputEventKey.new()
	event.keycode = code
	event.pressed = true
	g._input(event)


func check():
	output = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or g.mission != 5 or not g.touch or not DirAccess.dir_exists_absolute(output):
		quit(2)
		return
	for format in [Vector2i(1280, 720), Vector2i(1600, 720), Vector2i(1280, 960)]:
		root.size = format
		await process_frame
		await redraw()
		tap("album")
		await redraw()
		tap("east")
		await redraw()
		tap("print_4")
		await redraw("empty-%d-%d" % [format.x, format.y])
		if g.album.page != 14 or g.mission != 5:
			problems.append("strip")
		g.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		if g.album.page != -1 or g.state != "menu":
			problems.append("back")
		key(KEY_P)
		key(KEY_UP)
		key(KEY_LEFT)
		if g.album.page != 24:
			problems.append("wrap")
		key(KEY_P)
		g.deploy()
		g.change("play")
		g.objectives(.1)
		g.cam.position = g.pos + Vector3.UP * 1.65
		g.cam.look_at(g.target())
		g.cam.fov = 9.
		g.gun.hide()
		g.scope = true
		g.ads = 1.
		g.album.tick(g, .01)
		await redraw()
		tap("photo")
		g.album.tick(g, .01)
		if not g.album.exposing:
			problems.append("trigger")
		g.change("pause")
		await redraw()
		if g.album.prints.has(5) or g.album.exposing:
			problems.append("interrupted")
		tap("accept")
		g.cam.fov = 9.
		g.gun.hide()
		g.scope = true
		g.ads = 1.
		key(KEY_P)
		g.album.tick(g, .01)
		await redraw()
		if not g.album.prints.has(5):
			problems.append("retry")
		g.change("pause")
		await redraw()
		tap("album")
		await redraw("developed-%d-%d" % [format.x, format.y])
		tap("back")
		if g.state != "pause" or g.album.page != -1 or g.shots:
			problems.append("pause")
		g.album.prints.clear()
		g.change("menu")
		layouts += 1
	print("ROLL UI ", layouts, " formats, problems ", problems)
	await g.finish_recording(0 if problems.is_empty() else 1)
