extends SceneTree


## Convert the generator output to Godot resources without a runtime JSON parser.
func _initialize():
	var grain = Image.create_from_data(
		256, 256, false, Image.FORMAT_RG8, FileAccess.get_file_as_bytes("res://build/pattern.rg")
	)
	grain.generate_mipmaps()
	var pattern = ImageTexture.create_from_image(grain)
	var kinds = (
		["courier"] if "courier" in OS.get_cmdline_user_args() else ["guard", "officer", "courier"]
	)
	for kind in kinds:
		for lod in ["near", "far"]:
			var key = kind + "_" + lod
			var data = JSON.parse_string(
				FileAccess.get_file_as_string("res://build/" + key + ".json")
			)
			if not data:
				quit(1)
				return
			var vertices = PackedVector3Array()
			var normals = PackedVector3Array()
			var colors = PackedColorArray()
			var uv = PackedVector2Array()
			var material = PackedVector2Array()
			var bones = PackedInt32Array()
			var weights = PackedFloat32Array()
			for row in data[0]:
				vertices.append(Vector3(row[0], row[1], row[2]))
				normals.append(Vector3(row[3], row[4], row[5]))
				colors.append(Color(row[6], row[7], row[8]))
				uv.append(Vector2(row[0] + row[2] * .8, row[1] + row[2] * .34) * 3.7)
				material.append(Vector2(row[10], row[11]))
				bones.append_array(PackedInt32Array([int(row[9]), 0, 0, 0]))
				weights.append_array(PackedFloat32Array([1., 0., 0., 0.]))
			var arrays = []
			arrays.resize(Mesh.ARRAY_MAX)
			arrays[Mesh.ARRAY_VERTEX] = vertices
			arrays[Mesh.ARRAY_NORMAL] = normals
			arrays[Mesh.ARRAY_COLOR] = colors
			arrays[Mesh.ARRAY_BONES] = bones
			arrays[Mesh.ARRAY_WEIGHTS] = weights
			arrays[Mesh.ARRAY_INDEX] = PackedInt32Array(data[1])
			var mesh = ArrayMesh.new()
			if lod == "near":
				arrays[Mesh.ARRAY_TEX_UV] = uv
				arrays[Mesh.ARRAY_TEX_UV2] = material
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			var paint = StandardMaterial3D.new()
			paint.vertex_color_use_as_albedo = true
			paint.vertex_color_is_srgb = true
			paint.roughness = .84
			if lod == "near":
				paint = ShaderMaterial.new()
				paint.shader = load("res://uniform.gdshader")
				paint.set_shader_parameter("pattern", pattern)
			mesh.surface_set_material(0, paint)
			if (
				ResourceSaver.save(mesh, "res://art/" + key + ".res", ResourceSaver.FLAG_COMPRESS)
				!= OK
			):
				quit(2)
				return
			print(key, " ", vertices.size(), " vertices")
	quit()
