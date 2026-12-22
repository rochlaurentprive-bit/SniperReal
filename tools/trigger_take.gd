extends "resonance_take.gd"
## Exercise the same shot timing and audio measurements as resonance_take.
## Controller axes enter poll() as in check_recon_pad. No physical device.
var pad_mode = false
var canceled_once = false
var fine_frames = 0


func button(key):
	var e = InputEventJoypadButton.new()
	e.device = 7
	e.button_index = key
	e.pressed = true
	g._input(e)
	e.pressed = false
	g._input(e)


func vector_to_goal(n):
	var delta = g.target() - g.cam.position
	return Vector2(
		wrapf(g.yaw - atan2(-delta.x, -delta.z), -PI, PI),
		g.pitch - atan2(delta.y + .78 * float(n > FIRE), Vector2(delta.x, delta.z).length())
	)


func gamepad(n):
	if n == 65:
		button(JOY_BUTTON_Y)
	if n == 194:
		button(JOY_BUTTON_X)
	var lt = 1. if n >= 32 and n < 167 else 0.
	var rt = 0.
	if n >= 48 and n < 62:
		rt = .52
	elif n >= 82 and n < FIRE:
		rt = lerpf(.27, .77, float(n - 82) / (FIRE - 82))
	elif n >= FIRE and n < 154:
		rt = 1.
	var look = Vector2.ZERO
	if (n >= 6 and n < FIRE) or (n >= 195 and n < 264):
		var delta = vector_to_goal(n)
		var gain = (
			tan(deg_to_rad(g.cam.fov) * .5)
			/ tan(deg_to_rad(27.))
			* lerpf(1., g.controls.option(1), g.ads)
		)
		if rt >= .23:
			gain *= g.controls.option(8)
		var magnitude = clampf(
			delta.length() * (.28 if n < FIRE else .1) / (2.35 * gain / 24.), 0., 1.
		)
		look = delta.normalized() * lerpf(g.controls.option(2), 1., pow(magnitude, 1. / 1.8))
	var move = Vector2.UP if n >= 204 and n < 270 else Vector2.ZERO
	g.walk = g.controls.poll(g, 1. / 24., move, look, lt, rt, n >= 42 and n < 156, false)
	if n == 62:
		canceled_once = not g.controls.trigger.fine() and g.shots == 0


func screen(n):
	if n < 48 or n >= 155:
		if n == 155:
			touch(1, Vector2(718, 332), true)
		super.drive(n)
		return
	match n:
		48:
			release(1)
			tap("fire")
		54, 55, 56, 57:
			drag(3, Vector2(0, 26))
		62:
			canceled_once = g.controls.trigger.canceled and g.shots == 0
			release(3)
		65:
			tap("zoom")
		66:
			release(3)
			touch(1, Vector2(718, 332), true)
		82:
			release(1)
			tap("fire")
		FIRE:
			release(3)
	if n >= 66 and n < FIRE:
		var gain = (
			.0033
			* tan(deg_to_rad(g.cam.fov) * .5)
			/ tan(deg_to_rad(27.))
			* lerpf(1., g.controls.option(1), g.ads)
		)
		if n >= 82:
			gain *= g.controls.option(8)
		drag(3 if n >= 82 else 1, (vector_to_goal(n) * .33 / gain).limit_length(12.))


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if (
		not g.exercise
		or not g.touch
		or g.mission not in [0, 15]
		or not DirAccess.dir_exists_absolute(dest)
	):
		quit(2)
		return
	pad_mode = g.mission == 0
	g.action("controls")
	for i in 1 if pad_mode else 2:
		g.action("opt_8_1")
	g.action("controls")
	g.deploy()
	g.change("play")
	g.tips = false
	if pad_mode:
		g.controls.select_device(g, false, 7)
	for n in 288:
		if pad_mode:
			gamepad(n)
		else:
			screen(n)
		g._process(1. / 24.)
		if n == 60 or n == 145 or n == FIRE:
			print(
				"STATE ",
				n,
				" ",
				g.controls.trigger.fine(),
				" ",
				g.controls.trigger.canceled,
				" ",
				g.shots,
				" ",
				g.stage
			)
		if g.controls.trigger.fine():
			fine_frames += 1
		if g.shots != int(n >= FIRE) and errors.is_empty():
			errors.append(["timing", n, g.shots])
		if "proof" not in g.args or n in KEYS or n in [0, 31, 41, 47, 59, 64, 81, 155, 166, 193]:
			await RenderingServer.frame_post_draw
		if n in KEYS or n == 59:
			var path = dest.path_join("ear-%03d.png" % n)
			if root.get_texture().get_image().save_png(path) != OK:
				errors.append("save")
	if (
		not canceled_once
		or fine_frames < 65
		or g.stage != 1
		or g.shots != 1
		or g.state != "play"
		or g.mag != 5
		or g.zoom != 10
		or not fingers.is_empty()
		or g.pos.distance_to(g.spawn) < 8.
	):
		errors.append(
			[canceled_once, fine_frames, g.stage, g.shots, g.state, g.mag, g.zoom, fingers]
		)
	print(
		"TRIGGER ",
		g.mission,
		" fine ",
		fine_frames,
		" canceled ",
		canceled_once,
		" moved ",
		g.pos.distance_to(g.spawn),
		" errors ",
		errors
	)
	await g.finish_recording(0 if errors.is_empty() else 1)
