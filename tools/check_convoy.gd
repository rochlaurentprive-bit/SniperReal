extends SceneTree
var errors = []
var checks = 0
var wheels = 0
var max_gap = -INF
var min_gap = INF
var count = 0
var report: FileAccess


func _initialize():
	call_deferred("run")


func expect(ok, info):
	checks += 1
	if not ok and errors.size() < 15:
		errors.append(info)


func probe(w, node, origin, direction, kind):
	var hit = w.fleet.trace(w, node.transform * origin, node.transform * (origin + direction))
	expect(hit.get("kind", -1) == kind, [w.zone, origin, kind, hit.get("kind", -1)])
	if hit:
		expect(
			absf(hit.normal.length() - 1.) < .001 and hit.normal.dot(node.basis * direction) < 0.,
			"normal"
		)
	return hit


func inspect(g):
	var w = g.world
	var fleet = w.fleet
	var fx = w.impacts
	expect(
		fleet.vehicles.size() == [10, 9, 9, 9, 6][w.zone], ["count", w.zone, fleet.vehicles.size()]
	)
	for mesh in [fleet.CLOSE, fleet.MIDDLE, fleet.DISTANT]:
		var triangles = mesh.surface_get_array_index_len(0) / 3
		expect(
			(
				triangles > 0
				and (
					triangles
					<= (18000 if mesh == fleet.CLOSE else (3600 if mesh == fleet.MIDDLE else 1200))
				)
			),
			"budget"
		)
		expect(mesh.get_surface_count() == 1, "material slots")
	for truck in fleet.vehicles:
		count += 1
		var row = PackedStringArray(
			[g.Campaign.REGIONS[w.zone], str(count), str(truck.position.x), str(truck.position.z)]
		)
		expect(absf(truck.basis.determinant() - 1.) < .0001, "frame")
		for side in [1, -1]:
			for z in fleet.AXLES:
				var p = truck.transform * Vector3(side * .992, .526, z)
				var h = fx.ground(w, p, Vector3.DOWN, 1.)
				var gap = p.y - h.point.y - .53 / h.normal.y
				max_gap = maxf(max_gap, gap)
				min_gap = minf(min_gap, gap)
				wheels += 1
				row.append("%.3f" % (gap * 1000.))
				expect(absf(gap) < .025, ["wheel", w.zone, p, gap])
			var front = probe(
				w, truck, Vector3(side * .514, 2.204, 3.6), Vector3.FORWARD * 3., fx.GLASS
			)
			var door = probe(
				w, truck, Vector3(side * 2., 2.08, .746), Vector3.LEFT * side * 1.2, fx.GLASS
			)
			for hit in [front, door]:
				if not hit.has("pane"):
					continue
				var points = []
				for corner in hit.pane:
					if corner not in points:
						points.append(corner)
					expect(absf((corner - hit.point).dot(hit.normal)) < .001, "plane")
				expect(points.size() == 4, "glass corners")
			probe(w, truck, Vector3(side * 2., 1.39, -1.32), Vector3.LEFT * side * 1.2, fx.WOOD)
		if report:
			report.store_csv_line(row)
		probe(w, truck, Vector3(.191, 1.43, 4.), Vector3.FORWARD * 2., fx.STEEL)
		probe(
			w, truck, Vector3(0., 4., .771), Vector3.DOWN * 2., fx.SNOW if w.zone == 3 else fx.STEEL
		)
	expect(fleet.panes.size() == 8, ["pane count", fleet.panes.size()])
	var node = fleet.vehicles.back()
	g.cam.position = node.transform * Vector3(0, 2., 80.)
	g.cam.look_at(node.position + Vector3.UP * 1.5)
	for lens in [54., 5.4, 54.]:
		g.cam.fov = lens
		g.model.actors.detail(g.cam)
		expect((node.mesh == fleet.CLOSE) == (lens < 10.), "scope detail")
	for mode in [false, true]:
		g.economy = mode
		g.quality()
		for z in [70., 26., 14., 7., 14., 26., 70.]:
			g.cam.position = node.transform * Vector3(0., 1.45, z)
			g.cam.look_at(node.position + node.basis.y * 1.45)
			g.model.actors.detail(g.cam)
			var near = z < 10. if mode else z < 16.
			var model = fleet.DISTANT if z > 35. else (fleet.CLOSE if near else fleet.MIDDLE)
			expect(node.mesh == model, ["switch", mode, z])
	var a = node.transform * Vector3(-.52, 2.24, 4.3)
	var ray = -node.basis.z
	var glass = fx.trace(w, a, ray, 4.)
	expect(glass.get("kind") == fx.GLASS, ["integration", glass.get("kind")])
	if glass.get("kind") != fx.GLASS:
		return
	expect(fx.trace(w, a, ray, 1.).is_empty(), "range")
	for economy in [false, true]:
		g.economy = economy
		g.quality()
		fx.play(g, glass)
		var voice = g.get_child(-1)
		expect(
			(
				voice is AudioStreamPlayer3D
				and voice.position.is_equal_approx(glass.point)
				and voice.get_meta("clip", "") == "impact_glass"
			),
			"localized clip"
		)
		var spray = w.get_child(-1)
		expect(spray is CPUParticles3D and spray.amount == (11 if economy else 23), "fragments")
		var decal = fx.marks.back()
		expect(decal.mesh.get_faces().size() == 6, "fracture")
		for v in decal.mesh.get_faces():
			var point = decal.transform * v - glass.normal * .003
			var found = false
			for corner in glass.pane:
				if point.distance_to(corner) < .001:
					found = true
			expect(found, "clipping")
	fx.reset()
	expect(fx.marks.is_empty(), "retirement")


func run():
	if not "exercise" in OS.get_cmdline_user_args():
		quit(2)
		return
	var destination = OS.get_environment("CAPTURE_DIR")
	if DirAccess.dir_exists_absolute(destination):
		report = FileAccess.open(destination.path_join("Roues.csv"), FileAccess.WRITE)
		if not report:
			quit(2)
			return
		report.store_csv_line(
			PackedStringArray(
				[
					"Front",
					"Véhicule",
					"X (m)",
					"Z (m)",
					"G arrière (mm)",
					"G milieu (mm)",
					"G avant (mm)",
					"D arrière (mm)",
					"D milieu (mm)",
					"D avant (mm)"
				]
			)
		)
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	for z in 5:
		g.change("menu")
		g.mission = z * 5
		g.setup()
		g.deploy()
		g.change("play")
		inspect(g)
		await process_frame
	if report:
		report.close()
	print(
		"CONVOY ",
		checks,
		" checks ",
		count,
		" vehicles ",
		wheels,
		" wheels ",
		min_gap,
		" .. ",
		max_gap,
		" failures ",
		errors
	)
	if errors.is_empty():
		await g.finish_recording()
	else:
		quit(1)
