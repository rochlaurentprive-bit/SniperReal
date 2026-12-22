extends "touch_run.gd"
## Continuous 10 s from the standard mission 01 spawn. No camera writes.
const DT = 1. / 24.
const SNAP = [
	8,
	26,
	47,
	62,
	68,
	72,
	77,
	82,
	87,
	91,
	94,
	98,
	101,
	104,
	107,
	110,
	113,
	116,
	118,
	120,
	122,
	124,
	126,
	128,
	130,
	132,
	134,
	136,
	138,
	140,
	144,
	150,
	160,
	170,
	185,
	198,
	211,
	224
]
var buttons = preload("res://check_controls.gd").new()


func run():
	var folder = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var quick = "proof" in g.args
	var dry = DisplayServer.get_name() == "headless"
	var pad = "pad" in g.args
	g.economy = "eco" in g.args
	g.quality()
	g.deploy()
	g.change("play")
	g.tips = false
	g.controls.select_device(g, not pad, 3)
	if dry and not pad:
		g.hud.buttons["crouch"] = Rect2(865, 510, 78, 78)
	var post = g.dispatch
	var trace = FileAccess.open(folder.path_join("vol.csv"), FileAccess.WRITE)
	trace.store_line("Image,X,Z,Distance,Accroupi,Envoi,Parti,Vol,Hauteur,Trappe,Aile,Contacts,Vie")
	var stop = -1
	var stamp = -1
	print("ROAD ", g.pos, " to ", post.spot, " via ", post.approach)
	for n in 240:
		var distance = Vector2(g.pos.x - post.spot.x, g.pos.z - post.spot.z).length()
		if stop == -1 and distance < 1.22:
			stop = n
		var aim = post.spot + Vector3.UP * .758
		if post.sent:
			aim = aim.lerp(post.rig.bird.global_position, smoothstep(.25, .65, post.age))
			aim = aim.lerp(g.target(), smoothstep(2.35, 4.8, post.age))
		var diff = aim - g.cam.position
		var error = Vector2(
			wrapf(g.yaw - atan2(-diff.x, -diff.z), -PI, PI),
			g.pitch - atan2(diff.y, Vector2(diff.x, diff.z).length())
		)
		var move = n >= 9 and stop == -1
		if pad:
			if n == stop:
				buttons.button(g, 3, JOY_BUTTON_B)
			var strength = minf(1., .32 * error.length() / (DT * 2.35))
			var stick = (
				error.normalized() * lerpf(g.controls.option(2), 1., pow(strength, 1. / 1.8))
			)
			g.walk = g.controls.poll(
				g, DT, Vector2.UP if move else Vector2.ZERO, stick, 0., 0., false, false
			)
		else:
			if n == 0:
				touch(1, Vector2(700, 360), true)
			if n < 239:
				drag(1, (error * .32 / .0033).limit_length(30.))
			else:
				release(1)
			if n == 8:
				touch(0, Vector2(158, 510), true)
			if n == 9:
				drag(0, Vector2(0, -96))
			if n == stop:
				release(0)
				tap("crouch")
			if n == stop + 1:
				release(3)
		g._process(DT)
		if post.sent and stamp == -1:
			stamp = n
		trace.store_csv_line(
			[
				str(n),
				str(g.pos.x),
				str(g.pos.z),
				str(distance),
				str(int(g.crouch)),
				str(post.progress),
				str(int(post.sent)),
				str(post.age),
				str(post.rig.bird.position.y),
				str(post.rig.lid.rotation.x),
				str(post.rig.wings[1].rotation.z),
				str(g.patrol.contacts),
				str(g.hp)
			]
		)
		if not dry and (not quick or n in SNAP):
			await RenderingServer.frame_post_draw
			if (
				n in SNAP
				and (
					root.get_texture().get_image().save_png(folder.path_join("vol-%03d.png" % n))
					!= OK
				)
			):
				errors.append("png")
	trace.close()
	if (
		not post.sent
		or not fingers.is_empty()
		or g.state != "play"
		or g.shots != 0
		or g.record.letters.size() != 0
	):
		errors.append("end")
	print("TAKE ", stop, " sent ", stamp, " at ", g.pos, " life ", g.hp, " errors ", errors)
	if errors.is_empty():
		await continue_route(folder, dry)
	await g.finish_recording(0 if errors.is_empty() else 1)


func continue_route(_folder, _dry):
	pass
