extends SceneTree
## Simulate bounded right stick and LT input. No camera repositioning, no
## rotation writes. Test the slower part of the flight as it climbs away.
var g
var issues = []
var times = []


func _initialize():
	call_deferred("run")


func pad(button):
	var event = InputEventJoypadButton.new()
	event.device = 3
	event.pressed = true
	event.button_index = button
	g._input(event)
	event.pressed = false
	g._input(event)


func track_plane(dt):
	var stick = Vector2.ZERO
	var flight = g.barrage
	var lt = 0.
	if g.elapsed > 2.8 and not flight.aircraft.is_empty():
		var delta = flight.aircraft[1].position - g.cam.position
		var diff = Vector2(
			wrapf(g.yaw - atan2(-delta.x, -delta.z), -PI, PI),
			g.pitch - atan2(delta.y, Vector2(delta.x, delta.z).length())
		)
		lt = 1. if g.elapsed > 4.4 else 0.
		var speed = (
			2.35
			* tan(deg_to_rad(g.cam.fov) * .5)
			/ tan(deg_to_rad(27.))
			* lerpf(1., g.controls.option(1), g.ads)
		)
		var power = pow(clampf(diff.length() * 16. / speed, 0., 1.), 1. / 1.8)
		stick = diff.normalized() * lerpf(g.controls.option(2), 1., power)
	g.controls.poll(g, dt, Vector2.ZERO, stick, lt, 0., false, false)


func follow(dt):
	track_plane(dt)
	g.tick(dt)


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	g.testing = true
	for n in 25:
		g.change("menu")
		g.mission = n
		g.setup()
		g.deploy()
		g.change("play")
		g.controls.select_device(g, false, 3)
		for frame in 270:
			follow(1. / 30.)
			if g.recon.fresh(g):
				break
		if not g.recon.fresh(g) or g.touch or g.shots != 0 or g.pos != g.spawn:
			issues.append([n + 1, g.elapsed, g.pos.distance_to(g.spawn), g.state, g.recon.fresh(g)])
		else:
			times.append(g.elapsed)
			pad(JOY_BUTTON_DPAD_UP)
			pad(JOY_BUTTON_RIGHT_SHOULDER)
			if not g.chart.active or g.chart.ratio != 4.:
				issues.append([n + 1, "chart"])
			pad(JOY_BUTTON_B)
			if g.state != "play" or g.chart.active:
				issues.append([n + 1, "resume"])
		await process_frame
	print(
		"PAD RECON ",
		times.size(),
		" first flybys, min ",
		times.min(),
		" max ",
		times.max(),
		" errors ",
		issues
	)
	await g.finish_recording(0 if issues.is_empty() else 1)
