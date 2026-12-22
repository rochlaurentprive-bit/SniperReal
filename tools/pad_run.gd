extends "check_recon_pad.gd"
## Mission 21. Feed the same polled axes and L3 state as a controller, then
## track one of the aircraft with the recorded test pilot. No camera writes.
const STILLS = [12, 23, 34, 46, 56, 67, 74, 84, 99, 107, 110, 118, 125, 135, 142, 150, 156, 165]


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or g.mission != 20:
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.tips = false
	g.controls.select_device(g, false, 3)
	var dt = 1. / 24.
	var peak = 0.
	var stopped = 0.
	for n in 168:
		if n < 67 or n >= 143:
			var l3 = n >= 15 and n < 56
			var move = Vector2(-.26, -.96) if n >= 9 and n < 60 else Vector2.ZERO
			var look = Vector2(0., -.30) if n >= 32 and n < 56 else Vector2.ZERO
			g.walk = g.controls.poll(g, dt, move, look, 0., 0., false, l3)
		else:
			track_plane(dt)
		g._process(dt)
		peak = maxf(peak, g.gun.carry.weight.x)
		if n == 66:
			stopped = g.gun.carry.weight.x
		if not "dry" in g.args:
			await RenderingServer.frame_post_draw
			if n in STILLS:
				if (
					root.get_texture().get_image().save_png(dest.path_join("pad-%03d.png" % n))
					!= OK
				):
					issues.append(n)
	var moved = g.pos.distance_to(g.spawn)
	if (
		peak < .98
		or stopped > .02
		or moved < 6
		or g.touch
		or g.shots
		or not g.recon.fresh(g)
		or g.state != "play"
		or g.ads > 0.
	):
		issues.append([peak, stopped, g.touch, g.shots, g.state, g.ads])
	print("PAD RUN ", moved, " m • report ", g.recon.reported, " s • issues ", issues)
	await g.finish_recording(0 if issues.is_empty() else 1)
