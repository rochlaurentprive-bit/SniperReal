extends "touch_run.gd"
## Track the liaison using touch events or bounded pad axes. This script never
## writes to the camera, courier, player position, enemies or objectives.
const STILLS = [
	6,
	15,
	23,
	34,
	45,
	57,
	68,
	79,
	91,
	100,
	108,
	119,
	131,
	142,
	152,
	162,
	174,
	187,
	199,
	210,
	219,
	228,
	239,
	250,
	264,
	275
]
var pad_run = false
var orders = 0
var focus


func aim_error(n):
	var agent = g.courier.body
	var point = agent.position + Vector3.UP * (1.06 - .33 * agent.squat)
	var dir = point - g.cam.position
	var yaw = atan2(-dir.x, -dir.z)
	var pitch = atan2(dir.y, Vector2(dir.x, dir.z).length())
	var target = focus - g.cam.position
	var t = smoothstep(179., 220., n)
	yaw = lerp_angle(yaw, atan2(-target.x, -target.z), t)
	pitch = lerpf(pitch, atan2(target.y, Vector2(target.x, target.z).length()), t)
	return Vector2(wrapf(g.yaw - yaw, -PI, PI), g.pitch - pitch)


func drive(n):
	var error = aim_error(n)
	if n in [18, 92, 140]:
		orders += 1
		if pad_run:
			var event = InputEventJoypadButton.new()
			event.device = 3
			event.button_index = JOY_BUTTON_DPAD_DOWN
			event.pressed = true
			g._input(event)
			event.pressed = false
			g._input(event)
		else:
			tap("escort")
	if pad_run:
		var move = Vector2.ZERO
		if n >= 69 and n < 128:
			move = Vector2(.31, .94)
		var look = (error * 4.1).limit_length(.8)
		if look.length() > .01:
			look = look.normalized() * (.19 + .81 * pow(look.length(), .55))
		g.walk = g.controls.poll(g, 1. / 24., move, look, 1. if n >= 226 else 0., 0., false, false)
		return
	if n % 2 == 1:
		release(3)
	match n:
		2:
			touch(1, Vector2(716, 361), true)
		68:
			touch(0, Vector2(153, 514), true)
		69:
			drag(0, Vector2(24, 72))
		128:
			release(0)
		225:
			release(1)
		226:
			tap("scope")
	if n >= 3 and n < 225:
		drag(1, (error * .19 / (.0033 * g.sensitivity)).limit_length(15.))


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	pad_run = "pad" in g.args
	if (
		not g.exercise
		or not g.record.has_agent(g.mission)
		or not DirAccess.dir_exists_absolute(dest)
	):
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.tips = false
	if pad_run:
		g.controls.select_device(g, false, 3)
	focus = g.target()
	var c = g.courier
	var data = FileAccess.open(dest.path_join("escort.csv"), FileAccess.WRITE)
	data.store_line(
		"Image,Temps,X,Z,AgentX,AgentZ,Ordre,Distance,Trajet,Accroupi,Salut,Visee,Vie,Etape"
	)
	var waiting
	for n in 288:
		drive(n)
		g._process(1. / 24.)
		if n == 92:
			waiting = c.body.position
		if n in STILLS:
			print(
				n,
				" ",
				c.mode,
				" ",
				c.distance,
				" pos ",
				g.pos,
				" agent ",
				c.body.position,
				" travel ",
				c.traveled,
				" zoom ",
				g.ads,
				" hp ",
				g.hp,
				" stage ",
				g.stage
			)
		if n >= 92 and n < 140 and waiting != c.body.position:
			errors.append([n, "moved"])
		if n == 119 and c.body.squat < .98:
			errors.append([n, "stance"])
		data.store_csv_line(
			PackedStringArray(
				[
					n,
					g.elapsed,
					g.pos.x,
					g.pos.z,
					c.body.position.x,
					c.body.position.z,
					c.mode,
					c.distance,
					c.traveled,
					c.body.squat,
					c.body.signal_arm,
					g.ads,
					g.hp,
					g.stage
				]
			)
		)
		if "proof" not in g.args or n in STILLS or n in [0, 7, 44, 45, 60, 61, 125, 142]:
			await RenderingServer.frame_post_draw
		if n in STILLS:
			if root.get_texture().get_image().save_png(dest.path_join("escort-%03d.png" % n)) != OK:
				errors.append(n)
	data.close()
	if (
		not fingers.is_empty()
		or g.shots
		or c.mode != c.FOLLOW
		or orders != 3
		or c.traveled < 6
		or g.state != "play"
		or g.ads < .99
	):
		errors.append([fingers, g.shots, c.mode, orders, c.traveled, g.state, g.ads])
	print(
		"ESCORT 288 frames ",
		actions,
		" touch events, pad ",
		pad_run,
		" stage ",
		g.stage,
		" issues ",
		errors
	)
	await g.finish_recording(0 if errors.is_empty() else 1)
