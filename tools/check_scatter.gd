extends "disperse_take.gd"
## Verify actual gameplay input, including the terrain query, hearing,
## the two guards sharing a post and the protected route in each region.
var folder
var dry
var report


func examine(z, eco):
	start(z * 5)
	g.tips = false
	g.economy = eco
	g.quality()
	g.controls.select_device(g, false, 3)
	leader = g.enemies[0]
	var first = -1
	var at = -1
	var stroll = 0.
	var high = 0.
	var heading = Vector3.ZERO
	for n in 219:
		pilot(n)
		var before = leader.body.position
		g._process(DT)
		var ai = g.patrol
		var b = leader.body
		var speed = before.distance_to(b.position) / DT
		var abri = leader.phase == 2 and leader.task == ai.EVADE and leader.protected
		if n == SHOT:
			heading = leader.memory
			expect(
				leader.memory.distance_to(leader.start) < 3. and not leader.follow_up, "no origin"
			)
			for e in g.enemies:
				if e != leader and e.task == ai.EVADE:
					expect(e.shelter.distance_to(leader.shelter) > 1.48, "reserved")
		if n >= SHOT:
			expect(heading == leader.memory and g.patrol.contacts == 0, "no target")
			if first < 0 and speed > .02:
				first = n
			if abri and at < 0:
				at = n
			stroll += speed * DT
			high = maxf(high, absf(b.brace))
		if not dry and n in [84, 115, 156]:
			var prior = g.cam.transform
			var angle = g.cam.fov
			camera(n)
			# The convoy and store sides are mirrored in alternate regions.
			if z % 2 == 1 and n >= 100:
				var p = b.position
				g.cam.position.x = 2. * p.x - g.cam.position.x
				g.cam.look_at(p + Vector3.UP * (1.02 - b.drop_height()))
			await RenderingServer.frame_post_draw
			var file = "post-%d-%d-%03d.png" % [z, int(eco), n]
			expect(root.get_texture().get_image().save_png(folder.path_join(file)) == OK, "PNG")
			g.cam.transform = prior
			g.cam.fov = angle
			g.hud.modulate.a = 1.
	var line = [
		z * 5 + 1,
		int(eco),
		g.shots,
		g.barrage.masked_shots,
		g.patrol.heard,
		g.patrol.contacts,
		g.patrol.startles,
		first,
		at,
		stroll,
		high,
		g.hp
	]
	report.store_csv_line(PackedStringArray(line.map(func(x): return str(x))))
	print("POST ", line)
	expect(first > SHOT and at > first and high > .96 and g.hp == 100., "rush")
	expect(g.shots == 1 and g.barrage.masked_shots == 1 and g.record.misses == 1, "round")
	expect(g.patrol.heard == 0 and g.patrol.contacts == 0, "hidden")
	expect(g.patrol.startles > 0 and not g.patrol.scattering, "release")
	await process_frame


func run():
	folder = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	dry = DisplayServer.get_name() == "headless"
	report = FileAccess.open(folder.path_join("postes.csv"), FileAccess.WRITE)
	(
		report
		. store_line(
			"Mission,Éco,Tirs,Masqués,Départs entendus,Contacts,Réflexes,Image départ,Image abri,Trajet,Protection,Vie"
		)
	)
	for z in 5:
		for eco in [false, true]:
			await examine(z, eco)
	report.close()
	print("SCATTER ", checks, " issues ", issues)
	await g.finish_recording(int(not issues.is_empty()))
