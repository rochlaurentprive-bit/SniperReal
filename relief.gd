extends MeshInstance3D
## Three ridges beyond the walkable valley. Shared polar seam, one surface.
const SECTORS = 192
const RADII = [465., 760., 1220.]
const ROWS = [128, 160, 224]
const HAZE = [1., .49, 1.13, .95, .88]
var material = ShaderMaterial.new()


func build(zone, sky_light, source):
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var surf = SurfaceTool.new()
	surf.begin(Mesh.PRIMITIVE_TRIANGLES)
	var offset = 0
	for band in 3:
		var radius = RADII[band]
		var rows = ROWS[band]
		for j in SECTORS + 1:
			var u = float(j) / SECTORS
			var angle = float(j % SECTORS) * TAU / SECTORS
			var radial = Vector3(sin(angle), 0., -cos(angle))
			var phase = band * 2.1 + zone * .71
			var meander = .033 * sin(5. * angle + phase) + .021 * cos(11. * angle - phase)
			# Stretch a small opaque skirt down behind the edge of the playable mesh.
			for k in 3:
				var row = [4., 12., float(rows - 3)][k]
				var height = (row - 20.) / 650.
				var distance = radius * (1. + meander + height * .32)
				var p = radial * distance
				p.y = -120. if k == 0 else height * distance
				surf.set_uv(Vector2(u, (offset + rows - row - .5) / 512.))
				surf.set_uv2(Vector2(float(band), height))
				surf.add_vertex(p)
				if j > 0 and k > 0:
					var i = (SECTORS + 1) * 3 * band + j * 3 + k
					for index in [i - 4, i - 3, i, i - 4, i, i - 1]:
						surf.add_index(index)
		offset += rows
	mesh = surf.commit()
	material.shader = preload("res://relief.gdshader")
	material.set_shader_parameter("ridges", load("res://art/relief/front_%d.png" % zone))
	material.set_shader_parameter("vapour", preload("res://art/relief/haze.png"))
	material.set_shader_parameter("veil", HAZE[zone])
	material.set_shader_parameter("air", Color(sky_light[6]))
	material.set_shader_parameter("sunlight", Color(sky_light[2]))
	material.set_shader_parameter("sun_dir", source.transform.basis.z)
	material.set_shader_parameter("scatter", sky_light[9])
	material_override = material


# A belt of trees breaks up the join between the final ground tiles and the
# first ridge. Sampling uses a private generator to preserve all play areas.
func woodland(world):
	var species = [
		["tree_small_02", "pine_tree_01_solo"],
		["pine_tree_01_solo", "tree_small_02"],
		["fir_tree_01_solo", "tree_small_02"],
		["fir_tree_01_solo", "pine_tree_01_solo"],
		["tree_small_02", "fir_tree_01_solo"]
	][world.zone]
	var rng = RandomNumberGenerator.new()
	rng.seed = 194406 + world.zone * 73
	var trees = [[], []]
	for i in [1620, 1180, 2150, 2120, 1330][world.zone]:
		var edge = rng.randi_range(0, 3)
		var along = rng.randf_range(-288., 288.)
		var density = sin(along * .047 + edge + world.zone) + .44 * cos(along * .127)
		var radius = rng.randf_range(244., 296.) - 11. * density
		if radius > 297. or radius < 225.:
			continue
		var p = Vector3(along, 0, -radius).rotated(Vector3.UP, edge * PI * .5)
		var which = 1 if rng.randf() < .28 else 0
		var h = rng.randf_range(8., 17.) + density * 2.4
		if species[which] == "tree_small_02":
			h *= .74
		var w = h * rng.randf_range(.82, 1.24)
		p.y = world.height(p.x, p.z) + h * .445
		trees[which].append(Transform3D(Basis.from_scale(Vector3(w, h, w)), p))
	for idx in 2:
		var m = StandardMaterial3D.new()
		m.albedo_texture = load("res://art/" + species[idx] + ".png")
		m.albedo_color = Color(["a8af79", "b6a46d", "85928a", "a5b8d5", "967b68"][world.zone])
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = .35
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		m.billboard_keep_scale = true
		m.roughness = 1.
		m.metallic_specular = 0.
		world.submit(QuadMesh.new(), m, trees[idx], false)
