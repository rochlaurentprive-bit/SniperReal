extends "bolt_take.gd"
## Two runs from the original spawn. Touch loads both rounds. A simulated
## controller interrupts the reload and moves on to the mission objective.
const DT = 1. / 24.
const SNAP = [
	21,
	32,
	39,
	42,
	43,
	44,
	45,
	46,
	47,
	54,
	72,
	80,
	91,
	96,
	105,
	111,
	115,
	117,
	118,
	119,
	120,
	121,
	122,
	123,
	124,
	125,
	126,
	128,
	131,
	134,
	138,
	141,
	144,
	150,
	156,
	159,
	166,
	180,
	190,
	207,
	225
]
var pad_mode = false
var buttons = preload("res://check_controls.gd").new()


func gamepad(n):
	if n == 2:
		buttons.button(g, 3, JOY_BUTTON_B)
	if n in [96, 118]:
		buttons.button(g, 3, JOY_BUTTON_X)
	var aim = point + Vector3(.92, 0, 0) * smoothstep(51., 66., n)
	var subject = g.enemies[0].body.position + Vector3.UP * 1.35
	aim = aim.lerp(subject, smoothstep(79., 104., n))
	var delta = aim - g.cam.position
	var error = Vector2(
		wrapf(g.yaw - atan2(-delta.x, -delta.z), -PI, PI),
		g.pitch - atan2(delta.y, Vector2(delta.x, delta.z).length())
	)
	var gain = (
		tan(deg_to_rad(g.cam.fov) * .5)
		/ tan(deg_to_rad(27.))
		* lerpf(1., g.controls.option(1), g.ads)
	)
	var amount = minf(1., .32 * error.length() / (DT * 2.35 * gain))
	var stick = error.normalized() * lerpf(g.controls.option(2), 1., pow(amount, 1. / 1.8))
	if n >= 159:
		stick = Vector2(.32, .28) if n >= 202 else Vector2.ZERO
	var move = Vector2.UP * .8 if n >= 192 and n < 232 else Vector2.ZERO
	g.walk = g.controls.poll(
		g,
		DT,
		move,
		stick,
		float(n >= 144 and n < 165),
		float(n in [32, 68, 159]),
		n >= 146 and n < 165,
		false
	)


func run():
	var folder = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if g.mission != 0 or not g.exercise or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var quick = "proof" in g.args
	var dry = DisplayServer.get_name() == "headless"
	pad_mode = "pad" in g.args
	g.economy = "eco" in g.args
	g.quality()
	g.deploy()
	g.change("play")
	g.tips = false
	g.controls.select_device(g, not pad_mode, 3)
	point = g.world.fleet.vehicles.back().transform * Vector3(-.492, 2.207, 1.531)
	var trace = FileAccess.open(folder.path_join("geste.csv"), FileAccess.WRITE)
	trace.store_line(
		"Image,Tirs,Magasin,Réserve,Prévu,Restant,Main,Extraction,Douille,Angle,Étape,Vie"
	)
	for n in 240:
		if pad_mode:
			gamepad(n)
		else:
			drive(n)
		g._process(DT)
		trace.store_csv_line(
			[
				str(n),
				str(g.shots),
				str(g.mag),
				str(g.reserve),
				str(g.feed_count),
				str(g.reload_time),
				str(int(g.gun.round_in.visible)),
				str(int(g.gun.extracted.visible)),
				str(int(g.gun.spent.visible)),
				str(g.cam.fov),
				str(g.stage),
				str(g.hp)
			]
		)
		if n in [32, 68, 96, 117, 118, 122, 143, 159, 190, 239]:
			print(
				"FRAME ",
				n,
				" ammo ",
				g.mag,
				" reserve ",
				g.reserve,
				" feed ",
				g.feed_count,
				" hp ",
				g.hp,
				" stage ",
				g.stage
			)
		if not dry and (not quick or n in SNAP or n in [0, 31, 67, 95, 161, 191, 201]):
			await RenderingServer.frame_post_draw
			if (
				n in SNAP
				and (
					root.get_texture().get_image().save_png(folder.path_join("geste-%03d.png" % n))
					!= OK
				)
			):
				errors.append("write")
	trace.close()
	if (
		g.shots != (3 if pad_mode else 2)
		or g.mag != (3 if pad_mode else 5)
		or g.reserve != (29 if pad_mode else 28)
		or g.state != "play"
		or g.scope
		or not fingers.is_empty()
	):
		errors.append("inventory")
	if pad_mode and g.stage != 1:
		errors.append("objective")
	print("TAKE pad ", pad_mode, " actions ", actions, " errors ", errors)
	await g.finish_recording(0 if errors.is_empty() else 1)
