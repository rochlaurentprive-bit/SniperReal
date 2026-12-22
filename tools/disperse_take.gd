extends "check_courier.gd"
## Mission 01. Only the look stick is assisted. The optional second camera is
## installed after perception and audio, then restored before the next step.
const DT = 1. / 24.
const SHOT = 76
const SNAP = [
	11,
	24,
	42,
	57,
	65,
	74,
	77,
	80,
	84,
	88,
	92,
	97,
	103,
	112,
	119,
	125,
	131,
	139,
	148,
	157,
	166,
	174,
	183,
	192,
	203,
	213,
	221,
	233,
	245,
	262,
	275
]
var leader
var events = preload("res://check_controls.gd").new()


func pilot(n):
	if n == 18:
		events.button(g, 3, JOY_BUTTON_B)
	if n == 47:
		events.button(g, 3, JOY_BUTTON_Y)
	var glass = n >= 29 and n < 229
	var point = leader.body.position + Vector3.UP * (1.22 - leader.body.drop_height())
	point.x += -.93 * smoothstep(43., 66., n) * (1. - smoothstep(77., 102., n))
	point.y += 6. * (1. - smoothstep(2., 31., n)) + 7. * smoothstep(236., 277., n)
	var to = point - g.cam.position
	var desired = Vector2(atan2(-to.x, -to.z), atan2(to.y, Vector2(to.x, to.z).length()))
	var delta = Vector2(wrapf(g.yaw - desired.x, -PI, PI), g.pitch - desired.y)
	var ratio = tan(deg_to_rad(g.cam.fov) * .5) / tan(deg_to_rad(27.))
	var strength = minf(.95, .37 * delta.length() / (DT * 2.35 * ratio))
	var look = delta.normalized() * lerpf(g.controls.option(2), 1., pow(strength, 1. / 1.8))
	var move = Vector2(0, -1).rotated(g.yaw) if n > 2 and n < 17 or n >= 240 else Vector2.ZERO
	g.walk = g.controls.poll(g, DT, move, look, float(glass), float(n == SHOT), glass, false)


func camera(n):
	var p = leader.body.position
	var low = leader.body.drop_height()
	var focus = p + Vector3.UP * (1.17 - low)
	var offset
	if n < 61:
		var t = smoothstep(0., 66., n)
		offset = Vector3(3.6, 1.01, 6.7).lerp(Vector3(1.5, 1.6, 3.36), t)
		g.cam.fov = 34.
	elif n < 99:
		var t = (n - 61.) / 38.
		offset = Vector3(-1.82 + t * .93, 1.46 - .52 * t, 2.36)
		focus.y += .16
		g.cam.fov = 32.
	elif n < 134:
		offset = Vector3(-2.93, .83, 1.19)
		focus.y -= .17
		g.cam.fov = 39.
	elif n < 206:
		var t = (n - 134.) / 72.
		offset = Vector3(2.93 - t * 1.98, 1.86 - t * .77, -2.75)
		focus.y -= .12
		g.cam.fov = 38.
	else:
		var t = (n - 206.) / 82.
		offset = Vector3(3. + t * 2., 1.72 + t * .98, .38 + t * .9)
		g.cam.fov = 33. + t * 8.
	g.cam.position = p + offset
	g.cam.look_at(focus)
	g.gun.hide()
	g.hud.modulate.a = 0.
	g.model.actors.detail(g.cam)
	g.world.grove.detail(g.cam.position, g.economy)


func run():
	var out = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not DirAccess.dir_exists_absolute(out):
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.tips = false
	g.controls.select_device(g, false, 3)
	leader = g.enemies[0]
	var dry = DisplayServer.get_name() == "headless"
	var outside = "cutaway" in g.args
	var baseline = "baseline" in g.args
	var record = FileAccess.open(out.path_join("dispersion.csv"), FileAccess.WRITE)
	record.store_line(
		"Image,X,Z,PosteX,PosteZ,Hauteur,Protection,Phase,Abri,Départ entendu,Contact,Vie,Tirs"
	)
	var peak = 0.
	var safe = false
	for n in 288:
		pilot(n)
		g._process(DT)
		var b = leader.body
		var duck = 0. if baseline else absf(b.brace)
		var at_cover = (
			not baseline
			and leader.protected
			and leader.phase == 2
			and leader.task == g.patrol.EVADE
		)
		peak = maxf(peak, duck)
		safe = safe or at_cover
		var fields = [
			n,
			g.pos.x,
			g.pos.z,
			b.position.x,
			b.position.z,
			1.87 - b.drop_height(),
			duck,
			leader.phase,
			int(at_cover),
			g.patrol.heard,
			g.patrol.contacts,
			g.hp,
			g.shots
		]
		record.store_csv_line(PackedStringArray(fields.map(func(x): return str(x))))
		if n in [SHOT, 85, 112, 144, 170, 212, 241]:
			print(
				n,
				" ",
				b.position,
				" target ",
				leader.get("shelter"),
				" moving ",
				leader.path.size(),
				" cover ",
				at_cover,
				" task ",
				leader.task,
				" heard ",
				g.patrol.heard,
				" masked ",
				g.barrage.masked_shots,
				" startles ",
				g.patrol.get("startles")
			)
		expect(g.state == "play" and g.hp == 100. and g.downs == 0, "play")
		var pose = g.cam.transform
		var fov = g.cam.fov
		var visible = g.gun.visible
		if outside:
			camera(n)
		if dry:
			await process_frame
		elif n in SNAP or not "proof" in g.args:
			await RenderingServer.frame_post_draw
			if n in SNAP:
				expect(
					(
						root.get_texture().get_image().save_png(out.path_join("run-%03d.png" % n))
						== OK
					),
					"snapshot"
				)
		if outside:
			g.cam.transform = pose
			g.cam.fov = fov
			g.gun.visible = visible
	record.close()
	expect(g.shots == 1 and g.barrage.masked_shots == 1 and g.record.misses == 1, "masked miss")
	expect(g.patrol.heard == 0 and g.patrol.contacts == 0, "quiet")
	expect(baseline or peak > .97 and safe, "reaction")
	print("DISPERSION ", checks, " issues ", issues)
	await g.finish_recording(int(not issues.is_empty()))
