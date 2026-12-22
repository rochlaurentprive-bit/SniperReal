extends "touch_run.gd"
## One continuous take from deployment with assisted framing in this driver only.
const DT = 1. / 24.
var pad_mode = false
var powers = {}


func r3(down):
	var e = InputEventJoypadButton.new()
	e.device = 3
	e.button_index = JOY_BUTTON_RIGHT_STICK
	e.pressed = down
	g._input(e)


func controller(n):
	var look = Vector2.ZERO
	if n == 84 or n == 126:
		r3(true)
	if n == 118 or n == 144:
		r3(false)
	if n >= 84 and n < 117:
		look = Vector2.UP
	elif n >= 126 and n < 143:
		look = Vector2.DOWN * .91
	elif n < 84 or n >= 144:
		var delta = g.target() - g.cam.position
		var error = Vector2(
			wrapf(g.yaw - atan2(-delta.x, -delta.z), -PI, PI),
			g.pitch - atan2(delta.y, Vector2(delta.x, delta.z).length())
		)
		var ratio = tan(deg_to_rad(g.cam.fov) * .5) / tan(deg_to_rad(27.))
		var strength = minf(.54, .27 * error.length() / (DT * 2.35 * ratio))
		look = error.normalized() * lerpf(g.controls.option(2), 1., pow(strength, 1. / 1.8))
	var move = Vector2.UP if n >= 5 and n < 47 else Vector2.ZERO
	g.walk = g.controls.poll(
		g, DT, move, look, float(n >= 60 and n < 193), float(n == 166), n >= 137, false
	)


func screen(n):
	if n == 0:
		return
	if n == 88:
		tap("zoom")
	elif n > 88 and n <= 142:
		drive(110)
		var y = -188. * smoothstep(88., 118., n) + 77. * smoothstep(122., 142., n)
		drag(3, Vector2(0, g.hud.buttons.zoom.get_center().y + y - fingers[3].y))
	else:
		drive(n if n < 119 else n - 24)
	if n == 143:
		release(3)


func run():
	var folder = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or g.mission not in [10, 15] or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	pad_mode = g.mission == 15
	var quick = "proof" in g.args
	var dry = DisplayServer.get_name() == "headless"
	g.economy = "eco" in g.args
	g.quality()
	g.deploy()
	g.change("play")
	g.tips = false
	g.controls.select_device(g, not pad_mode, 3 if pad_mode else -1)
	if dry:
		var points = {
			"crouch": Vector2(904, 549),
			"scope": Vector2(1029, 511),
			"zoom": Vector2(1029, 369),
			"hold": Vector2(150, 327),
			"fire": Vector2(1175, 476),
			"reload": Vector2(1170, 323)
		}
		for k in points:
			g.hud.buttons[k] = Rect2(points[k] - Vector2.ONE * 30, Vector2.ONE * 60)
	var trace = FileAccess.open(folder.path_join("bague.csv"), FileAccess.WRITE)
	trace.store_line("Image,Consigne,Champ,Visée,Réglage,Tirs,Étape,Vie")
	for n in 240:
		if pad_mode:
			controller(n)
		else:
			screen(n)
		g._process(DT)
		var m = g.controls.magnifier
		powers[roundi(10. * g.zoom)] = true
		trace.store_csv_line(
			PackedStringArray(
				[
					str(n),
					str(g.zoom),
					str(g.cam.fov),
					str(g.ads),
					str(int(m.clutch or m.tracking)),
					str(g.shots),
					str(g.stage),
					str(g.hp)
				]
			)
		)
		var snap = n % 12 == 0 or n in [85, 99, 111, 139, 153, 165, 167, 171, 177, 191, 199, 212]
		if dry:
			await process_frame
		elif not quick or snap:
			await RenderingServer.frame_post_draw
			if snap:
				root.get_texture().get_image().save_png(folder.path_join("bague-%03d.png" % n))
	if (
		(not pad_mode and g.downs != 1)
		or g.shots != 1
		or g.stage != 1
		or g.hp <= 0
		or not fingers.is_empty()
		or powers.size() < 22
		or not powers.has(100)
		or not (g.zoom > 7. and g.zoom < 9.)
	):
		errors.append([g.shots, g.stage, g.hp, fingers, powers.size(), g.zoom])
	print(
		"DIAL ", g.mission + 1, " powers ", powers.size(), " setting ", g.zoom, " issues ", errors
	)
	await g.finish_recording(0 if errors.is_empty() else 1)
