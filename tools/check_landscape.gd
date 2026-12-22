extends SceneTree
## Check actual mesh buffers, shared seams, camera transitions and shadow bindings.
var checks = 0
var errors = []
var shared = 0
var switches = 0
var peak = 0.
var max_step = 0.


func _initialize():
	call_deferred("run")


func expect(ok, key):
	checks += 1
	if not ok and errors.size() < 8:
		errors.append(key)


func topology(grid, ids, center):
	var area = 0
	var edges = {}
	for i in range(0, ids.size(), 3):
		var a = ids[i]
		var b = ids[i + 1]
		var c = ids[i + 2]
		var triangle = []
		for k in [a, b, c]:
			var v = grid[k]
			triangle.append(Vector2(v.x, v.z))
		var cross = (triangle[1] - triangle[0]).cross(triangle[2] - triangle[0])
		expect(cross > 0., "winding")
		area += int(cross)
		for pair in [Vector2i(a, b), Vector2i(b, c), Vector2i(c, a)]:
			var edge = Vector2i(mini(pair.x, pair.y), maxi(pair.x, pair.y))
			edges[edge] = edges.get(edge, 0) + 1
	expect(area == 2 * 120 * 120, "area")
	var boundary = 0
	for edge in edges:
		var a = grid[edge.x]
		var b = grid[edge.y]
		var outside = (
			(a.x == b.x and absf(a.x - center.x) == 60.)
			or (a.z == b.z and absf(a.z - center.y) == 60.)
		)
		expect(edges[edge] == (1 if outside else 2), "manifold")
		if outside:
			boundary += 1
			expect(Vector2(a.x - b.x, a.z - b.z).length() == 3., "boundary step")
	expect(boundary == 160, "seam count")


func inspect(g):
	var land = g.world.landscape
	expect(land.tiles.size() == 25, "tile count")
	var perimeter = {}
	var first = true
	for item in land.tiles:
		var high = item.high.surface_get_arrays(0)
		var low = item.low.surface_get_arrays(0)
		var v = high[Mesh.ARRAY_VERTEX]
		var step = high[Mesh.ARRAY_TEX_UV]
		if first:
			topology(v, high[Mesh.ARRAY_INDEX], item.center)
			topology(low[Mesh.ARRAY_VERTEX], low[Mesh.ARRAY_INDEX], item.center)
			first = false
		expect(
			high[Mesh.ARRAY_INDEX].size() == 9600 and low[Mesh.ARRAY_INDEX].size() == 3096,
			"indices"
		)
		expect(v.size() == 1681 and low[Mesh.ARRAY_VERTEX].size() == 597, "vertices")
		for k in v.size():
			var p = v[k]
			expect(absf(g.world.height(p.x, p.z) - p.y) < .00001, "height")
			var off = (k / land.N % 2) * land.N + k % land.N % 2
			var h = (v[k - off].y + v[k + off].y) * .5
			expect(absf(h - p.y - step[k].x) < .00001, "midpoint")
			var delta = absf(step[k].x)
			peak = maxf(peak, delta)
			# Maximum vertical change in a single frame at walking speed.
			max_step = maxf(max_step, delta * 1.5 * 3.65 / (24. * (land.FLAT - land.FULL)))
		for i in land.samples.size():
			var k = land.samples[i]
			var p = v[k]
			expect(
				low[Mesh.ARRAY_VERTEX][i] == p and low[Mesh.ARRAY_TEX_UV][i] == step[k],
				"low sample"
			)
			if absf(p.x - item.center.x) != 60. and absf(p.z - item.center.y) != 60.:
				continue
			var point = Vector2(p.x, p.z)
			var profile = Vector2(p.y, step[k].x)
			if perimeter.has(point):
				expect(perimeter[point] == profile, "different shared heights")
				shared += 1
			perimeter[point] = profile
	for actor in g.model.actors.actors:
		if not is_instance_valid(actor.root):
			continue
		for j in actor.nodes.size():
			var mesh = actor.nodes[j]
			var shade = mesh.get_child(0)
			expect(
				(
					mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					and shade.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
				),
				"shadow mode"
			)
			expect(
				shade.mesh == actor.parts[j][1][1] and shade.transform == Transform3D.IDENTITY,
				"shared caster"
			)
			if actor.root is Skeleton3D:
				expect(
					shade.skin == mesh.skin and shade.get_node(shade.skeleton) == actor.root, "skin"
				)
	for fov in [54., 42., 21., 9., 5.4, 54.]:
		for x in range(-188, 189, 8):
			g.cam.position = Vector3(x, 7., 90. * sin(x * .03))
			g.cam.fov = fov
			g.model.actors.detail(g.cam)
			var p = Vector2(g.cam.position.x, g.cam.position.z)
			var limits = land.paint.get_shader_parameter("morph")
			expect(land.paint.get_shader_parameter("observer") == p, "observer")
			for item in land.tiles:
				var distance_ = (abs(item.center - p) - Vector2(60, 60)).max(Vector2.ZERO).length()
				var low = item.node.mesh == item.low
				if low:
					switches += 1
					expect(distance_ >= limits.y and fov > 9., "early switch")
				else:
					expect(distance_ < limits.y * 1.05, "late switch")


func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for zone in 5:
		g.change("menu")
		g.mission = zone * 5
		g.setup()
		g.deploy()
		g.change("play")
		inspect(g)
		print("ZONE ", zone, " ", checks, " ", errors)
		await process_frame
	expect(shared == 8120 and switches > 0, "seams and compact tiles")
	print(
		"LAND ",
		checks,
		" shared ",
		shared,
		" compact ",
		switches,
		" peak ",
		peak,
		" step ",
		max_step,
		" errors ",
		errors
	)
	await g.finish_recording(0 if errors.is_empty() else 1)
