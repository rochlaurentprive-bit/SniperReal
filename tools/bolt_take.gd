extends "touch_run.gd"
## Mission 01. A deterministic first-person shot from the real spawn. Every command
## after deployment is a touchscreen event, including aim and movement.
const STILLS = [
	22,
	32,
	33,
	36,
	39,
	42,
	44,
	45,
	46,
	47,
	49,
	54,
	72,
	110,
	118,
	122,
	125,
	127,
	128,
	130,
	132,
	135,
	139,
	147,
	155,
	162,
	166,
	168,
	180,
	205
]
var point


func drive(frame):
	if frame % 2 == 1:
		release(3)
	match frame:
		2:
			tap("crouch")
		3:
			touch(1, Vector2(750, 359), true)
		32, 68:
			tap("fire")
			print("SHOT ", g.notify)
		96:
			tap("reload")
		162, 192:
			tap("scope")
		202:
			touch(0, Vector2(158, 509), true)
		227:
			release(0)
		231:
			release(1)
	if frame >= 4 and frame < 190:
		var aim = point + Vector3(.92, 0., 0.) * smoothstep(51., 66., frame)
		var delta = aim - g.cam.position
		var dx = wrapf(g.yaw - atan2(-delta.x, -delta.z), -PI, PI)
		var dy = g.pitch - atan2(delta.y, Vector2(delta.x, delta.z).length())
		var gain = (
			.0033 * tan(deg_to_rad(g.cam.fov) * .5) / tan(deg_to_rad(27.)) * lerpf(1., .85, g.ads)
		)
		drag(1, (Vector2(dx, dy) * .21 / gain).limit_length(8.))
	if frame >= 203 and frame < 209:
		drag(0, Vector2(.2, -13.))
	if frame >= 203 and frame < 231:
		drag(1, Vector2(2.4, -.43))


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if g.mission != 0 or not g.exercise or not g.touch or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.tips = false
	point = g.world.fleet.vehicles.back().transform * Vector3(-.492, 2.207, 1.531)
	var proof = "proof" in g.args
	for n in 240:
		drive(n)
		g._process(1. / 24.)
		var save = (
			n in STILLS
			or (
				"study" in g.args
				and ((n >= 162 and n <= 168) or (n >= 192 and n <= 198) or (n >= 119 and n <= 124))
			)
		)
		if not proof or save or n in [0, 31, 67, 95, 161, 191, 201]:
			await RenderingServer.frame_post_draw
		if save:
			if root.get_texture().get_image().save_png(dest.path_join("bolt-%03d.png" % n)) != OK:
				errors.append("write")
	if (
		g.shots != 2
		or g.mag != 5
		or g.reserve != 28
		or g.scope
		or not fingers.is_empty()
		or g.state != "play"
	):
		errors.append(["take", g.shots, g.mag, g.reserve, g.state])
	print(
		"BOLT ",
		actions,
		" events ",
		g.pos.distance_to(g.spawn),
		" metres, downs ",
		g.downs,
		" errors ",
		errors
	)
	if errors.is_empty():
		await g.finish_recording()
	else:
		quit(1)
