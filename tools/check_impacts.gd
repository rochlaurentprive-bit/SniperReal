extends SceneTree
## Exercise visual surface queries separately from gameplay collision tests.
var errors = []
var count = 0


func _initialize():
	call_deferred("run")


func check(ok, label):
	count += 1
	if not ok:
		errors.append(label)


func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	for zone in 5:
		g.mission = zone * 5
		g.deploy()
		g.change("play")
		var w = g.world
		var fx = w.impacts
		var start = Time.get_ticks_usec()
		var hits = []
		for site in 5:
			var flip = 1 if (zone + site) % 2 == 0 else -1
			for j in 5:
				var base = w.floor_at(w.SITES[site] + Vector3(-5 * flip, 0, 9 + j * 2))
				for kind in [fx.WOOD, fx.STEEL]:
					var origin = base + Vector3(.45 if kind == fx.STEEL else 0., .46, .92)
					var hit = fx.trace(w, origin, Vector3.FORWARD)
					check(hit.get("kind") == kind, [zone, site, j, kind, hit])
					if hit.is_empty():
						continue
					check(hit.normal.is_equal_approx(Vector3.BACK), ["normal", hit])
					check(
						absf(hit.point.z - base.z - (.695 if kind == fx.STEEL else .683)) < .001,
						["depth", hit]
					)
					hits.append(hit)
		print(
			"REGION ",
			zone,
			" surfaces ",
			fx.surfaces.size(),
			" mean us per crate ",
			(Time.get_ticks_usec() - start) / 50.
		)
		for spot in [
			Vector2(75.31, 73.17), Vector2(-78.4, 68.12), Vector2(60., 60.), Vector2(61.231, 61.231)
		]:
			var a = Vector3(spot.x, 65., spot.y)
			var ground = fx.trace(w, a, Vector3.DOWN)
			check(
				ground.get("kind") == (fx.SNOW if zone == 3 else fx.SOIL),
				["terrain", zone, spot, ground]
			)
			check(ground.get("normal", Vector3.ZERO).y > .7, ["up", spot])
			check(fx.trace(w, a, Vector3.UP).is_empty(), "sky")
			check(fx.trace(w, a, Vector3.DOWN, 2.).is_empty(), "range")
			if ground:
				fx.play(g, ground)
		if zone == 3:
			check(fx.snow_patches.size() == 15, "snow patches")
			for site in 5:
				var x = 5 if site % 2 == 0 else -5
				for j in 5:
					var lid = w.floor_at(w.SITES[site] + Vector3(x + .05, 0, 9.12 + j * 2))
					var snow = fx.trace(w, lid + Vector3.UP * 2., Vector3.DOWN)
					check(
						(
							snow.get("kind") == fx.SNOW
							and snow.normal.y > .84
							and snow.point.y - lid.y > 1.
						),
						["lid", site, j, snow]
					)
				for side in [-1, 1]:
					var b = w.floor_at(w.SITES[site] + Vector3(side * 6.29, 0, 25.9))
					var drift = fx.trace(w, b + Vector3.UP * 2., Vector3.DOWN)
					check(
						(
							drift.get("kind") == fx.SNOW
							and drift.normal.y > .63
							and drift.point.y - b.y > .18
						),
						["drift", site, side, drift]
					)
		var rot = Basis(Vector3.UP, .41)
		var center = Vector3(0, 42, 0)
		var normal = rot * Vector3.BACK
		fx.register(w, Transform3D(rot * Basis.from_scale(Vector3(2, 2, .2)), center), w.stone)
		var stone = fx.trace(w, center + normal * 3., -normal)
		check(
			stone.get("kind") == fx.STONE and stone.normal.distance_to(normal) < .001,
			["rotation", stone]
		)
		if stone:
			fx.play(g, stone)
		for hit in hits:
			fx.stamp(w, hit)
		check(fx.marks.size() == fx.LIMIT, "pool")
		var p = w.floor_at(Vector3(-5 if zone % 2 == 0 else 5, 0, 17))
		g.cam.position = p + Vector3(0, .44, 1.2)
		g.cam.rotation = Vector3.ZERO
		g.shoot()
		check("Bois" in g.notify, "material label")
		check(g.shots == 1 and g.mag == 4 and g.record.misses == 1, "shot")
		check(
			fx.marks.back().position.distance_to(p + Vector3(0, .44, .687)) < .001, "shot placement"
		)
		g.deploy()
		check(fx.marks.is_empty(), "reset")
		g.change("play")
		await process_frame
	# Isolate five new emitters from ambient audio, snowfall and earlier shots.
	var world = g.world
	var system = world.impacts
	var before = world.get_children()
	var voices = []
	for kind in 5:
		var point = g.cam.position + Vector3(kind - 2., 0., -2.)
		system.play(g, {"kind": kind, "point": point, "normal": Vector3.BACK})
		var voice = g.get_child(-1)
		voices.append(voice)
		check(
			voice is AudioStreamPlayer3D and voice.position.is_equal_approx(point), "spatial sound"
		)
		check(voice.get_meta("clip", "") == "impact_" + system.TYPES[kind], "sample")
		check(not voice.stream.loop and voice.stream.get_length() < .8, "one-shot")
	var bursts = world.get_children().filter(
		func(node): return node is CPUParticles3D and node not in before
	)
	check(bursts.size() == 9, "five sprays and four plumes")
	await create_timer(2.2).timeout
	for node in bursts:
		check(not is_instance_valid(node), "particles retired")
	for voice in voices:
		check(not is_instance_valid(voice), "voice retired")
	check(system.marks.size() == 5, "persistent marks")
	print("IMPACTS ", count, " failures ", errors)
	if errors:
		quit(1)
		return
	await g.finish_recording()
