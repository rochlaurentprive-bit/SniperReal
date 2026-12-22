extends SceneTree
## Run with XDG_DATA_HOME="$CAPTURE_DIR/isolate" and an empty test directory.
## The fixture skips primary objectives and drives the actual save at extraction.
var g
var out
var issues = []


func _initialize():
	call_deferred("run")


func screen(label):
	g.hud.queue_redraw()
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(out.path_join(label + ".png")) != OK:
		issues.append(label)


func run():
	out = OS.get_environment("CAPTURE_DIR")
	if (
		not out.is_absolute_path()
		or not OS.get_user_data_dir().begins_with(out + "/isolate/")
		or FileAccess.file_exists("user://campagne.cfg")
	):
		push_error("Use a fresh isolated test directory.")
		quit(2)
		return
	var data = ConfigFile.new()
	data.set_value("campagne", "missions", [0, 1, 2, 3])
	data.set_value("campagne", "distinctions", {0: 3})
	data.set_value("campagne", "temps", {0: 61.})
	data.set_value("campagne", "next", 9)
	if data.save("user://campagne.cfg") != OK:
		quit(3)
		return
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if g.mission != 9 or g.record.count() != 2 or g.record.surveys.size() != 0:
		issues.append("legacy")
	g.deploy()
	g.change("play")
	for k in [0, 2]:
		g.stage = k
		g.pos = g.world.floor_at(g.World.SITES[g.site()] + Vector3(0, 0, 53))
		g.cam.position = g.pos + Vector3.UP * 1.65
		g.elapsed = g.barrage.next - .25
		g.scope = true
		g.ads = 1.
		g.cam.fov = 9.
		for step in 15:
			g.elapsed += 1. / 30.
			g.barrage.step(g, 1. / 30.)
			g.cam.look_at(g.barrage.aircraft[1].position)
			g.recon.step(g, 1. / 30.)
		g.barrage.stop()
		if k == 0:
			g.action("back")
			await screen("pause")
			g.action("accept")
		g.save()
		if data.load(g.SAVE) != OK or not data.get_value("campagne", "releves", [-1]).is_empty():
			issues.append("early")
	if not g.recon.complete() or g.recon.surveyed != [4, 2]:
		issues.append("double")
	g.stage = g.route.size() - 1
	g.cam.position = g.target()
	g.objectives(.1)
	g.action("accept")
	if g.state != "win" or g.ending.active or g.write_failed:
		issues.append("win")
	await screen("report")
	g.action("menu")
	await screen("menu")
	g.record.surveys.clear()
	if data.load(g.SAVE) != OK:
		issues.append("disk")
	g.read_progress(data)
	if (
		g.mission != 10
		or g.record.surveys != [9]
		or g.record.best[0] != 61.
		or g.record.count() != 4
		or g.cleared != [0, 1, 2, 3, 9]
	):
		issues.append("lost")
	print(
		"SAVE next ",
		g.mission,
		" survey ",
		g.record.surveys,
		" medals ",
		g.record.count(),
		" issues ",
		issues
	)
	await g.finish_recording(0 if issues.is_empty() else 1)
