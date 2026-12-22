extends "check_courier.gd"
## Capture isolated players from the real game mixer. Each take lasts 7 s,
## including the decay. Capture with --fixed-fps 24 --write-movie.
## 0..4 regional orchestra, 5 rescue counterline, 6..7 individual engines.


func isolate(keep):
	for n in g.get_children():
		if (n is AudioStreamPlayer or n is AudioStreamPlayer3D) and n != keep:
			n.stop()


func run():
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(128, 72)
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.hud.hide()
	if not g.exercise:
		quit(2)
		return
	for take in 8:
		var c = start(take * 5 if take < 5 else 1)
		g.world.hide()
		g.gun.hide()
		if take < 6:
			g.stage = g.route.size() - 1
			place(g.target())
			if take == 5:
				c.body.position = g.world.floor_at(g.target() + Vector3.BACK * 4.)
				c.mode = c.FOLLOW
			g.objectives(4.1)
			var instrument = g.ending.coda[1 if take == 5 else 0]
			print("STEM ", take, " ", instrument.get_meta("clip"))
			isolate(instrument)
			for n in 168:
				await RenderingServer.frame_post_draw
		else:
			# Freeze the listener and render the same flight twice. Each
			# emitter keeps its own world transform, Doppler and falloff.
			g.cam.look_at(g.target() + Vector3.UP * 12.)
			g.barrage.begin(g)
			var engine = g.barrage.engine if take == 6 else g.barrage.wing_engine
			isolate(engine)
			print("STEM ", take, " ", engine.get_meta("clip"))
			for n in 168:
				g.barrage.fly(g, n / 24. - 1.84)
				await RenderingServer.frame_post_draw
	await g.finish_recording()
