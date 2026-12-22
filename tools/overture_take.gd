extends SceneTree
## Opening three seconds of the first operation on each front, in real time.
const KEY = [8, 16, 21, 24, 28, 31, 36, 40, 48, 60]
var errors = []


func _initialize():
	call_deferred("run")


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	var frames = 0
	for index in [0, 5, 10, 15, 20]:
		g.change("menu")
		g.mission = index
		g.setup()
		g.deploy()
		for n in 72:
			g._process(1. / 24.)
			if (
				g.state != "intro"
				or g.elapsed != 0.
				or ("baseline" not in g.args and g.cinema.opening == null)
			):
				errors.append([index, n])
			if n in KEY or "proof" not in g.args:
				await RenderingServer.frame_post_draw
			if n in KEY:
				var path = dest.path_join("opening-%03d.png" % frames)
				if root.get_texture().get_image().save_png(path) != OK:
					errors.append("save")
			frames += 1
		if "baseline" in g.args:
			g.action("accept")
			continue
		var shot = g.cinema.opening
		print(
			"FRONT ",
			g.zone,
			" chutes ",
			shot.offsets.size(),
			" report ",
			shot.heard,
			" echo ",
			shot.echo
		)
		g.action("accept")
		if g.state != "play" or is_instance_valid(shot.root) or not shot.audio.is_empty():
			errors.append("cleanup")
	print("OPENING ", frames, " errors ", errors)
	await g.finish_recording(0 if errors.is_empty() else 1)
