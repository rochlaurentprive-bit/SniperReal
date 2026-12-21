extends RefCounted
## Dressing for the five fronts. Keep decorative randomness independent of
## patrols and houses. Distances and dimensions are in metres.

const LIGHTS = [
	# Solar elevation, azimuth, colour, intensity, ambient, fill, haze, density, sky yaw, sun scatter
	[14., -125., "ffcf90", 1.96, "a3b6c9", .47, "cbbb9e", .0048, -.75, .17],
	[52., 58., "ffe3b9", 1.46, "bad4f4", .48, "c3d3d3", .0028, -1.7, .06],
	[18., 139., "f9d1a1", 1.35, "93acc6", .5, "afbec2", .0085, -2.5, .07],
	[9., -77., "fcb38b", 1.18, "a5b8dc", .53, "8c9fb9", .0068, .37, .02],
	[7., 153., "ff985e", 2.05, "979ebe", .35, "b0917b", .0062, -2.25, .21]
]
var random = RandomNumberGenerator.new()
var shutter
var bulbs
var scrub = []
var crop = []
var firs = []
var crown = []
var trunks = []
var lamps = []
var straw
var sleeper


func light(env, sun, zone):
	var profile = LIGHTS[zone]
	env.sky_rotation.y = profile[8]
	env.background_energy_multiplier = [1.06, 1.01, .86, .51, .79][zone]
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(profile[4])
	env.ambient_light_energy = profile[5]
	env.fog_enabled = true
	env.fog_light_color = Color(profile[6])
	env.fog_density = profile[7]
	env.fog_sky_affect = .16
	env.fog_sun_scatter = profile[9]
	sun.rotation_degrees = Vector3(-profile[0], profile[1], 0)
	sun.light_color = Color(profile[2])
	sun.light_energy = profile[3]
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 106
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS


func prepare(w):
	random.seed = 44660 + w.zone
	shutter = w.mat(
		["535e56", "69928c", "753d30", "4c554f", "52463d"][w.zone], "wood_table_worn", .41
	)
	bulbs = w.mat("ffc176")
	bulbs.emission_enabled = true
	bulbs.emission = Color("ffae51")
	bulbs.emission_energy_multiplier = 1.5
	straw = w.mat("dfb769", "grass_ground", .45)
	sleeper = w.mat("654b3b", "bark_brown_01", .51)


func facade(w, p, h, floors):
	# Local joinery, overhanging sills, shutters and a handful of lit rooms.
	for sign_ in [-1, 1]:
		var z = sign_ * 3.63
		w.box(w, p + Vector3(0, .12, z), Vector3(1.97, .28, .96), w.stone)
		for side in [-1, 1]:
			w.box(
				w,
				p + Vector3(side * 3.93, h * .5, z),
				Vector3(.22, h + .12, .24),
				w.stone if w.zone == 1 else sleeper
			)
		match w.zone:
			0:
				if floors > 1:
					w.box(w, p + Vector3(0, 3.35, z), Vector3(8.15, .21, .18), sleeper)
					for j in [-1, 1]:
						w.box(w, p + Vector3(j * 1.28, 4.86, z), Vector3(.14, 3.14, .15), sleeper)
						w.box(
							w,
							p + Vector3(j * 1.25, 4.86, z),
							Vector3(.14, 3.36, .16),
							sleeper,
							Vector3(0, 0, j * .36)
						)
			1:
				w.box(w, p + Vector3(0, h - .2, z), Vector3(8.55, .16, .57), w.roof)
				for i in 11:
					w.box(w, p + Vector3(.72 * (i - 5), h - .33, z), Vector3(.16, .19, .5), w.plank)
			2:
				for i in floors:
					w.box(
						w, p + Vector3(0, (i + 1) * 3.2 - .26, z), Vector3(8.89, .26, .3), sleeper
					)
			3, 4:
				if random.randf() < .47:
					var x = 2.52 * sign_
					w.box(w, p + Vector3(x, 1.65, z), Vector3(.88, 1.37, .035), bulbs)
					w.box(
						w, p + Vector3(x, 1.65, z + sign_ * .03), Vector3(.074, 1.48, .09), w.dark
					)
					w.box(w, p + Vector3(x, 1.74, z + sign_ * .03), Vector3(1, .08, .09), w.dark)


func plant(w, group, p, width, height, offset = .46):
	var floor_pos = w.floor_at(p)
	group.append(
		Transform3D(
			Basis.from_scale(Vector3(width, height, width)),
			floor_pos + Vector3.UP * height * offset
		)
	)
	if height > 1.25:
		w.shade_patch(floor_pos, .22, .22, minf(2., height * .28), .49)


func local_detail(w, p, index, flip):
	match w.zone:
		0:
			bocage(w, p, index)
		1:
			vineyard(w, p, index)
		2:
			timber(w, p, index)
		3:
			outpost(w, p, index)
			lids(w, p, flip)
		4:
			foundry(w, p, index, flip)


func bocage(w, p, index):
	for sign_ in [-1, 1]:
		for i in 58:
			if i in [17, 18, 19, 20, 41, 42, 43, 44]:
				continue
			var z = 13 + i * .83
			var q = p + Vector3(sign_ * (7.3 + random.randf_range(-.5, .5)), 0, z)
			plant(w, scrub, q, random.randf_range(2., 3.2), random.randf_range(1.34, 2.37), .39)
		for i in 6:
			var offset = Vector3(
				sign_ * random.randf_range(13., 33.), 0, random.randf_range(28., 55.)
			)
			var b = w.floor_at(p + offset)
			var a = random.randf_range(-.5, .5)
			for j in 2:
				w.box(
					w,
					b + Vector3(0, .38 + j * .68, 0),
					Vector3(2.33 - j * .66, .74, 1.6 - j * .46),
					straw,
					Vector3(0, a, 0)
				)
			w.shade_patch(b, 2., 1.4, 1., .43)
		for j in 4:
			var b = p + Vector3(sign_ * (11 + j * 2), 0, 23 + j * 10)
			plant(w, crown, b, 9., random.randf_range(6., 10.))
	if index == 0:
		for i in 8:
			var b = Vector3(4.65 + .3 * sin(i), 0, 43. + i * 1.7)
			plant(w, scrub, b, 2.1, 1.19, .41)


func vineyard(w, p, index):
	for side in [-1, 1]:
		for j in 6:
			var q = p + Vector3(side * (5.6 + .34 * j), 0, 19 + 7 * j)
			# Narrow evergreen silhouettes along the farm track.
			plant(w, firs, q, 5.8, random.randf_range(8., 14.))
		for j in 6:
			var x = side * (10 + 3.2 * j)
			for k in 19:
				var q = p + Vector3(x + .12 * random.randf(), 0, 23 + k * 1.9)
				plant(w, crop, q, 2.9, 1.33 + random.randf() * .3, .41)
				if k % 3 == 0:
					w.box(w, w.floor_at(q) + Vector3.UP * .61, Vector3(.1, 1.7, .1), sleeper)
		for j in 22:
			var q = p + Vector3(side * 4.6, 0, 39 + j)
			plant(w, scrub, q, 1.34, random.randf_range(.47, .86), .43)
	if index == 0:
		for j in 7:
			plant(w, crown, Vector3(-16 - j * 5, 0, -4), 9., 7. + random.randf() * 2.)


func timber(w, p, index):
	for side in [-1, 1]:
		for j in 44:
			var q = p + Vector3(side * random.randf_range(7., 25.), 0, random.randf_range(21., 66.))
			var h = random.randf_range(11., 22.)
			plant(w, firs, q, h, h)
			# Trunks make the near forest read as volume in a crosswind.
			var pivot = w.floor_at(q) + Vector3.UP * h * .16
			trunks.append(Transform3D(Basis.from_scale(Vector3(.17, h * .36, .17)), pivot))
		for j in 45:
			var q = (
				p + Vector3(side * random.randf_range(3.9, 8.8), 0, random.randf_range(12., 62.))
			)
			plant(w, scrub, q, 1.6, random.randf_range(.6, 1.34), .42)
	for j in 5:
		for k in 5 - j:
			var q = w.floor_at(p + Vector3(4.44 + .45 * (k + .5 * j), 0, 41))
			w.round_part(
				w, q + Vector3.UP * (.31 + j * .41), .237, 6.3, sleeper, Vector3(1.41, 0, 0)
			)
	w.blocks.append(
		AABB(w.floor_at(p + Vector3(3.97, 0, 38)) - Vector3.UP * .6, Vector3(2.66, 2.58, 6.))
	)
	if index == 0:
		for i in 35:
			plant(
				w,
				firs,
				Vector3(random.randf_range(-46., 44.), 0, -42 - random.randf() * 10.),
				19.,
				21.
			)


# One continuous snow surface along each roadside. Match the terrain grid's
# winding. Taper both ends below ground so no open side is visible.
func drift(w, p, side):
	const WIDTH = 9
	var surf = SurfaceTool.new()
	surf.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 55:
		var z = 18.1 + row * .79
		var sway = sin(z * .91 + side) * .125 + cos(z * .43) * .145
		var h = .46 + .122 * cos(z * .76) + .06 * sin(z * 1.95 + side)
		var taper = smoothstep(0., 3.5, minf(row, 54 - row))
		for col in WIDTH:
			var u = (col - 4.) / 4.
			var x = side * 6.28 + sway + u * (1.36 + .16 * sin(z + .27))
			var v = w.floor_at(p + Vector3(x, 0, z))
			var profile = pow(1. - u * u, 1.58)
			v.y += -.14 + taper * profile * (h + .14 + .04 * sin(v.x * 8. + z * 3.))
			surf.add_vertex(v)
			if row and col:
				var k = row * WIDTH + col
				for f in [k - WIDTH - 1, k - WIDTH, k, k - WIDTH - 1, k, k - 1]:
					surf.add_index(f)
	snow_mesh(w, surf)


func snow_mesh(w, surf):
	surf.generate_normals()
	var patch = MeshInstance3D.new()
	patch.mesh = surf.commit()
	patch.material_override = w.roof
	w.add_child(patch)
	w.impacts.snow_patches.append([patch.mesh.get_aabb(), patch.mesh.get_faces()])


# Give all five lids at a post one shared dusting mesh.
func lids(w, p, flip):
	var surf = SurfaceTool.new()
	surf.begin(Mesh.PRIMITIVE_TRIANGLES)
	var edge = [-.654, -.594, -.35, 0., .35, .594, .654]
	for j in 5:
		var base = w.floor_at(p + Vector3(-5 * flip, 0, 9 + j * 2))
		for row in 7:
			for col in 7:
				var x = edge[col]
				var z = edge[row] * 1.035
				var y = 1.046 + .026 * sin(x * 5.2 + z * 2.7 + j) + .015 * sin(z * 11. - x * 5.)
				y -= .09 * pow(maxf(absf(x), absf(z) / 1.035) / .654, 12.)
				surf.add_vertex(base + Vector3(x, y, z))
				if row and col:
					var k = j * 49 + row * 7 + col
					for f in [k - 8, k - 7, k, k - 8, k, k - 1]:
						surf.add_index(f)
	snow_mesh(w, surf)


func outpost(w, p, index):
	for side in [-1, 1]:
		for j in 15:
			var q = p + Vector3(side * random.randf_range(7., 16.), 0, random.randf_range(27., 63.))
			plant(w, firs, q, random.randf_range(9., 16.), random.randf_range(9., 19.))
		drift(w, p, side)
		for z in [18.4, 43.]:
			var q = w.floor_at(p + Vector3(side * (6.34 if z < 20 else 4.84), 0, z))
			w.box(w, q + Vector3.UP * 1.67, Vector3(.15, 3.9, .15), sleeper)
			w.box(w, q + Vector3(-side * .33, 3.38, 0), Vector3(.92, .11, .13), w.iron)
			var center = q + Vector3(-side * .68, 2.98, 0)
			w.round_part(w, center + Vector3.UP * .24, .42, .24, w.dark, Vector3.ZERO, .12)
			w.round_part(w, center, .137, .32, bulbs)
			w.round_part(w, center - Vector3.UP * .19, .166, .064, w.dark)
			lamps.append(Transform3D(Basis.from_scale(Vector3.ONE * 2.4), center))
			if index == 0:
				var bulb = OmniLight3D.new()
				bulb.position = center
				bulb.light_color = Color("ffb466")
				bulb.light_energy = 3.6
				bulb.omni_range = 7.
				bulb.add_to_group("scenery_lights")
				bulb.distance_fade_enabled = true
				bulb.distance_fade_begin = 26.
				bulb.distance_fade_length = 12.
				w.add_child(bulb)


func foundry(w, p, index, flip):
	# Riveted steel conveyor walkways frame the entrance to the works.
	var z = -28 if index % 2 else 22
	var base = w.floor_at(p + Vector3(0, 0, z))
	for side in [-1, 1]:
		for x in [-15, -8, 8, 15]:
			var foot = w.floor_at(p + Vector3(x, 0, z + side * 1.58))
			var rise = base.y - foot.y + 9.
			w.blocks.append(AABB(foot - Vector3(.24, 0, .24), Vector3(.48, rise, .48)))
			w.box(w, foot + Vector3.UP * (rise * .5 - .55), Vector3(.45, rise + 1.1, .42), w.iron)
			w.box(w, foot, Vector3(1.43, 2.24, 1.6), w.stone, Vector3.ZERO, true)
		for y in [8., 10.85]:
			w.box(w, base + Vector3(0, y, side * 1.6), Vector3(34, .26, .28), w.iron)
		for j in 12:
			w.box(
				w,
				base + Vector3((j - 5.5) * 2.75, 9.41, side * 1.6),
				Vector3(.18, 3.98, .16),
				w.iron,
				Vector3(0, 0, .77 if j % 2 == 0 else -.77)
			)
	w.box(w, base + Vector3.UP * 8., Vector3(34, .42, 3.37), w.dark)
	w.blocks.append(AABB(base + Vector3(-17, 7.8, -1.68), Vector3(34, .42, 3.37)))
	for j in 3:
		var q = base + Vector3((j - 1) * 12, 8., 1.87)
		w.box(w, q, Vector3(.45, .23, .14), bulbs)
		lamps.append(Transform3D(Basis.from_scale(Vector3.ONE * 2.2), q))
	for i in 83:
		var q = w.floor_at(
			(
				p
				+ Vector3(
					flip * (1 if i % 2 else -1) * random.randf_range(3.6, 9.5),
					0,
					random.randf_range(20., 60.)
				)
			)
		)
		w.box(
			w,
			q,
			Vector3(random.randf_range(.29, 1.37), .48, .67),
			w.stone,
			Vector3(random.randf(), random.randf() * 3, random.randf())
		)
	for j in 4:
		var q = w.floor_at(p + Vector3(-flip * 4.6, 0, 32 + j * 1.63))
		w.round_part(w, q + Vector3.UP * .56, .38, 1.13, w.iron)
		w.blocks.append(AABB(q - Vector3(.34, 0, .34), Vector3(.68, 1.13, .68)))
		for y in [.17, .91]:
			w.round_part(w, q + Vector3.UP * y, .406, .067, w.dark)


func foliage(w, items, texture, colour):
	if items.is_empty():
		return
	var m = StandardMaterial3D.new()
	m.albedo_texture = load("res://art/" + texture + ".png")
	m.albedo_color = Color(colour)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = .43
	m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	m.billboard_keep_scale = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	w.batch(QuadMesh.new(), m, items)
	items.clear()


func finish(w):
	foliage(w, scrub, "shrub_01", ["c7d882", "e4d4ab", "a88f5d", "8da4be", "a78666"][w.zone])
	foliage(w, crop, "shrub_01", "9db565")
	foliage(w, crown, "tree_small_02", "c4cf81")
	foliage(w, firs, "fir_tree_01_solo", "c4d4f0" if w.zone == 3 else "b2c286")
	if not trunks.is_empty():
		var trunk = CylinderMesh.new()
		trunk.radial_segments = 6
		trunk.rings = 1
		trunk.height = 1.
		trunk.top_radius = .72
		trunk.bottom_radius = 1.
		w.batch(trunk, sleeper, trunks)
		trunks.clear()
	if lamps.is_empty():
		return
	var halo = GradientTexture2D.new()
	halo.fill = GradientTexture2D.FILL_RADIAL
	halo.fill_from = Vector2(.5, .5)
	halo.fill_to = Vector2(1, .5)
	halo.gradient = Gradient.new()
	halo.gradient.offsets = PackedFloat32Array([0, .25, 1])
	halo.gradient.colors = PackedColorArray(
		[Color("ffb650d6"), Color("e6843435"), Color("c4762100")]
	)
	var m = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.billboard_keep_scale = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_texture = halo
	w.batch(QuadMesh.new(), m, lamps, false)
	lamps.clear()
