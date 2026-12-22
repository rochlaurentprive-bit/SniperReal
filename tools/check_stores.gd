extends "check_courier.gd"
## Exercise the true buffers of both templates in all five scenes. No wall
## or hit queries may change as the lens swaps a depot's render mesh.
var tests = 0
var sectors = 0
var switches = 0


func verify(condition, label):
	tests += 1
	expect(condition, label)


func inspect(mesh):
	verify(mesh.get_surface_count() == 1, "one material")
	var data = mesh.surface_get_arrays(0)
	var points = data[Mesh.ARRAY_VERTEX]
	var normals = data[Mesh.ARRAY_NORMAL]
	var indices = data[Mesh.ARRAY_INDEX]
	var tags = data[Mesh.ARRAY_TEX_UV2]
	var bounds = mesh.get_aabb().grow(.001)
	var faces = 0
	for i in range(0, indices.size(), 3):
		var a = points[indices[i]]
		var b = points[indices[i + 1]]
		var c = points[indices[i + 2]]
		var face = (c - a).cross(b - a)
		if face.length_squared() < .00000000000001:
			continue
		faces += 1
		for j in 3:
			var k = indices[i + j]
			verify(bounds.has_point(points[k]), "bounds")
			verify(normals[k].is_normalized() and face.dot(normals[k]) > 0., "normal")
			verify(tags[k].x in [0., 1.] and tags[k].y > 0., "finish")
	verify(faces > 0, "solid")
	return indices.size() / 3


func check_lens(w, index):
	var stores = w.stores
	var node = stores.depots[index]
	verify(node.multimesh.instance_count == 5, "count")
	verify(node.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "single caster")
	var center = node.position + stores.CENTER
	for eco in [false, true]:
		g.economy = eco
		g.quality()
		var e = 5.5 if eco else 10.
		for fov in [54., 9., 5.4]:
			var scale_ = tan(deg_to_rad(fov) * .5)
			for step in [
				[e + 3., false], [e + 1., false], [e - .1, true], [e + 1., true], [e + 3., false]
			]:
				g.cam.position = center + Vector3.BACK * step[0] / scale_
				g.cam.rotation = Vector3.ZERO
				g.cam.fov = fov
				g.model.actors.detail(g.cam)
				var detailed = node.multimesh.mesh == stores.full
				verify(detailed == step[1], ["lens", index, eco, fov, step])
				switches += 1
		for z in [54., 9., 5.4]:
			g.cam.fov = z
			g.cam.position = center + Vector3.BACK * 36.
			g.cam.rotation = Vector3.ZERO
			g.model.actors.detail(g.cam)
			verify((node.multimesh.mesh == stores.full) == (z != 54.), "zoom restore")
			g.cam.rotation.y = PI
			g.model.actors.detail(g.cam)
			verify(node.multimesh.mesh == stores.low, "turn away")
	for j in 5:
		var base = stores.origins[index * 5 + j]
		verify(
			w.blocks.has(AABB(base + stores.CENTER - stores.CORE * .5, stores.CORE)), "collision"
		)
		for side in [-1, 1]:
			for x in [-.45, 0., .45]:
				var start_ = base + Vector3(x, .46, side * .94)
				var result = w.impacts.trace(w, start_, Vector3.FORWARD * side)
				verify(
					result.get("kind") == (w.impacts.WOOD if x == 0. else w.impacts.STEEL),
					"material"
				)


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for z in 5:
		start(z * 5)
		var w = g.world
		var s = w.stores
		verify(s.depots.size() == 5 and s.origins.size() == 25, "layout")
		var before = w.blocks.duplicate()
		var high = inspect(s.full)
		var low = inspect(s.low)
		verify(low == 60 and high < 1200 and high > low, "budget")
		var caster_count = 0
		for n in w.get_children():
			if n is MultiMeshInstance3D and n.multimesh.mesh is BoxMesh:
				if n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
					caster_count += n.multimesh.instance_count
					sectors += 1
				else:
					caster_count -= n.multimesh.instance_count
					verify(
						n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "duplicate"
					)
		verify(caster_count == 25, "one proxy per crate")
		for i in 5:
			check_lens(w, i)
		verify(w.blocks == before, "geometry unchanged")
		print("SITE ", z, " triangles ", high, " / ", low, " issues ", issues)
		await process_frame
	print(
		"STORES ",
		tests,
		" checks, ",
		sectors,
		" shadow cells, ",
		switches,
		" poses, issues ",
		issues
	)
	await g.finish_recording(0 if issues.is_empty() else 1)
