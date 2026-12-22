extends "check_dispatch.gd"
## Check reward, clock, scene, skip and archive separately from the full playthrough.
var samples = 0
var atlas = 0
var skips = 0
var mask


func restored(stage):
	expect(
		(
			g.cam.cull_mask == mask
			and not is_instance_valid(stage)
			and not g.ending.postroom
			and not g.mail.room
		),
		"restore"
	)


func room_test(i):
	start(i)
	g.economy = i % 2 == 1
	g.quality()
	g.dispatch.sent = true
	exit_post()
	var film = g.ending
	var scene = film.postroom
	var stage = scene.set_piece
	var time = g.elapsed
	var before = g.record.letters.duplicate()
	expect(
		g.cam.cull_mask == mask and not stage.visible and scene.next == g.dispatch.following(i),
		"aerial"
	)
	var rate = [10, 24, 30, 60, 90][i % 5]
	var struck = -1
	var last = null
	for n in range(4 * rate):
		var t = float(n) / rate
		g.phase = film.CUT + t
		film.sample(g, g.phase)
		expect(scene.ink == (t >= scene.HIT), "ink")
		expect(g.cam.cull_mask == scene.LAYER and stage.visible, "camera")
		expect(scene.key.shadow_enabled != g.economy, "quality")
		if last != null:
			expect(g.cam.position.distance_to(last) < 3.5 / rate, "pan")
		last = g.cam.position
		if scene.ink:
			if struck == -1:
				struck = n
			expect(
				is_instance_valid(scene.voice) and scene.voice.get_meta("clip") == "cachet", "voice"
			)
		if t > 2.82:
			for x in [-1.47, 1.47]:
				for z in [-.84, .84]:
					var p = scene.stamp.get_parent().to_global(Vector3(x, 0, z))
					var screen = g.cam.unproject_position(p)
					var size = root.get_visible_rect().size
					expect(
						Rect2(.005, .115, .99, .77).has_point(screen / size),
						["crop", screen / size]
					)
		samples += 1
	expect(struck == ceili(scene.HIT * rate), "timing")
	expect(g.elapsed == time and before == g.record.letters, "reward freeze")
	g._process(.1)
	restored(stage)
	for t in [1.1, 3.3, 5.2]:
		g.action("rewatch")
		stage = g.ending.postroom.set_piece
		g.phase = t
		g.ending.sample(g, t)
		g.action("back")
		restored(stage)
		expect(g.record.letters == before and g.elapsed == time, "replay freeze")
		skips += 1
	g.action("menu")
	pad_input.button(g, 3, JOY_BUTTON_LEFT_STICK)
	var mail = g.mail
	expect(mail.room and mail.room.index == i and g.cam.cull_mask == scene.LAYER, "L3")
	var old = mail.room.set_piece
	pad_input.button(g, 3, JOY_BUTTON_Y)
	expect(not is_instance_valid(old) and mail.age == 0., "rewind")
	g._process(.05)
	var point = mail.room.landing
	pad_input.button(g, 3, JOY_BUTTON_A)
	expect(
		(
			not mail.room
			and g.state == "intro"
			and g.mission == scene.next
			and g.dispatch.selected == g.mission
		),
		"launch"
	)
	expect(
		g.cam.cull_mask == mask and Vector2(g.spawn.x, g.spawn.z).distance_to(point) < .0001,
		"location"
	)
	atlas += 1


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	mask = g.cam.cull_mask
	print("SCREEN ", root.get_visible_rect().size)
	g.action("letters")
	expect(not g.mail.room, "locked")
	start(0)
	exit_post()
	expect(not g.ending.postroom, "ordinary")
	for i in 25:
		room_test(i)
		await process_frame
	g.action("menu")
	g.action("letters")
	var pos = g.pos
	var page = g.mail.page
	var cleared = g.cleared.duplicate()
	for i in 25:
		var old = g.mail.room.set_piece
		pad_input.button(g, 3, JOY_BUTTON_DPAD_LEFT)
		expect(
			g.mail.page == posmod(page - i - 1, 25) and g.pos == pos and g.cleared == cleared,
			"browse"
		)
		expect(not is_instance_valid(old), "disposed")
		await process_frame
	var last = g.mail.room.set_piece
	g.action("back")
	restored(last)
	print(
		"POSTROOM ",
		checks,
		" checks, poses ",
		samples,
		" skips ",
		skips,
		" destinations ",
		atlas,
		" issues ",
		issues
	)
	await g.finish_recording(0 if issues.is_empty() else 1)
