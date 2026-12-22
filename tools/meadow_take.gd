extends "check_courier.gd"
## Run from the original spawn or use a roadside start for the slow take.
## Crouch, observe and shoot using both simulated sticks and the two triggers.
const DT = 1. / 24.
const SHOT = 244
var slow = false
var buttons = preload("res://check_controls.gd").new()
var bed: Vector3
var hidden = 0
var bent = 0


func pilot(n):
	if n == (2 if slow else 111):
		buttons.button(g, 3, JOY_BUTTON_B)
	var spot = bed + Vector3.BACK * .5
	var delta = spot - g.pos
	var plan = Vector2(delta.x, delta.z)
	var walk = Vector2.ZERO
	if n >= 6 and n < 166 and plan.length() > .12:
		walk = plan.normalized().rotated(g.yaw) * clampf(plan.length() * 2., .4, 1.)
	var aim = g.target()
	var glass = n >= 190 and n < 266
	var focus = (
		smoothstep(24. if slow else 50., 72. if slow else 105., n)
		* (1. - smoothstep(131., 172., n))
	)
	var straw = bed + Vector3(0., .91, -1.4)
	var view = aim.lerp(straw, focus)
	if n >= SHOT:
		view = g.enemies[0].body.position + Vector3.UP * 1.32
	var to = view - g.cam.position
	var error = Vector2(
		wrapf(g.yaw - atan2(-to.x, -to.z), -PI, PI),
		g.pitch - atan2(to.y, Vector2(to.x, to.z).length())
	)
	var ratio = tan(deg_to_rad(g.cam.fov) * .5) / tan(deg_to_rad(27.))
	var strength = minf(.55, .25 * error.length() / (DT * 2.35 * ratio))
	var stick = error.normalized() * lerpf(g.controls.option(2), 1., pow(strength, 1. / 1.8))
	g.walk = g.controls.poll(
		g, DT, walk, stick, float(glass), float(n == SHOT), glass, not slow and n < 91
	)


func run():
	var folder = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or g.mission != 0 or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var proof = "proof" in g.args
	var dry = DisplayServer.get_name() == "headless"
	g.tips = false
	g.economy = "eco" in g.args
	g.quality()
	g.deploy()
	g.change("play")
	g.controls.select_device(g, false, 3)
	bed = g.world.reeds.beds[0]
	slow = "slow" in g.args
	if slow:
		place(bed + Vector3.BACK * 5.8)
		g.pitch = -.12
	var trace = FileAccess.open(folder.path_join("herbes.csv"), FileAccess.WRITE)
	trace.store_line("Image,X,Z,Accroupi,Dissimulé,Détection,Tirs,Étape,Vie,Angle")
	var field = g.world.get("sight_cells")
	var r = g.world.reeds
	var start_pos = g.pos
	for n in 288:
		pilot(n)
		g._process(DT)
		var masked = r.concealed and not r.seen
		hidden += int(masked)
		if field and r.bending:
			bent += 1
		trace.store_csv_line(
			PackedStringArray(
				[
					str(n),
					str(g.pos.x),
					str(g.pos.z),
					str(int(g.crouch)),
					str(int(masked)),
					str(g.patrol.level),
					str(g.shots),
					str(g.stage),
					str(g.hp),
					str(g.cam.fov)
				]
			)
		)
		if n % 40 == 0 or n == SHOT:
			print(n, " ", g.pos, " ", masked, " ", g.shots, " ", g.stage, " ", g.hp)
		var snap = (
			n % 12 == 0
			or n in [98, 111, 118, 128, 136, 140, 159, 175, 196, 207, 239, 245, 248, 257, 273]
		)
		if dry:
			await process_frame
		elif not proof or snap:
			await RenderingServer.frame_post_draw
			if snap:
				expect(
					(
						root.get_texture().get_image().save_png(
							folder.path_join("herbes-%03d.png" % n)
						)
						== OK
					),
					"frame"
				)
	trace.close()
	expect((start_pos == g.spawn) != slow and g.state == "play", "deployment")
	expect(g.shots == 1 and g.stage == 1 and g.hp > 0, "progress")
	expect(hidden > 24 if slow else hidden == 0, "concealment")
	if field:
		expect(bent > 24, "trail")
		print(
			"STREAM ",
			field.selections,
			" selections ",
			field.updates,
			" writes ",
			field.bytes_sent,
			" bytes"
		)
	print("MEADOW ", hidden, " hidden ", bent, " moving, issues ", issues)
	await g.finish_recording(0 if issues.is_empty() else 1)
