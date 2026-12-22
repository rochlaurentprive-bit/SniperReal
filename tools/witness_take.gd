extends "touch_run.gd"
## Mission 01 from spawn. The optional cutaway uses the same touch pilot.
## Restore the player's eye and zoom before each input and perception step.
const STILL = [
	9,
	30,
	52,
	62,
	72,
	76,
	82,
	91,
	99,
	105,
	110,
	115,
	123,
	137,
	153,
	169,
	181,
	194,
	207,
	221,
	234,
	253,
	271
]
var leader
var escort
var outside = false


func drive(n):
	if n in [3, 33, 45, 60, 77, 258]:
		release(3)
	match n:
		2:
			tap("crouch")
		4:
			touch(1, Vector2(729, 315), true)
		32, 257:
			tap("scope")
		44:
			tap("zoom")
		59:
			tap("hold")
		76:
			tap("fire")
		277:
			release(1)
	if n >= 5 and n < 277:
		var goal = escort.body.position + Vector3.UP * 1.13
		var chest = leader.body.position + Vector3(.57, .98 - .43 * leader.body.squat, 0.)
		goal = goal.lerp(chest, smoothstep(78., 97., n))
		var diff = goal - g.cam.position
		var dx = wrapf(g.yaw - atan2(-diff.x, -diff.z), -PI, PI)
		var dy = g.pitch - atan2(diff.y, Vector2(diff.x, diff.z).length())
		var gain = (
			.0033 * tan(deg_to_rad(g.cam.fov) * .5) / tan(deg_to_rad(27.)) * lerpf(1., .85, g.ads)
		)
		drag(1, (Vector2(dx, dy) * .38 / gain).limit_length(25.))


func camera(n):
	var p = leader.body.position
	var eye
	var focus
	var fov
	if n < 96:
		var t = n / 96.
		eye = Vector3(-2.7 + 2.32 * t, 2.67 - t * .89, 20.6)
		focus = (
			escort.body.position.lerp(p, .26) + Vector3.UP * (1.18 - .49 * smoothstep(76., 96., n))
		)
		fov = lerpf(28., 21., t)
	elif n < 145:
		var t = (n - 96.) / 49.
		eye = p + Vector3(1.72 - 1.7 * t, 1.43, 3.05)
		focus = p + Vector3.UP * 1.34
		fov = 28.
	elif n < 187:
		var t = (n - 145.) / 42.
		eye = p + Vector3(-3.2, .69 + t * .56, 2.16 - 1.71 * t)
		focus = p + Vector3.UP * 1.06
		fov = 42.
	else:
		var t = (n - 187.) / 101.
		eye = p + Vector3(3.41 - 1.64 * t, 1.52 - .69 * t, 1.12 + 2.5 * t)
		focus = p.lerp(escort.body.position, .26) + Vector3.UP * (.98 - .34 * leader.body.squat)
		fov = 34.
	g.cam.position = eye
	g.cam.look_at(focus)
	g.cam.fov = fov
	g.gun.hide()
	g.model.actors.detail(g.cam)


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
	leader = g.enemies[0]
	escort = g.enemies[1]
	outside = "cutaway" in g.args
	if outside:
		g.hud.modulate.a = 0.
	var proof = "proof" in g.args
	var signal_peak = 0.
	var crouch_peak = 0.
	var cover = false
	var first = -1
	for n in 288:
		drive(n)
		g.tick(1. / 24.)
		var prior = g.cam.global_transform
		var angle = g.cam.fov
		if outside:
			camera(n)
		else:
			g.model.actors.detail(g.cam)
		g.barrage.detail(g)
		g.audio.update(g, 1. / 24.)
		g.audio.log_frame(g)
		if g.patrol.reports == 1 and first < 0:
			first = n
		cover = cover or g.enemies[2].task == g.patrol.COVER
		signal_peak = maxf(signal_peak, leader.body.signal_arm)
		crouch_peak = maxf(crouch_peak, leader.body.squat)
		if n in STILL:
			print(
				"FRAME ",
				n,
				" ",
				g.downs,
				" ",
				leader.task,
				" ",
				leader.body.position,
				" ",
				leader.body.signal_arm,
				" ",
				leader.body.squat,
				" ",
				g.patrol.status
			)
		if not proof or n in STILL or n in [0, 1, 31, 43, 58, 75, 256]:
			await RenderingServer.frame_post_draw
		if n in STILL:
			if root.get_texture().get_image().save_png(dest.path_join("watch-%03d.png" % n)) != OK:
				errors.append("save")
		if outside:
			g.cam.global_transform = prior
			g.cam.fov = angle
	if (
		g.downs != 1
		or escort.alive
		or g.shots != 1
		or g.barrage.masked_shots != 1
		or g.patrol.heard != 0
		or g.patrol.contacts != 0
		or g.patrol.reports != 1
		or not cover
		or signal_peak < .99
		or crouch_peak < .99
		or g.state != "play"
		or not fingers.is_empty()
	):
		errors.append(
			[
				g.downs,
				g.shots,
				g.barrage.masked_shots,
				g.patrol.heard,
				g.patrol.contacts,
				g.patrol.reports,
				cover,
				signal_peak,
				crouch_peak,
				g.state,
				fingers
			]
		)
	print("WITNESS ", actions, " gestures, first ", first, " cover ", cover, " errors ", errors)
	await g.finish_recording(0 if errors.is_empty() else 1)
