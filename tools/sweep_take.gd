extends "touch_run.gd"
## Touch-only withdrawal behind the parked truck. The second view changes
## only the rendering camera, after the simulation step.
const STILLS = [
	12, 32, 43, 48, 54, 58, 63, 70, 81, 92, 108, 120, 137, 150, 175, 192, 204, 219, 235, 252, 273
]


func drive(n):
	if n % 2 == 1:
		release(3)
	match n:
		1:
			touch(0, Vector2(153, 514), true)
		2:
			drag(0, Vector2(0, -76))
			tap("run")
		34:
			drag(0, Vector2(77, 76))
		52:
			release(0)
			tap("crouch")
		57:
			touch(1, Vector2(716, 361), true)
		64:
			touch(0, Vector2(153, 514), true)
		65:
			drag(0, Vector2(0, 76))
		131:
			release(0)
		189:
			touch(0, Vector2(153, 514), true)
		190:
			drag(0, Vector2(-76, 0))
		237:
			release(0)
		238:
			release(1)
		240:
			tap("scope")

	if n >= 58 and n <= 237:
		var t = smoothstep(58., 96., n) - smoothstep(110., 154., n)
		var u = smoothstep(124., 177., n) - smoothstep(191., 236., n)
		var target = .57 * t - .48 * u + .027 * smoothstep(198., 236., n)
		drag(1, Vector2(g.yaw - target, g.pitch + .037 * t - .009) * .21 / g.sensitivity)


func camera(n):
	var a = g.enemies[0].body.position
	var b = g.enemies[1].body.position
	var c = g.enemies[2].body.position
	var eye
	var focus
	var fov
	if n < 70:
		var t = n / 70.
		eye = a + Vector3(-2.15 + 2.83 * t, 1.06 + t * .46, 4.37 - t * 1.82)
		focus = a + Vector3.UP * 1.33
		fov = 27.
	elif n < 111:
		var t = (n - 70.) / 41.
		eye = c + Vector3(2.52 - t * 2., .56 + t * .49, 2.52)
		focus = c + Vector3.UP * .89
		fov = 33.
	elif n < 190:
		var t = (n - 111.) / 79.
		eye = Vector3(-4.18 + 3.4 * t, b.y + 4.83 + 1.6 * t, b.z + 2.85)
		focus = b.lerp(a, .36) + Vector3.UP * .96
		fov = 45.
	else:
		var t = (n - 190.) / 98.
		eye = Vector3(-1.6 + 2.33 * t, a.y + 1.91 - t * .97, a.z + 4.58)
		focus = a + Vector3.UP * 1.12
		fov = 30.
	g.cam.position = eye
	g.cam.look_at(focus)
	g.cam.fov = fov
	g.gun.hide()
	g.model.actors.detail(g.cam)


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not g.touch or g.mission != 0 or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.tips = false
	var outside = "cutaway" in g.args
	if outside:
		g.hud.modulate.a = 0.
	var data = FileAccess.open(dest.path_join("search.csv"), FileAccess.WRITE)
	(
		data
		. store_line(
			"Image,Temps,X,Z,Vie,Contacts,Ratissages,Actif,Zoom,A_X,A_Z,A_Mode,A_Role,A_Vue,A_Xvu,A_Zvu,A_Geste,A_Bas,B_X,B_Z,B_Mode,B_Role,B_Vue,B_Xvu,B_Zvu,B_Geste,B_Bas,C_X,C_Z,C_Mode,C_Role,C_Vue,C_Xvu,C_Zvu,C_Geste,C_Bas"
		)
	)
	for n in 288:
		drive(n)
		g._process(1. / 24.)
		var prior = g.cam.global_transform
		var angle = g.cam.fov
		var visible = g.gun.visible
		if outside:
			camera(n)
		var row = [
			n,
			g.elapsed,
			g.pos.x,
			g.pos.z,
			g.hp,
			g.patrol.contacts,
			g.patrol.sweeps,
			int(g.patrol.sweeping),
			g.ads
		]
		for e in g.enemies.slice(0, 3):
			row.append_array(
				[
					e.body.position.x,
					e.body.position.z,
					e.mode,
					e.sweep,
					int(e.tracked),
					e.memory.x,
					e.memory.z,
					e.body.signal_arm,
					e.body.squat
				]
			)
		data.store_csv_line(PackedStringArray(row))
		if g.patrol.sweeping != (n >= 46 and n < 190) or g.hp != 100:
			errors.append([n, "cover"])
		if (
			n in [54, 92, 150]
			and (not g.enemies[0].sweep or g.enemies[1].sweep != 2 or g.enemies[2].sweep != 3)
		):
			errors.append([n, "formation"])
		if g.state != "play":
			errors.append([n, g.state])
		if "proof" not in g.args or n in STILLS or n in [0, 7, 44, 45, 60, 61, 125, 142]:
			await RenderingServer.frame_post_draw
		if n in STILLS:
			if root.get_texture().get_image().save_png(dest.path_join("sweep-%03d.png" % n)) != OK:
				errors.append(n)
		if outside:
			g.cam.global_transform = prior
			g.cam.fov = angle
			g.gun.visible = visible
	data.close()
	if not fingers.is_empty() or g.shots != 0 or g.patrol.contacts != 1 or g.ads != 1.:
		errors.append([fingers, g.shots])
	print("SWEEP 288 frames ", actions, " inputs, hp ", g.hp, " issues ", errors)
	g.finish_recording(0 if errors.is_empty() else 1)
