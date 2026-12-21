extends SceneTree


func _initialize():
	var grain = Image.create_from_data(
		512,
		512,
		false,
		Image.FORMAT_RGB8,
		FileAccess.get_file_as_bytes("res://build/coachwork.rgb")
	)
	grain.generate_mipmaps()
	var pattern = ImageTexture.create_from_image(grain)
	for lod in ["near", "middle", "far"]:
		var key = "lorry_" + lod
		var data = JSON.parse_string(FileAccess.get_file_as_string("res://build/" + key + ".json"))
		if not data:
			quit(1)
			return
		var vertices = PackedVector3Array()
		var normals = PackedVector3Array()
		var colors = PackedColorArray()
		var finish = PackedVector2Array()
		for row in data[0]:
			vertices.append(Vector3(row[0], row[1], row[2]))
			normals.append(Vector3(row[3], row[4], row[5]))
			colors.append(Color(row[6]))
			finish.append(Vector2(row[7], row[8]))
		var arrays = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_COLOR] = colors
		arrays[Mesh.ARRAY_TEX_UV2] = finish
		arrays[Mesh.ARRAY_INDEX] = PackedInt32Array(data[1])
		var mesh = ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		if lod == "near":
			var paint = ShaderMaterial.new()
			paint.shader = load("res://coachwork.gdshader")
			paint.set_shader_parameter("grain", pattern)
			mesh.surface_set_material(0, paint)
		if ResourceSaver.save(mesh, "res://art/" + key + ".res", ResourceSaver.FLAG_COMPRESS) != OK:
			quit(2)
			return
		print(key, " ", vertices.size(), " vertices")
	quit()
