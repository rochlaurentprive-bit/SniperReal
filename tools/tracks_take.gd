extends "touch_run.gd"
## Normal start in the Ardennes. Both sticks, crouch, sprint and triggers.
const DT = 1. / 24.
var buttons = preload("res://check_controls.gd").new()
var bank
var progress = []
var peak = 0.


func steer(aim, move, scope, shoot, fast):
	var delta = aim - g.cam.position
	var error = Vector2(
		wrapf(g.yaw - atan2(-delta.x, -delta.z), -PI, PI),
		g.pitch - atan2(delta.y, Vector2(delta.x, delta.z).length())
	)
	var ratio = tan(deg_to_rad(g.cam.fov) * .5) / tan(deg_to_rad(27.))
	var strength = minf(.8, .235 * error.length() / (DT * 2.35 * ratio))
	var stick = error.normalized() * lerpf(g.controls.option(2), 1., pow(strength, 1. / 1.8))
	g.walk = g.controls.poll(
		g, DT, move.rotated(g.yaw), stick, 1. if scope else 0., 1. if shoot else 0., scope, fast
	)


func crossing(n):
	if n in [49, 123, 168]:
		buttons.button(g, 3, JOY_BUTTON_B)
	var aim = bank + Vector3(0., 0., -30.)
	var move = Vector2.ZERO
	if n >= 6 and n < 37:
		move = Vector2(1., -.24).normalized()
	if n == 49:
		bank = g.pos
	if n >= 50 and n < 114:
		move = Vector2.DOWN
	var focus = smoothstep(49., 78., n) * (1. - smoothstep(113., 145., n))
	var floor_point = g.world.floor_at(g.pos + Vector3(0, 0, -1.25))
	aim = aim.lerp(g.target(), smoothstep(26., 49., n))
	aim = (
		g.cam.position
		+ g.cam.position.direction_to(aim).slerp(g.cam.position.direction_to(floor_point), focus)
	)
	if n >= 131 and n < 202:
		move = Vector2(-.18, -1.).normalized()
	if n >= 241:
		aim = g.radios[0].position + Vector3.UP * 1.21
	steer(aim, move, n >= 252 and n < 334, n == 304, n >= 139 and n < 166)


func run():
	var folder = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var quick = "proof" in g.args
	var dry = DisplayServer.get_name() == "headless"
	g.economy = "eco" in g.args
	g.quality()
	g.deploy()
	g.change("play")
	g.tips = false
	g.controls.select_device(g, false, 3)
	bank = g.spawn
	var trace = FileAccess.open(folder.path_join("piste.csv"), FileAccess.WRITE)
	trace.store_line("Image,X,Z,Accroupi,Empreintes,Pression,Cordes,Tirs,Objectif,Vie")
	var start = g.pos
	for n in 360:
		crossing(n)
		g._process(DT)
		var boot = g.audio.boots
		peak = maxf(peak, boot.approach)
		trace.store_csv_line(
			PackedStringArray(
				[
					str(n),
					str(g.pos.x),
					str(g.pos.z),
					str(int(g.crouch)),
					str(boot.count),
					str(boot.approach),
					str(g.audio.score.get_sync_stream_volume(5)),
					str(g.shots),
					str(g.stage),
					str(g.hp)
				]
			)
		)
		if n % 40 == 0 or n == 304:
			print(
				n,
				" ",
				g.pos,
				" ",
				g.yaw,
				" pitch ",
				g.pitch,
				" ",
				g.stage,
				" hp ",
				g.hp,
				" count ",
				boot.count,
				" value ",
				peak
			)
		var snap = n % 12 == 0 or n in [85, 94, 104, 109, 305, 308, 314, 320, 344]
		if dry:
			await process_frame
		elif not quick or snap:
			await RenderingServer.frame_post_draw
			if snap:
				root.get_texture().get_image().save_png(folder.path_join("piste-%03d.png" % n))
	if g.stage != 1 or g.shots != 1 or g.hp <= 0 or g.audio.boots.count < 24 or start != g.spawn:
		errors.append([g.stage, g.shots, g.hp, g.audio.boots.count, start, g.spawn])
	print(
		"TRACKS ",
		g.mission + 1,
		" steps ",
		g.audio.boots.count,
		" pressure ",
		peak,
		" issues ",
		errors
	)
	await g.finish_recording(0 if errors.is_empty() else 1)
