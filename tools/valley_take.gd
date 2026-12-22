extends "check_courier.gd"
## Five independent insertions, continuous gameplay for five seconds each.
## The pilot knows each target, but uses the game's sticks and triggers.
const DT = 1. / 24.
const SNAP = [4, 12, 19, 28, 36, 43, 52, 61, 70, 78, 83, 85, 93, 101, 107]
var focus_point
var shot = 84


func pilot(n):
	var z = g.zone
	var glass = n >= [55, 130, 56, 52, 64][z] and n < [99, 130, 104, 99, 111][z]
	var sweep = smoothstep(0., 25., n) * (1. - smoothstep(26., 56., n))
	var yaw = [.20, -.32, -.41, .40, -.42][z]
	var to = focus_point - g.cam.position
	var desired = Vector2(atan2(-to.x, -to.z), atan2(to.y, Vector2(to.x, to.z).length()))
	if z == 1:
		desired = Vector2(-.13, .37 - .49 * smoothstep(14., 80., n))
	desired += Vector2(yaw, .23 if z != 1 else .12) * sweep
	var delta = Vector2(wrapf(g.yaw - desired.x, -PI, PI), g.pitch - desired.y)
	var ratio = tan(deg_to_rad(g.cam.fov) * .5) / tan(deg_to_rad(27.))
	var strength = minf(.66, .25 * delta.length() / (DT * 2.35 * ratio))
	var look = delta.normalized() * lerpf(g.controls.option(2), 1., pow(strength, 1. / 1.8))
	var go = n > 2 and n < [40, 110, 41, 39, 51][z]
	var move = Vector2(0, -1).rotated(g.yaw) if go else Vector2.ZERO
	var rt = n == shot and z in [0, 3]
	g.walk = g.controls.poll(g, DT, move, look, float(glass), float(rt), glass, z == 1 and n < 68)


func run():
	var folder = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	g.tips = false
	var stats = FileAccess.open(folder.path_join("vallees.csv"), FileAccess.WRITE)
	stats.store_line("Image,Mission,X,Z,Angle,Vie,Tirs,Étape")
	var dry = DisplayServer.get_name() == "headless"
	for z in 5:
		g.change("menu")
		g.mission = z * 5
		g.setup()
		g.economy = false
		g.quality()
		g.deploy()
		g.change("play")
		g.controls.select_device(g, false, 3)
		focus_point = g.target()
		expect(g.pos == g.spawn, "origin")
		for n in 120:
			pilot(n)
			g._process(DT)
			var f = 120 * z + n
			stats.store_csv_line(
				PackedStringArray(
					[
						str(f),
						str(g.mission + 1),
						str(g.pos.x),
						str(g.pos.z),
						str(g.cam.fov),
						str(g.hp),
						str(g.shots),
						str(g.stage)
					]
				)
			)
			expect(g.state == "play" and g.audio.solo == g.audio.THEMES[z], "deployment")
			if dry:
				await process_frame
			elif n in SNAP or not "proof" in g.args:
				await RenderingServer.frame_post_draw
				if n in SNAP:
					var file = folder.path_join("val-%03d.png" % f)
					expect(root.get_texture().get_image().save_png(file) == OK, "save")
		var walked = g.pos.distance_to(g.spawn)
		print("RUN ", z, " metres ", walked, " shots ", g.shots, " stage ", g.stage, " hp ", g.hp)
		expect(walked > 3. and g.hp > 0, "travel")
		expect(g.shots == int(z in [0, 3]), "trigger")
		expect(g.stage == int(z != 1), "stage")
	stats.close()
	print("VALLEYS ", checks, " issues ", issues)
	await g.finish_recording(int(not issues.is_empty()))
