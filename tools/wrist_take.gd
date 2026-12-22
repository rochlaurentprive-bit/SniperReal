extends "check_courier.gd"
## Continuous twelve-second shot. Only the controls and look direction are scripted.
const DT = 1. / 24.
const SNAP = [
	14,
	29,
	32,
	35,
	38,
	41,
	46,
	54,
	67,
	87,
	106,
	119,
	127,
	132,
	136,
	142,
	156,
	167,
	175,
	181,
	187,
	192,
	202,
	215,
	233,
	247,
	268,
	275
]
var focus_point
var events = preload("res://check_controls.gd").new()


func pilot(n):
	if n in [29, 127, 206]:
		events.button(g, 3, JOY_BUTTON_X)
	var glass = n >= 146 and n < 181
	var sweep = smoothstep(6., 55., n) * (1. - smoothstep(59., 133., n))
	var to = focus_point - g.cam.position
	var desired = Vector2(atan2(-to.x, -to.z), atan2(to.y, Vector2(to.x, to.z).length()))
	desired += Vector2(-.75, .16) * sweep
	desired += Vector2(.13, .14) * smoothstep(204., 280., n)
	var delta = Vector2(wrapf(g.yaw - desired.x, -PI, PI), g.pitch - desired.y)
	var ratio = tan(deg_to_rad(g.cam.fov) * .5) / tan(deg_to_rad(27.))
	var strength = minf(.66, .25 * delta.length() / (DT * 2.35 * ratio))
	var look = delta.normalized() * lerpf(g.controls.option(2), 1., pow(strength, 1. / 1.8))
	var go = n > 2 and n < 25 or n >= 114 and n < 133 or n >= 260
	var move = Vector2(0, -1).rotated(g.yaw) if go else Vector2.ZERO
	g.walk = g.controls.poll(g, DT, move, look, float(glass), float(n == 176), glass, false)


func run():
	var folder = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	g.tips = false
	var stats = FileAccess.open(folder.path_join("boussole.csv"), FileAccess.WRITE)
	stats.store_line("Image,X,Z,Cap,Azimut,Distance,Poignet,Focale,Tirs,Magasin,Étape")
	var dry = DisplayServer.get_name() == "headless"
	g.deploy()
	g.change("play")
	g.controls.select_device(g, false, 3)
	focus_point = g.target()
	expect(g.pos == g.spawn and g.mission == 0, "origin")
	var dial = g.gun.compass
	for n in 288:
		pilot(n)
		g._process(DT)
		stats.store_csv_line(
			PackedStringArray(
				[
					str(n),
					str(g.pos.x),
					str(g.pos.z),
					str(rad_to_deg(dial.heading)),
					str(rad_to_deg(dial.bearing)) if dial.progress > 0. else "",
					str(dial.distance) if dial.progress > 0. else "",
					str(dial.progress),
					str(g.cam.fov),
					str(g.shots),
					str(g.mag),
					str(g.stage)
				]
			)
		)
		expect(g.state == "play" and g.hp > 0., "play")
		if n >= 43 and n <= 125:
			expect(dial.progress == 1. and g.mag == 5, "reading")
		if n >= 138:
			expect(dial.progress == 0., "return")
		if dry:
			await process_frame
		elif n in SNAP or not "proof" in g.args:
			await RenderingServer.frame_post_draw
			if n in SNAP:
				var file = folder.path_join("cap-%03d.png" % n)
				expect(root.get_texture().get_image().save_png(file) == OK, "save")
	stats.close()
	expect(g.shots == 1 and g.mag == 5 and g.reserve == 29 and g.stage == 1, "reload")
	print(
		"WRIST ", checks, " shots ", g.shots, " mag ", g.mag, " stage ", g.stage, " issues ", issues
	)
	await g.finish_recording(int(not issues.is_empty()))
