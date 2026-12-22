extends "touch_run.gd"
## Start near the patrol circuit, with no changes to the guards. Track by touch.
var peak = 0.
var watched = 0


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
	g.controls.select_device(g, true)
	var center = g.World.SITES[g.site()]
	var guard = g.enemies[3 * g.site() + 2]
	g.pos = g.world.floor_at(center + Vector3(1.35, 0., -5.9))
	for block in g.world.blocks:
		if block.grow(.33).has_point(g.pos + Vector3.UP * .64):
			errors.append("blocked")
	g.cam.position = g.pos + Vector3.UP * 1.65
	g.cam.look_at(guard.body.position + Vector3.UP * .94)
	g.pitch = g.cam.rotation.x
	g.yaw = g.cam.rotation.y + .51
	if dry:
		g.hud.buttons["crouch"] = Rect2(865, 510, 78, 78)
	var trace = FileAccess.open(folder.path_join("patrouille.csv"), FileAccess.WRITE)
	trace.store_line("Image,X,Z,Garde X,Garde Z,Droite,Empreintes,Pression,Cordes,Vue,Contacts,Vie")
	for n in 240:
		if n == 1:
			touch(1, Vector2(720, 352), true)
		if n == 6:
			tap("crouch")
		if n == 7:
			release(3)
		if n >= 1 and n < 239:
			var walk = g.world.floor_at(center + Vector3(1.8, 0., -9.))
			var f = smoothstep(65., 107., n) * (1. - smoothstep(141., 208., n))
			var aim = (guard.body.position + Vector3.UP * .92).lerp(walk, f)
			var delta = aim - g.cam.position
			var error = Vector2(
				wrapf(g.yaw - atan2(-delta.x, -delta.z), -PI, PI),
				g.pitch - atan2(delta.y, Vector2(delta.x, delta.z).length())
			)
			drag(1, (error * .14 / .0033).limit_length(10.))
		if n == 239:
			release(1)
		g._process(1. / 24.)
		var boot = g.audio.boots
		var visible = g.clear_path(g.cam.position, guard.body.position + Vector3.UP * 1.1)
		var side = g.cam.to_local(guard.body.position).x
		peak = maxf(peak, boot.approach)
		watched += int(visible)
		trace.store_csv_line(
			PackedStringArray(
				[
					str(n),
					str(g.pos.x),
					str(g.pos.z),
					str(guard.body.position.x),
					str(guard.body.position.z),
					str(side),
					str(boot.count),
					str(boot.approach),
					str(g.audio.score.get_sync_stream_volume(5)),
					str(int(visible)),
					str(g.patrol.contacts),
					str(g.hp)
				]
			)
		)
		var snap = n % 10 == 0 or n in [55, 75, 95, 115, 135, 155, 175, 195, 215, 225]
		if dry:
			await process_frame
		elif not quick or snap:
			await RenderingServer.frame_post_draw
			if snap:
				root.get_texture().get_image().save_png(folder.path_join("garde-%03d.png" % n))
	if watched < 190 or peak < .55 or g.hp < 100. or not g.crouch or not fingers.is_empty():
		errors.append([watched, g.hp, g.patrol.contacts, g.crouch])
	print(
		"STALK ",
		g.mission + 1,
		" visible ",
		watched,
		" steps ",
		g.audio.boots.count,
		" pressure ",
		peak,
		" contacts ",
		g.patrol.contacts,
		" issues ",
		errors
	)
	await g.finish_recording(0 if errors.is_empty() else 1)
