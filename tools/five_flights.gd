extends SceneTree
## Ten excerpts from the game's two-camera epilogues. Stage the extraction in
## five levels and sample two 36-frame intervals in each at their original speed.
const MISSIONS = [0, 7, 11, 17, 23]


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
	var errors = []
	for index in MISSIONS:
		g.change("menu")
		g.mission = index
		g.setup()
		g.deploy()
		g.change("play")
		g.stage = g.route.size() - 1
		g.cam.position = g.target() + Vector3.UP
		g.elapsed = 92.61
		g.objectives(4.1)
		for n in 72:
			g.phase = (11. + n if n < 36 else 45. + n) / 24.
			g._process(1. / 24.)
			if g.state != "win" or not g.ending.active:
				errors.append([index, n])
			await RenderingServer.frame_post_draw
			if n in [5, 23, 33, 40, 53, 66]:
				if (
					root.get_texture().get_image().save_png(
						dest.path_join("aerial-%03d.png" % frames)
					)
					!= OK
				):
					errors.append("write")
			frames += 1
		print("FRONT ", index + 1, " frames ", frames)
	print("MONTAGE ", frames, " errors ", errors)
	await g.finish_recording(0 if errors.is_empty() else 1)
