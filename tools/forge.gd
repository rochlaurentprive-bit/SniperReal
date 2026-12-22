extends SceneTree
## Precompile the authoring primitives once. Each moving part uses one indexed
## surface. UV2 stores finish ID and finger ID. All data is in part space.
var verts = PackedVector3Array()
var norms = PackedVector3Array()
var weights = PackedVector2Array()
var tags = PackedVector2Array()
var indices = PackedInt32Array()
var build


func collect(root, t, digit = 0, fixed = false):
	fixed = fixed or root.has_meta("fixed")
	for n in root.get_children():
		var xf = t * n.transform
		var index = n.get_meta("digit", digit)
		if n is MeshInstance3D:
			var tag = build.surfaces.find(n.material_override)
			assert(tag >= 0)
			if build.economy:
				if n.material_override == build.thread:
					continue
				if n.mesh is CylinderMesh:
					var radius = n.mesh.bottom_radius
					n.mesh.rings = 0
					n.mesh.radial_segments = 16 if radius >= .021 else (10 if radius >= .009 else 7)
				elif n.mesh is SphereMesh:
					n.mesh.radial_segments = 10
					n.mesh.rings = 5
			var arrays = n.mesh.surface_get_arrays(0)
			var normal = xf.basis.inverse().transposed()
			var start = verts.size()
			for j in arrays[Mesh.ARRAY_VERTEX].size():
				verts.append(xf * arrays[Mesh.ARRAY_VERTEX][j])
				norms.append((normal * arrays[Mesh.ARRAY_NORMAL][j]).normalized())
				tags.append(Vector2(tag, index))
				weights.append(
					(
						arrays[Mesh.ARRAY_TEX_UV][j]
						if n.has_meta("finger")
						else Vector2(float(fixed), 0.)
					)
				)
			for j in arrays[Mesh.ARRAY_INDEX]:
				indices.append(start + j)
		else:
			collect(n, xf, index, fixed)


func _initialize():
	if not "support" in OS.get_cmdline_user_args() and not patina():
		return
	bake()


func patina():
	var bytes = FileAccess.get_file_as_bytes("res://build/patina.rgba")
	if bytes.size() != 512 * 512 * 4:
		push_error("Run python3 tools/patina.py before forge.gd")
		quit(1)
		return false
	var pattern = Image.create_from_data(512, 512, false, Image.FORMAT_RGBA8, bytes)
	pattern.generate_mipmaps()
	if (
		ResourceSaver.save(
			ImageTexture.create_from_image(pattern),
			"res://art/weapon/patina.res",
			ResourceSaver.FLAG_COMPRESS
		)
		!= OK
	):
		quit(1)
		return false
	return true


func bake():
	var w = preload("res://world.gd").new()
	var model = preload("res://models.gd").new(w)
	build = preload("res://armory.gd").new(model)
	for simple in [false, true]:
		build.economy = simple
		if not pack("eco_" if simple else ""):
			quit(1)
			return
	w.free()
	quit()


func pack(prefix):
	for part in ["barrel", "support", "grip", "cuff", "action", "round", "spent"]:
		if "support" in OS.get_cmdline_user_args() and part != "support":
			continue
		var parent = Node3D.new()
		if part in ["round", "spent"]:
			build.cartridge(parent, part == "round")
		else:
			build.call(part, parent)
		verts.clear()
		norms.clear()
		indices.clear()
		tags.clear()
		weights.clear()
		collect(parent, Transform3D.IDENTITY)
		parent.free()
		var mesh = ArrayMesh.new()
		var arrays = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = norms
		arrays[Mesh.ARRAY_INDEX] = indices
		arrays[Mesh.ARRAY_TEX_UV2] = tags
		if part in ["grip", "support"]:
			arrays[Mesh.ARRAY_TEX_UV] = weights
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		print(prefix, part, " ", verts.size(), " vertices ", indices.size() / 3, " triangles")
		if (
			ResourceSaver.save(
				mesh, "res://art/weapon/" + prefix + part + ".res", ResourceSaver.FLAG_COMPRESS
			)
			!= OK
		):
			return false
	return true
