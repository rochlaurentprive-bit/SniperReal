extends "touch_run.gd"
## Complete Le clocher muet from deployment, then select the next mission.
## Only the test supplies these gestures. The camera is never set in this take.
var won = -1
var report = -1
var departure = -1
var distance = 0.
var taps = 0


func drive(n):
	if n in [14, 26, 43, 53, 57]:
		release(3)
	match n:
		3:
			touch(1, Vector2(709, 344), true)
		13:
			tap("scope")
		25:
			tap("hold")
		42:
			tap("fire")
		52:
			tap("scope")
		56:
			tap("run")
		58:
			touch(0, Vector2(157, 527), true)
		59:
			drag(0, Vector2(0, -84))
	if n >= 4 and n < 42:
		var delta = g.target() - g.cam.position
		var dx = wrapf(g.yaw - atan2(-delta.x, -delta.z), -PI, PI)
		var dy = g.pitch - atan2(delta.y, Vector2(delta.x, delta.z).length())
		var gain = (
			.0033 * tan(deg_to_rad(g.cam.fov) * .5) / tan(deg_to_rad(27.)) * lerpf(1., .85, g.ads)
		)
		drag(1, (Vector2(dx, dy) * .38 / gain).limit_length(10.))
	if n >= 55 and g.state == "play":
		var delta = g.target() - g.cam.position
		var dx = wrapf(g.yaw - atan2(-delta.x, -delta.z), -PI, PI)
		var dy = g.pitch - atan2(delta.y + .96, Vector2(delta.x, delta.z).length())
		drag(1, (Vector2(dx, dy) * .18 / .0033).limit_length(16.))
	if n == won + 1 and won >= 0:
		release(0)
		release(1)
	if report >= 0:
		if n == report + 64:
			tap("accept")
		if n == report + 65:
			release(3)


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not g.touch or g.mission != 0 or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.tips = false
	for n in 480:
		drive(n)
		var old = g.pos
		var playing = g.state == "play"
		g._process(1. / 24.)
		if playing:
			distance += g.pos.distance_to(old)
		if n % 40 == 0:
			print("STEP ", n, " ", g.state, " ", g.pos, " goal ", g.goal(), " ", g.shots, " ", g.hp)
		if won < 0 and g.state == "win":
			won = n
			print(
				"VICTORY ",
				n,
				" ",
				g.elapsed,
				" ",
				g.record.last,
				" ",
				g.shots,
				" ",
				g.patrol.contacts
			)
			if g.downs != 1 or g.shots != 1 or g.cleared != [0] or not g.ending.active:
				errors.append("result")
		if g.state == "win" and not g.ending.active and report < 0:
			report = n
		if departure < 0 and g.state == "intro":
			departure = n
		var still = n in [7, 37, 42, 46, 61, 94, 140, 175, 465]
		if won >= 0 and n - won in [12, 38, 57, 67, 80, 95, 117, 148, 178]:
			still = true
		if "proof" not in g.args or still or n in [0, 12, 24, 41, 51, 55, 58] or n == report:
			await RenderingServer.frame_post_draw
		if still:
			root.get_texture().get_image().save_png(dest.path_join("return-%03d.png" % n))
	if (
		won < 0
		or report < won
		or departure < report
		or not fingers.is_empty()
		or g.mission != 1
		or g.state != "intro"
		or g.elapsed != 0.
	):
		errors.append([won, report, departure, fingers, g.mission, g.state, g.elapsed])
	print(
		"RETURN ",
		actions,
		" events ",
		distance,
		" m frames ",
		won,
		" ",
		report,
		" ",
		departure,
		" errors ",
		errors
	)
	await g.finish_recording(0 if errors.is_empty() else 1)
