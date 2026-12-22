extends "check_courier.gd"
## A single uninterrupted run at the first depot. Initial position and
## assisted route are scripted. All actions then go through controller input.
const STILLS = [
	3,
	17,
	32,
	44,
	50,
	52,
	60,
	70,
	81,
	94,
	100,
	102,
	110,
	125,
	140,
	153,
	165,
	179,
	184,
	186,
	195,
	204,
	210,
	221,
	228
]
const DT = 1. / 24.
var input = preload("res://check_controls.gd").new()


func run():
	var folder = OS.get_environment("CAPTURE_DIR")
	if not DirAccess.dir_exists_absolute(folder) or not "exercise" in OS.get_cmdline_user_args():
		quit(2)
		return
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.tips = false
	if g.mission not in [0, 15]:
		quit(2)
		return
	var winter = g.mission == 15
	if winter:
		g.economy = true
		g.quality()
	start(g.mission)
	g.controls.select_device(g, false, 3)
	var depot = g.world.floor_at(Vector3(5 if g.zone % 2 else -5, 0, 17))
	place(depot + Vector3(-.70 if winter else .86, 0, 4.04))
	g.crouch = winter
	var initial = g.pos
	var wood = depot + Vector3(-.15, .46, .683)
	var strap = depot + Vector3(.45, .46, .695)
	var high = g.enemies[0].body.position + Vector3.UP * 1.38
	if winter:
		high = g.radios[0].position + Vector3.UP * 1.20
	var delta = high - g.cam.position
	g.yaw = atan2(-delta.x, -delta.z)
	g.pitch = atan2(delta.y, Vector2(delta.x, delta.z).length())
	var kinds = []
	var quick = "probe" in g.args
	var dry = DisplayServer.get_name() == "headless"
	var trace = FileAccess.open(folder.path_join("depot.csv"), FileAccess.WRITE)
	trace.store_line("Image,X,Y,Z,Angle,Vie,Tirs,Étape")
	var frames = STILLS if winter else STILLS.filter(func(n): return n not in [184, 186])
	for n in 216 if winter else 240:
		if (n == 18 and not winter) or n == 131:
			input.button(g, 3, JOY_BUTTON_B)
		var target = high.lerp(wood, smoothstep(7., 39., float(n)))
		target = target.lerp(strap, smoothstep(66., 88., float(n)))
		target = target.lerp(high, smoothstep(118., 157., float(n)))
		delta = target - g.cam.position
		var turn = Vector2(
			wrapf(g.yaw - atan2(-delta.x, -delta.z), -PI, PI),
			g.pitch - atan2(delta.y, Vector2(delta.x, delta.z).length())
		)
		var gain = tan(deg_to_rad(g.cam.fov) * .5) / tan(deg_to_rad(27.)) * lerpf(1., .85, g.ads)
		var amount = minf(1., .31 * turn.length() / (DT * 2.35 * gain))
		var stick = turn.normalized() * lerpf(.16, 1., pow(amount, 1. / 1.8))
		var walk = Vector2.UP * .59 if n < 30 else Vector2.ZERO
		if n >= 130 and n < 158:
			walk = (Vector2.LEFT if winter else Vector2.RIGHT) * .69
		if n in [50, 100]:
			var hit = g.world.impacts.trace(g.world, g.cam.position, -g.cam.global_basis.z)
			kinds.append(hit.get("kind", -1))
			print("SURFACE ", n, " ", hit)
		g.walk = g.controls.poll(
			g,
			DT,
			walk,
			stick,
			float(n >= 162 and n < 214),
			float(n in [50, 100, 184 if winter else 204]),
			n >= 176,
			false
		)
		g._process(DT)
		trace.store_csv_line(
			[
				str(n),
				str(g.pos.x),
				str(g.pos.y),
				str(g.pos.z),
				str(g.cam.fov),
				str(g.hp),
				str(g.shots),
				str(g.stage)
			]
		)
		if n in frames:
			print("FRAME ", n, " ", g.pos, " ", g.hp, " ", g.shots, " ", g.stage)
		if not dry and (not quick or n in frames):
			await RenderingServer.frame_post_draw
			if n in frames:
				expect(
					(
						root.get_texture().get_image().save_png(
							folder.path_join("depot-%03d.png" % n)
						)
						== OK
					),
					"write"
				)
	trace.close()
	expect(kinds == [0, 1], "wood and steel")
	expect(g.shots == 3 and g.stage == 1 and g.state == "play", "objective")
	expect(initial.distance_to(g.pos) > 2., "walk")
	print("DEPOT ", kinds, " hp ", g.hp, " shots ", g.shots, " stage ", g.stage, " issues ", issues)
	await g.finish_recording(0 if issues.is_empty() else 1)
