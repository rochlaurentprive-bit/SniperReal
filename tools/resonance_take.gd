extends "touch_run.gd"
## One continuous take per region. All gestures go through the touch HUD.
const KEYS = [
	4,
	16,
	28,
	32,
	37,
	42,
	45,
	51,
	65,
	70,
	83,
	93,
	100,
	105,
	110,
	120,
	126,
	133,
	137,
	142,
	145,
	146,
	149,
	154,
	160,
	167,
	170,
	184,
	197,
	210,
	226,
	240,
	265,
	276
]
const FIRE = 146


func drive(n):
	if n in [33, 43, 66, 147, 157, 168, 195]:
		release(3)
	match n:
		5:
			touch(1, Vector2(718, 332), true)
		32:
			tap("scope")
		42:
			tap("hold")
		65:
			tap("zoom")
		FIRE:
			tap("fire")
		156:
			tap("hold")
		167:
			tap("scope")
		194:
			tap("reload")
		203:
			touch(0, Vector2(156, 515), true)
		204:
			drag(0, Vector2(0, -78))
		270:
			release(0)
			release(1)
	if (n >= 6 and n < FIRE) or (n >= 195 and n < 264):
		var delta = g.target() - g.cam.position
		var dx = wrapf(g.yaw - atan2(-delta.x, -delta.z), -PI, PI)
		var dy = (
			g.pitch - atan2(delta.y + .78 * float(n > FIRE), Vector2(delta.x, delta.z).length())
		)
		var gain = (
			.0033 * tan(deg_to_rad(g.cam.fov) * .5) / tan(deg_to_rad(27.)) * lerpf(1., .85, g.ads)
		)
		drag(1, (Vector2(dx, dy) * (.33 if n < FIRE else .1) / gain).limit_length(15.))


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not g.touch or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.tips = false
	var top = 0.
	var beats = 0
	for n in 288:
		drive(n)
		if n == FIRE:
			print("WALLS ", g.audio.ear.echoes)
		g._process(1. / 24.)
		top = maxf(top, g.audio.ear.rate)
		if g.audio.ear.pulse == 1.:
			beats += 1
		if "proof" not in g.args or n in KEYS or n in [0, 31, 41, 64, 155, 166, 193]:
			await RenderingServer.frame_post_draw
		if n in KEYS:
			var path = dest.path_join("ear-%03d.png" % n)
			if root.get_texture().get_image().save_png(path) != OK:
				errors.append("save")
	if (
		g.stage != 1
		or g.shots != 1
		or g.state != "play"
		or beats < 5
		or top < 100.
		or g.mag != 5
		or not fingers.is_empty()
	):
		errors.append([g.state, g.shots, g.stage, beats, top, g.mag, fingers])
	print(
		"EAR ",
		g.mission,
		" beats ",
		beats,
		" top ",
		top,
		" actions ",
		actions,
		" distance ",
		g.pos.distance_to(g.spawn),
		" errors ",
		errors
	)
	await g.finish_recording(0 if errors.is_empty() else 1)
