extends "check_dispatch.gd"


## Fixed checkpoints, actual win transition and camera. Includes both qualities.
func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	var dir = OS.get_environment("CAPTURE_DIR")
	var proof = "proof" in g.args
	for mission in [0] if proof else range(25):
		start(mission)
		g.economy = mission % 2 == 1
		g.quality()
		g.dispatch.sent = true
		exit_post()
		var sample = [.42, 1.19, 1.94, 2.125, 2.44, 3.23] if mission == 0 else [3.23]
		for t in sample:
			g.phase = g.ending.CUT + t
			g.ending.sample(g, g.phase)
			g.hud.queue_redraw()
			await RenderingServer.frame_post_draw
			var path = dir.path_join("pli-%02d-%03d.png" % [mission + 1, roundi(t * 100)])
			expect(root.get_texture().get_image().save_png(path) == OK, "png")
		print("PROOF ", mission + 1, " ", g.ending.postroom.landing)
		g.action("accept")
	print("PROOFS ", checks, " issues ", issues)
	await g.finish_recording(0 if issues.is_empty() else 1)
