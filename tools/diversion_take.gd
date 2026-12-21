extends "touch_run.gd"
## Mission 01 from spawn. Touch events alone move the player, throw, and observe.
const STILLS = [
	18, 54, 132, 166, 184, 194, 208, 230, 241, 258, 276, 300, 323, 344, 364, 379, 394, 424
]
var escort
var origin
var watch
var travel = 0.
var rotation = 0.
var preview
var near = false
var journey = 0.
var response = false


func drive(frame):
	if frame == 186 and not g.lure.curve.is_empty():
		preview = g.lure.curve[-1]
	if frame == 50:
		tap("crouch")
	if frame == 51:
		release(3)
	if frame in [186, 253, 277, 387]:
		release(3)
	match frame:
		4:
			touch(0, Vector2(154, 505), true)
		5:
			drag(0, Vector2(-12, -84))
		151:
			release(0)
		156:
			tap("pebble")
		189:
			touch(1, Vector2(733, 348), true)
		252, 386:
			tap("scope")
		276:
			tap("hold")
		391:
			touch(0, Vector2(154, 505), true)
		392:
			drag(0, Vector2(-68., 41.))
		424:
			release(0)
			release(1)
	if frame >= 157 and frame < 186:
		var goal = Vector2(.25 + g.yaw, g.pitch - .16)
		drag(3, (goal * .17 / .0033).limit_length(6.))
	if frame >= 190 and frame < 424:
		var delta = escort.body.position + Vector3.UP * 1.15 - g.cam.position
		var dx = wrapf(g.yaw - atan2(-delta.x, -delta.z), -PI, PI)
		var dy = g.pitch - atan2(delta.y, Vector2(delta.x, delta.z).length())
		var optics = tan(deg_to_rad(g.cam.fov) * .5) / tan(deg_to_rad(27.))
		var gain = .0033 * optics * lerpf(1., .85, g.ads)
		drag(1, (Vector2(dx + .035 * optics, dy) * .26 / gain).limit_length(6.))


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or g.mission != 0 or not g.touch or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.tips = false
	escort = g.enemies[1]
	var proof = "proof" in g.args
	for n in 432:
		drive(n)
		var previous = g.pos
		g._process(1. / 24.)
		journey += previous.distance_to(g.pos)
		if g.lure.heard and not response:
			origin = escort.body.position
			watch = g.enemies[0].body.position
			rotation = g.enemies[0].body.rotation.y
			if escort.task != g.patrol.CHECK or g.enemies[0].task != g.patrol.WATCH:
				errors.append("roles")
			response = true
			print("START ", n, " ", g.lure.curve[-1], " responses ", g.lure.heard)
		if response:
			travel = maxf(travel, origin.distance_to(escort.body.position))
			near = near or escort.body.glance > .9
			if g.enemies[0].body.position.distance_to(watch) > .001:
				errors.append("watch moved")
		if n in STILLS:
			print(
				"FRAME ",
				n,
				" ",
				g.pos,
				" yaw ",
				g.yaw,
				" pitch ",
				g.pitch,
				" task ",
				escort.task,
				" ",
				escort.body.position,
				" status ",
				g.patrol.status
			)
		if not proof or n in STILLS or n in [0, 2, 49, 151, 155, 251, 275, 385, 390]:
			await RenderingServer.frame_post_draw
		if n in STILLS:
			if (
				root.get_texture().get_image().save_png(dest.path_join("diversion-%03d.png" % n))
				!= OK
			):
				errors.append("write")
	if (
		g.shots
		or g.lure.stock != 2
		or not response
		or g.patrol.contacts
		or g.state != "play"
		or not fingers.is_empty()
		or journey < 12.
	):
		errors.append(
			[g.shots, g.lure.stock, response, g.patrol.contacts, g.state, fingers, journey]
		)
	if (
		travel < 3.
		or not near
		or g.lure.curve[-1].distance_to(preview) > .01
		or g.hp < 100.
		or g.mag != 5
	):
		errors.append(["path", travel, near])
	print(
		"LEAD ",
		travel,
		" m WATCH yaw change ",
		absf(g.enemies[0].body.rotation.y - rotation),
		" rad"
	)
	print(
		"DIVERSION ",
		actions,
		" touches, distance ",
		journey,
		" m, alerts ",
		g.patrol.contacts,
		" errors ",
		errors
	)
	await g.finish_recording(0 if errors.is_empty() else 1)
