extends SceneTree
## Inspect the atlas and its geometry, including sight lines from sector corners.
var errors = []
var checks = 0


func _initialize():
	call_deferred("run")


func expect(ok, note):
	checks += 1
	if not ok and errors.size() < 10:
		errors.append(note)


func inspect(g):
	var r = g.world.relief
	var m = r.material
	var atlas = m.get_shader_parameter("ridges")
	expect(atlas.resource_path.ends_with("front_%d.png" % g.zone), "region")
	var full = DisplayServer.get_name() != "headless"
	if full:
		expect(atlas.get_size() == Vector2(4096, 512), "atlas size")
		expect(m.get_shader_parameter("vapour").get_size() == Vector2(256, 256), "mist size")
	var data = r.mesh.surface_get_arrays(0)
	var xyz = data[Mesh.ARRAY_VERTEX]
	var uv = data[Mesh.ARRAY_TEX_UV]
	var indices = data[Mesh.ARRAY_INDEX]
	expect(indices.size() == 3 * 4 * r.SECTORS * 3, "budget")
	expect(xyz.size() == 9 * (r.SECTORS + 1), "vertices")
	var limit = 0.
	for i in range(0, indices.size(), 3):
		var a = xyz[indices[i]]
		var b = xyz[indices[i + 1]]
		var c = xyz[indices[i + 2]]
		expect((b - a).cross(c - a).length() > .05, "degenerate")
	for layer in 3:
		var start = layer * (r.SECTORS + 1) * 3
		for row in 3:
			var k = start + row
			expect(xyz[k].is_equal_approx(xyz[k + 3 * r.SECTORS]), "position seam")
			expect((uv[k + 3 * r.SECTORS] - uv[k]).is_equal_approx(Vector2.RIGHT), "atlas seam")
		for col in r.SECTORS + 1:
			var k = start + col * 3
			expect(xyz[k].y < -100. and xyz[k + 2].y > 50., "skirt")
			for j in 3:
				var p = xyz[k + j]
				var rad = Vector2(p.x, p.z).length()
				expect(rad > 424.4, "outside terrain")
				if layer > 0:
					var near = xyz[k + j - (r.SECTORS + 1) * 3]
					expect(rad > Vector2(near.x, near.z).length() + 100., "layer order")
				for dx in [-195, 195]:
					for dz in [-195, 195]:
						limit = maxf(limit, p.distance_to(Vector3(dx, 0, dz)))
	expect(limit < g.cam.far - 30, "far clip")
	# The dummy renderer returns identity for all MultiMesh instance transforms.
	for patch in g.world.foliage.slice(-2) if full else []:
		for i in patch.multimesh.instance_count:
			var p = patch.multimesh.get_instance_transform(i).origin
			var border = maxf(absf(p.x), absf(p.z))
			expect(border >= 224.99 and border <= 297.01, ["tree outside safe belt", p])
	g.world.focus(1.)
	expect(m.get_shader_parameter("focus") == 1., "scope")
	g.world.focus(0.)
	g._process(1. / 24.)
	var age = m.get_shader_parameter("travel")
	expect(age > 0, "wind")
	g.change("pause")
	g._process(.1)
	expect(m.get_shader_parameter("travel") == age, "pause")
	g.change("play")
	g.economy = true
	g.quality()
	g._process(.1)
	expect(m.get_shader_parameter("economy") and m.get_shader_parameter("travel") == age, "eco")
	g.economy = false
	g.quality()
	g._process(.1)
	expect(m.get_shader_parameter("travel") > age, "resume")
	print(
		"RELIEF ",
		g.zone,
		" maximum ",
		limit,
		" trees ",
		g.world.foliage[-2].multimesh.instance_count + g.world.foliage[-1].multimesh.instance_count
	)


func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for z in 5:
		g.change("menu")
		g.mission = z * 5
		g.setup()
		g.deploy()
		g.change("play")
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
		inspect(g)
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
		else:
			await process_frame
	print("RIDGES ", checks, " errors ", errors)
	g.finish_recording(0 if errors.is_empty() else 1)
