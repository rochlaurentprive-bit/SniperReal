extends SceneTree
## Exercise the three aircraft meshes and time-based wingtip vortex ribbons.
var g
var issues = []
var samples = 0
var checked = 0
var span_error = 0.
var drift = 0.
var ref = {}


func _initialize():
	call_deferred("run")


func check(ok, note):
	checked += 1
	if not ok and issues.size() < 10:
		issues.append([g.mission, note])


func topology():
	var b = g.barrage
	var full = g.ending.FRAME
	var bounds = full.get_aabb()
	for mesh in [full, b.MID, b.FAR]:
		var arrays = mesh.surface_get_arrays(0)
		var vertices = arrays[Mesh.ARRAY_VERTEX]
		var indices = arrays[Mesh.ARRAY_INDEX]
		check(vertices.size() == arrays[Mesh.ARRAY_COLOR].size(), "colors")
		check(vertices.size() == arrays[Mesh.ARRAY_TEX_UV2].size(), "skin")
		var bb = mesh.get_aabb()
		span_error = maxf(
			span_error,
			maxf((bb.position - bounds.position).length(), (bb.end - bounds.end).length())
		)
		for index in indices:
			check(index >= 0 and index < vertices.size(), "index")
		for norm in arrays[Mesh.ARRAY_NORMAL]:
			check(norm.is_finite() and absf(norm.length() - 1.) < .002, "normal")
		print("MODEL ", mesh.resource_path, " triangles ", indices.size() / 3)
	check(span_error < .12, "silhouette")


func deploy(zone, eco):
	g.change("menu")
	g.mission = zone * 5
	g.setup()
	g.economy = eco
	g.quality()
	g.deploy()
	g.change("play")
	g.cam.position = g.spawn + Vector3.UP * 1.65


func test_mesh(eco):
	var b = g.barrage
	g.elapsed = 2.
	b.step(g, .05)
	var body = b.aircraft[0]
	g.cam.fov = 54.
	var scale = 1.25 if eco else 1.
	for probe in [
		[75, b.FAR],
		[116, b.FAR],
		[130, b.MID],
		[116, b.MID],
		[105, b.FAR],
		[245, b.MID],
		[290, b.MID],
		[335, g.ending.FRAME],
		[300, g.ending.FRAME],
		[270, b.MID]
	]:
		var distance = 12.4 * 360. / (tan(deg_to_rad(27.)) * probe[0] * scale)
		g.cam.position = body.position + Vector3.BACK * distance
		b.detail(g)
		check(body.mesh == probe[1], ["boundary", probe[0], body.mesh.resource_path, eco])
		check(b.rotors[0].visible == (body.mesh != b.FAR), "rotor")
	g.cam.position = body.position + Vector3.BACK * 92.
	for fov in [54., 9., 5.4, 54.]:
		g.cam.fov = fov
		b.detail(g)
		check(body.mesh == (b.FAR if fov > 10. else g.ending.FRAME), "zoom")
	check((b.wake == null) == eco, "quality")
	g.change("menu")
	check(b.root == null and b.wake == null and b.aircraft.is_empty(), "cleanup")


func sample(zone, hz):
	var b = g.barrage
	b.stop()
	b.transition({"state": "intro"})
	var dt = 1. / hz
	for i in range(1, 6 * hz + 1):
		g.elapsed = i * dt
		b.step(g, dt)
		b.detail(g)
		if b.wake == null or not b.wake.visible:
			continue
		var w = b.wake
		samples += 1
		for strip in 4:
			var first = strip * w.STRIDE
			var side = 1. if strip % 2 else -1.
			var tip = b.aircraft[strip >> 1].transform * Vector3(side * 6.13, .08, -.69)
			check(w.knots[first].distance_to(tip) < .001, "attachment")
			for j in w.STRIDE:
				var p = w.knots[first + j]
				check(p.is_finite() and w.custom_aabb.has_point(p), "culling")
				if j:
					check(p.distance_to(w.knots[first + j - 1]) < 3.6, "split")
		if i == 2 * hz:
			var points = w.knots.duplicate()
			g.change("pause")
			g._process(.17)
			check(points == w.knots and g.elapsed == 2., "freeze")
			g.change("play")
			if hz == 120:
				ref[zone] = points
			else:
				for j in points.size():
					drift = maxf(drift, points[j].distance_to(ref[zone][j]))
	check(not b.wake.visible, "fade")


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	topology()
	for zone in 5:
		for eco in [true, false]:
			deploy(zone, eco)
			test_mesh(eco)
		deploy(zone, false)
		for hz in [120, 90, 60, 30, 24, 10]:
			sample(zone, hz)
		await process_frame
	check(drift < .12 and samples > 5000, "time invariance")
	print(
		"WAKE tests ",
		checked,
		" frames ",
		samples,
		" bounds ",
		span_error,
		" drift ",
		drift,
		" issues ",
		issues
	)
	await g.finish_recording(0 if issues.is_empty() else 1)
