extends "touch_run.gd"
## Mission 16 from deployment. All aiming, firing, movement and reloading use
## touch events, including simultaneous drag and scope. No camera override.
const FIRE = 76
const STILLS = [
	8, 32, 46, 49, 55, 59, 61, 66, 72, 75, 76, 79, 88, 101, 114, 125, 136, 155, 183, 210, 250, 276
]


func drive(n):
	if n in [64, 72, 77, 110, 119, 141]:
		release(3)
	match n:
		3:
			touch(1, Vector2(729, 315), true)
		63:
			tap("scope")
		71:
			tap("hold")
		76:
			tap("fire")
		109:
			tap("scope")
		118:
			tap("reload")
		126:
			touch(0, Vector2(153, 514), true)
		127:
			drag(0, Vector2(0, -75))
		140:
			tap("crouch")
		239:
			release(0)
		258:
			release(1)
	if n >= 4 and n < 33:
		drag(1, Vector2(.13, (g.pitch - .055) * .19 / .0033))
	if (n >= 60 and n < FIRE) or (n >= 131 and n < 250):
		var delta = g.target() - g.cam.position
		var dx = wrapf(g.yaw - atan2(-delta.x, -delta.z), -PI, PI)
		var dy = g.pitch - atan2(delta.y + .6 * float(n > 130), Vector2(delta.x, delta.z).length())
		var gain = (
			.0033 * tan(deg_to_rad(g.cam.fov) * .5) / tan(deg_to_rad(27.)) * lerpf(1., .85, g.ads)
		)
		drag(1, (Vector2(dx, dy) * (.46 if n < FIRE else .086) / gain).limit_length(21.))


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not g.touch or g.mission != 15 or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.tips = false
	var heard = 0
	for n in 288:
		var old = g.patrol.heard
		drive(n)
		if n == FIRE:
			heard = g.patrol.heard - old
			print(
				"SHOT frame ",
				n,
				" masked ",
				g.barrage.covered,
				" alerted ",
				heard,
				" stage ",
				g.stage
			)
		g._process(1. / 24.)
		# Give the renderer the first active frame of each flak burst before
		# sampling its glow. Otherwise the first flare is absent at frame 46.
		var warmup = n in [44, 45, 60, 61] and "legacy_proof" not in g.args
		if "proof" not in g.args or warmup or n in STILLS or n in [0, 62, 70, 108, 117, 139]:
			await RenderingServer.frame_post_draw
		if n in STILLS:
			if root.get_texture().get_image().save_png(dest.path_join("snow-%03d.png" % n)) != OK:
				errors.append("save")
	if (
		g.state != "play"
		or g.stage != 1
		or g.radios[0].visible
		or g.shots != 1
		or g.mag != 5
		or g.reserve != 29
		or g.barrage.masked_shots != 1
		or not fingers.is_empty()
	):
		errors.append(
			[g.state, g.stage, g.mag, g.shots, g.reserve, g.barrage.masked_shots, fingers]
		)
	print(
		"SNOW ",
		actions,
		" events, displacement ",
		g.pos.distance_to(g.spawn),
		" m, hp ",
		g.hp,
		" errors ",
		errors
	)
	g.finish_recording(0 if errors.is_empty() else 1)
