extends "check_courier.gd"
## Independently test the conservative filter against each camera plane.
## Hardware renderers also expose the resulting MultiMesh transform buffer.
var visited = 0
var rejected = 0
var poses = 0
var submitted = 0
var writes = 0
var cpu_us = 0
var rendered = false
var capacity = 0
var chunks = 0


func blades(r):
	var p = r.beds[0]
	var mm = r.groups[0].multimesh
	for i in 3:
		var a = r.shapes[i].surface_get_arrays(0)
		expect(a[Mesh.ARRAY_INDEX].size() == 3 * [112, 64, 20][i], "triangles")
		for vertex in a[Mesh.ARRAY_VERTEX]:
			expect(vertex.is_finite() and vertex.y < 1.45, "finite")
	for pair in [[0, 0], [12, 0], [14, 1], [12, 1], [10, 0], [30, 2], [26, 2], [23, 1], [26, 1]]:
		r.detail(p + Vector3.BACK * pair[0], tan(deg_to_rad(27.)))
		expect(mm.mesh == r.shapes[pair[1]], ["tier", pair])
	for power in [6., 8.4, 10.]:
		r.detail(p + Vector3.BACK * 58., tan(deg_to_rad(27. / power)))
		expect(mm.mesh == r.shapes[0], "restore")
	for hz in [24, 30, 60, 90, 120]:
		r.reset()
		for i in hz:
			r.disturb(p + Vector3.RIGHT * (float(i) / hz), 1. / hz, true)
		expect(r.bending and r.trail[0].z > .5 and r.trail[0].w == 0., "track")
		r.disturb(p + Vector3.BACK * 9., 1. / hz, true)
		expect(not r.bending and r.trail[0] == Vector4.ZERO, "cut")
		for i in hz:
			r.disturb(p + Vector3.BACK * (float(i) / hz), 1. / hz, true)
		expect(r.bending, "turn")
		for i in hz * 2:
			r.disturb(p + Vector3.BACK, 1. / hz, true)
		expect(not r.bending and r.linger == 0, "recovery")
	r.reset()


func check_frame(cache, aspect, full):
	var f = g.cam.global_transform.affine_inverse()
	var scale_ = tan(deg_to_rad(g.cam.fov) * .5)
	var time = Time.get_ticks_usec()
	cache.detail(f, scale_, aspect)
	cpu_us += Time.get_ticks_usec() - time
	var count = cache.updates
	cache.detail(f, scale_, aspect)
	expect(count == cache.updates, "unnecessary upload")
	var planes = [
		Vector3(1, 0, scale_ * aspect),
		Vector3(-1, 0, scale_ * aspect),
		Vector3(0, 1, scale_),
		Vector3(0, -1, scale_),
		Vector3.BACK
	]
	for batch in cache.batches:
		var expected = 0
		var data = PackedFloat32Array()
		if rendered and full:
			data = batch.mesh.buffer
		for i in batch.cells.size():
			var cell = batch.cells[i]
			visited += 1
			if (batch.mask & (1 << i)) == 0:
				rejected += 1
				# Reject only if all eight corners lie outside one half-space.
				var clipped = false
				for normal in planes:
					var outside = true
					for j in 8:
						if normal.dot(f * cell.box.get_endpoint(j)) <= 0.:
							outside = false
							break
					if outside:
						clipped = true
						break
				expect(clipped, "false rejection")
			else:
				var buf = cell.light if cache.simple and batch.grass else cell.full
				if rendered and full and not buf.is_empty():
					expect(data.slice(expected, expected + buf.size()) == buf, "transform upload")
				expected += buf.size()
		expect(expected == batch.mesh.visible_instance_count * 12, "instance count")
	poses += 1


func inspect():
	var cache = g.world.sight_cells
	expect(cache.batches.size() > 12, "batches")
	for batch in cache.batches:
		var size = 0
		var low = 0
		for cell in batch.cells:
			chunks += 1
			size += cell.full.size() / 12
			low += cell.light.size() / 12
		expect(size == batch.mesh.instance_count, "capacity")
		capacity += size
		if batch.grass:
			expect(low == int(size * .58), "same economy subset")
	for eco in [false, true, false]:
		g.economy = eco
		g.quality()
		for i in 36:
			g.cam.position = g.world.SITES[i % 5] + Vector3(5., 7., 30.)
			g.cam.rotation = Vector3(.5 * sin(i * .56), i * TAU / 36., .04 * cos(i * .8))
			g.cam.fov = [54., 43., 9., 6.5, 5.4][i % 5]
			var aspect = [16. / 9., 4. / 3., 20. / 9.][i % 3]
			check_frame(cache, aspect, i % 7 == 0)
			if i % 6 == 0:
				var before = cache.selections
				g.cam.position.x += .416
				g.cam.rotate_y(.0139)
				check_frame(cache, aspect, false)
				expect(cache.selections == before, "subthreshold movement")
	submitted += cache.bytes_sent
	writes += cache.updates


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	rendered = DisplayServer.get_name() != "headless"
	for z in 5:
		start(z * 5)
		blades(g.world.reeds)
		inspect()
		print("FIELD ", z, " ", checks, " ", issues)
		if DisplayServer.get_name() == "headless":
			await process_frame
		else:
			# Let the compatibility renderer finish its environment passes
			# before the next region frees the current sky.
			for frame in 4:
				await RenderingServer.frame_post_draw
	expect(poses == 630 and rejected > visited * .4 and writes > 0, "coverage")
	print(
		"CELLS ",
		checks,
		" poses ",
		poses,
		" instances ",
		capacity,
		" cells ",
		chunks,
		" tested ",
		visited,
		" rejected ",
		rejected,
		" updates ",
		writes,
		" bytes ",
		submitted,
		" time_us ",
		cpu_us,
		" rendered ",
		rendered,
		" issues ",
		issues
	)
	await g.finish_recording(0 if issues.is_empty() else 1)
