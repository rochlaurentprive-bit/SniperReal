extends SceneTree
## Prepared corners at the two houses in the first village. After placement
## all motion, optics, trigger and posture use the normal input paths.
const STILLS = [
	5, 17, 22, 26, 30, 38, 45, 53, 61, 69, 78, 88, 96, 104, 111, 122, 135, 151, 166, 189, 221
]
const DT = 1. / 24.
const FIRE = 96
var g
var pad_mode
var key
var errors = []
var input = preload("res://check_controls.gd").new()
var focus_point
var look = Vector2(652, 325)


func _initialize():
	call_deferred("run")


func tap(name):
	if not g.hud.buttons.has(name):
		errors.append(["missing", name])
		return
	var point = g.hud.buttons[name].get_center()
	input.finger(g, 4, point, true)
	input.finger(g, 4, point, false)


func adjust():
	var v = focus_point - g.cam.position
	var diff = Vector2(
		wrapf(g.yaw - atan2(-v.x, -v.z), -PI, PI), g.pitch - atan2(v.y, Vector2(v.x, v.z).length())
	)
	var gain = tan(deg_to_rad(g.cam.fov) * .5) / tan(deg_to_rad(27.)) * lerpf(1., .85, g.ads)
	return .21 * diff / gain


func drive(n):
	var turn = adjust() if n >= 29 and n < FIRE else Vector2.ZERO
	if n >= 155 and n < 189:
		turn = Vector2(-.017 if pad_mode else .017, .0005)
	if pad_mode:
		if n in [18, 120]:
			input.button(g, 3, JOY_BUTTON_DPAD_RIGHT)
		if n == 198:
			input.button(g, 3, JOY_BUTTON_B)
		var amt = minf(1., turn.length() / (DT * 2.35))
		var stick = turn.normalized() * lerpf(.16, 1., pow(amt, 1. / 1.8))
		var movement = Vector2.DOWN * .58 if n >= 159 and n < 192 else Vector2.ZERO
		g.walk = g.controls.poll(
			g,
			DT,
			movement,
			stick,
			float(n >= 44 and n < 109),
			float(n == FIRE),
			n >= 60 and n < 108,
			false
		)
	else:
		if n in [18, 120]:
			tap(key)
		if n in [44, 109]:
			tap("scope")
		if n == 60:
			tap("hold")
		if n == FIRE:
			tap("fire")
		if n in [29, 155]:
			look = Vector2(652, 325)
			input.finger(g, 1, look, true)
		if turn != Vector2.ZERO:
			var drag = InputEventScreenDrag.new()
			drag.index = 1
			drag.relative = (turn / .0033).limit_length(15.)
			look += drag.relative
			drag.position = look
			g._input(drag)
		if n in [FIRE, 189]:
			input.finger(g, 1, look, false)
		if n == 159:
			var home = g.hud.joystick_position()
			input.finger(g, 2, home, true)
			input.drag(g, 2, home + Vector2.DOWN * 48.)
		if n == 192:
			input.finger(g, 2, Vector2.ZERO, false)
		if n == 198:
			tap("crouch")


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or g.mission != 0 or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	g.deploy()
	g.change("play")
	pad_mode = "pad" in g.args
	var quick = "probe" in g.args
	key = "lean_right" if pad_mode else "lean_left"
	g.controls.select_device(g, not pad_mode, 3 if pad_mode else -1)
	g.tips = false
	g.pos = g.world.floor_at(Vector3(-24.10 if pad_mode else 24.10, 0., 17.27))
	var start = g.pos
	var subject = g.enemies[0]
	focus_point = subject.body.position + Vector3.UP * 1.29
	var v = focus_point - (g.pos + Vector3.UP * 1.65)
	g.yaw = atan2(-v.x, -v.z) + (.052 if pad_mode else -.052)
	g.pitch = atan2(v.y, Vector2(v.x, v.z).length()) + .014
	var f = FileAccess.open(dest.path_join("angle.csv"), FileAccess.WRITE)
	f.store_line("Image,Inclinaison,Amplitude,Roulis,LigneLibre,Pieds,Visee,Tirs,Vie")
	for n in 240:
		drive(n)
		g._process(DT)
		if not quick or n in [1, 17, 38, 45, 60, 88, 104, 115, 135, 189, 221]:
			await RenderingServer.frame_post_draw
			if n in STILLS:
				var path = dest.path_join("angle-%03d.png" % n)
				if root.get_texture().get_image().save_png(path) != OK:
					errors.append(path)
		var l = g.controls.lean
		var visible = g.clear_path(g.cam.position, focus_point)
		f.store_csv_line(
			[
				str(n),
				str(l.side),
				str(l.amount),
				str(rad_to_deg(l.roll)),
				str(int(visible)),
				str(start.distance_to(g.pos)),
				str(g.ads),
				str(g.shots),
				str(g.hp)
			]
		)
		if n in [17, 38, 88, 104, 135, 221]:
			print(
				"ANGLE ",
				n,
				" ",
				visible,
				" ",
				l.amount,
				" ",
				g.ads,
				" ",
				g.shots,
				" ",
				g.hp,
				" ",
				g.state,
				" ",
				subject.alive
			)
		if n in [17, 151] and visible:
			errors.append(["cover", n])
		if n in [38, 88] and not visible:
			errors.append(["outside", n])
		if n < 159 and g.pos != start:
			errors.append(["drift", n])
	f.close()
	if (
		g.stage != 1
		or g.shots != 1
		or not g.crouch
		or g.state != "play"
		or start.distance_to(g.pos) < 1.
	):
		errors.append("sequence")
	print("TAKE ", pad_mode, " shots ", g.shots, " objective ", g.stage, " issues ", errors)
	await g.finish_recording(0 if errors.is_empty() else 1)
