extends Node3D
const SKIES = [
	"belfast_sunset",
	"kloofendal_48d_partly_cloudy",
	"wasteland_clouds",
	"snow_field",
	"qwantani_late_afternoon"
]
const EARTH = ["grass_ground", "sparse_grass", "sparse_grass", "snow_02", "brown_mud_rocks_01"]
const SITES = [
	Vector3(0, 0, 0),
	Vector3(-120, 0, -120),
	Vector3(120, 0, 0),
	Vector3(0, 0, 120),
	Vector3(120, 0, -120)
]
var zone = 0
var blocks: Array[AABB] = []
var mats = {}
var batches = {}
var rng = RandomNumberGenerator.new()
var wall
var roof
var plank
var iron
var stone
var dark
var foliage = []
var sky
var sun


func height(x, z):
	var hills = sin(x * .039 + zone) * cos(z * .034) + sin(z * .05 + .1 * x) * .27
	var ridge = smoothstep(12, 65, abs(fposmod(z + 60, 120) - 60))
	var rim = smoothstep(170, 300, Vector2(x, z).length())
	return (
		hills * (1.15 + zone * .3)
		+ ridge * (6 + zone * .6)
		+ (
			rim
			* (
				24
				+ sin(x * .051 + z * .035) * 11
				+ sin(x * .13) * 4
				+ sin(z * .23 + x * .26) * 2
				+ sin(x * .38 + z * .42) * 1.5
				+ cos(x * .81 - z * .5)
			)
		)
	)


func floor_at(p):
	return Vector3(p.x, height(p.x, p.z), p.z)


func mat(col, tex = "", size = 3.0, metal = 0.0):
	var key = str(col, tex, size, metal)
	if mats.has(key):
		return mats[key]
	var m = StandardMaterial3D.new()
	m.albedo_color = Color(col)
	if tex != "":
		m.albedo_texture = load("res://art/" + tex + ".jpg")
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE / size
		if size >= .4:
			m.uv1_world_triplanar = true
			m.uv1_scale = Vector3.ONE / (size * 6.)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.metallic = metal
	m.roughness = .38 if metal else .9
	mats[key] = m
	return m


func box(parent, p, s, m, angles = Vector3.ZERO, solid = false):
	if solid:
		blocks.append(AABB(p - s / 2, s))
	if parent == self:
		if not batches.has(m):
			batches[m] = []
		batches[m].append(Transform3D(Basis.from_euler(angles) * Basis.from_scale(s), p))
		return
	var inst = MeshInstance3D.new()
	inst.mesh = BoxMesh.new()
	inst.mesh.size = s
	inst.material_override = m
	parent.add_child(inst)
	inst.position = p
	inst.rotation = angles


func batch(mesh, m, transforms, shadows = true):
	if transforms.is_empty():
		return
	var n = MultiMeshInstance3D.new()
	var multi = MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = transforms.size()
	for i in transforms.size():
		multi.set_instance_transform(i, transforms[i])
	n.multimesh = multi
	if mesh is QuadMesh:
		foliage.append(n)
	n.material_override = m
	if not shadows:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)


func round_part(parent, p, r, h, m, rot = Vector3.ZERO, top = -1.0, segments = 12):
	var inst = MeshInstance3D.new()
	var mesh = CylinderMesh.new()
	mesh.radial_segments = segments
	mesh.rings = 1
	mesh.bottom_radius = r
	mesh.top_radius = r if top < 0 else top
	mesh.height = h
	inst.mesh = mesh
	inst.material_override = m
	parent.add_child(inst)
	inst.position = p
	inst.rotation = rot
	return inst


func house(p, floors, church = false):
	p = floor_at(p)
	var h = floors * 3.2
	var w = 8.0
	var l = 7.0
	var fac = wall if rng.randf() > .35 else stone
	box(self, p + Vector3.UP * (h / 2 - 1), Vector3(w, h + 2, l), fac, Vector3.ZERO, true)
	box(self, p + Vector3.UP * .15, Vector3(w + .24, 1.1, l + .24), stone)
	box(self, p + Vector3.UP * (h - .2), Vector3(w + .24, .25, l + .24), plank)
	for sign_ in [-1, 1]:
		var z = sign_ * 3.54
		if zone != 1:
			box(
				self,
				p + Vector3(0, h + .84, sign_ * 1.88),
				Vector3(8.9, .26, 4.7),
				roof,
				Vector3(.51 * sign_, 0, 0)
			)
		else:
			box(self, p + Vector3(0, h, sign_ * 3.5), Vector3(8.3, .75, .32), fac)
		for f in floors:
			var y = 1.65 + 3.2 * f
			for i in [-1, 0, 1]:
				if f == 0 and i == 0:
					box(self, p + Vector3(0, 1.15, z), Vector3(1.48, 2.4, .15), plank)
					box(self, p + Vector3(0, 2.47, z), Vector3(1.75, .24, .42), stone)
					continue
				var xx = i * 2.52
				box(self, p + Vector3(xx, y, z), Vector3(1.07, 1.59, .13), dark)
				box(self, p + Vector3(xx, y - .84, z), Vector3(1.33, .16, .42), stone)
				box(self, p + Vector3(xx, y, z * 1.02), Vector3(.055, 1.55, .1), plank)
				box(self, p + Vector3(xx, y + .15, z * 1.02), Vector3(1.15, .06, .1), plank)
				for k in [-1, 1]:
					box(self, p + Vector3(xx + k * .82, y, z), Vector3(.47, 1.63, .18), iron)
			for k in [-1, 1]:
				box(self, p + Vector3(sign_ * 4.02, y, k * 1.8), Vector3(.1, 1.6, 1.1), dark)
		if zone != 1:
			for j in 10:
				box(
					self,
					p + Vector3(sign_ * 3.92, h + j * .19, 0),
					Vector3(.16, .22, 6.9 - j * .68),
					fac
				)
	if zone != 1:
		box(self, p + Vector3(2.9, h + 1.4, .9), Vector3(.77, 3.65, .83), stone)
	if church:
		var b = p + Vector3(0, 0, 4)
		box(self, b + Vector3.UP * 7, Vector3(4.7, 16, 4.7), wall, Vector3.ZERO, true)
		for i in [9, 14, 15]:
			box(self, b + Vector3.UP * i, Vector3(5, .37, 5), stone)
		for a in 4:
			var rot = Vector3(0, PI * .5 * a, 0)
			box(
				self,
				b + Vector3(0, 12, 2.36).rotated(Vector3.UP, rot.y),
				Vector3(1.6, 2.55, .1),
				dark,
				rot
			)
		round_part(self, b + Vector3.UP * 19, 3.9, 8, dark, Vector3(0, PI * .25, 0), 0, 4)
		box(self, b + Vector3.UP * 23.6, Vector3(.16, 2, .16), iron)
		box(self, b + Vector3.UP * 23.95, Vector3(1.1, .16, .16), iron)


func tower(p):
	p = floor_at(p)
	for i in [-1, 1]:
		for j in [-1, 1]:
			box(self, p + Vector3(i * 1.55, 4, j * 1.55), Vector3(.21, 10, .21), plank)
			for k in [2, 6]:
				box(
					self,
					p + Vector3(i * 1.55, k, 0),
					Vector3(.13, .14, 4.94),
					plank,
					Vector3(.9 * j, 0, 0)
				)
				box(
					self,
					p + Vector3(0, k, j * 1.55),
					Vector3(4.94, .14, .13),
					plank,
					Vector3(0, 0, .9 * i)
				)
	box(self, p + Vector3.UP * 7.7, Vector3(4.3, .25, 4.3), plank)
	box(self, p + Vector3.UP * 8.15, Vector3(3.55, 1.13, 3.55), plank)
	box(self, p + Vector3.UP * 9.95, Vector3(4.12, .28, 4.12), roof)
	blocks.append(AABB(p - Vector3(1.5, 0, 1.5), Vector3(3, 10, 3)))


func truck(p):
	p = floor_at(p)
	box(self, p + Vector3.UP * .84, Vector3(2.32, .56, 6.4), iron, Vector3.ZERO, true)
	box(self, p + Vector3(0, 1.47, 2.19), Vector3(2, 1, 1.85), iron)
	box(self, p + Vector3(0, 1.88, .85), Vector3(2.32, 1.8, 1.54), iron)
	box(self, p + Vector3(0, 2.34, 1.66), Vector3(2.08, .64, .04), dark)
	box(
		self,
		p + Vector3(0, 1.95, -1.62),
		Vector3(2.23, 1.92, 3.45),
		mat("5b604a", "damaged_plaster", .42)
	)
	for k in [-1, 1]:
		for z in [-2.32, -1.18, 2.15]:
			round_part(self, p + Vector3(k * 1.13, .53, z), .54, .36, dark, Vector3(0, 0, PI / 2))
			round_part(self, p + Vector3(k * 1.32, .53, z), .29, .05, iron, Vector3(0, 0, PI / 2))
		box(self, p + Vector3(k * .88, 1.52, 3.15), Vector3(.27, .27, .15), mat("ffe2a8"))
	for j in 9:
		box(self, p + Vector3((j - 4) * .13, 1.49, 3.14), Vector3(.067, .71, .06), dark)
	blocks.append(AABB(p - Vector3(1, 0, 3), Vector3(2, 2.7, 5)))


func village(p, index):
	var flip = 1 if (index + zone) % 2 == 0 else -1
	if index in [0, 3] or zone == 4:
		house(p + Vector3(15 * flip, 0, -16), 2, zone in [0, 2, 3] and index == 0)
	else:
		truck(p + Vector3(14 * flip, 0, -12))
		if index == 4:
			tower(p + Vector3(12 * flip, 0, -25))
	landmark(p, index, flip)
	if index != 3:
		tower(p + Vector3(-11 * flip, 0, 1))
	else:
		truck(p + Vector3(-9 * flip, 0, -2))
	truck(p + Vector3(7 * flip, 0, 5))
	for j in 8:
		var v = Vector3((13 + j % 2 * 13) * (-1 if j < 4 else 1), 0, -32 + int(j % 4 / 2) * 45)
		if v.z > 0 and abs(v.x) < 20:
			continue
		if index != 0 or zone != 0:
			v.z += rng.randf_range(-4, 4)
			v.x += rng.randf_range(-2, 2)
		if zone == 2 and j % 2 == 1:
			continue
		if index in [1, 4] and j % 3 != 0:
			continue
		house(p + v, rng.randi_range(1, 2))
	for j in 5:
		var base = floor_at(p + Vector3(-5 * flip, 0, 9 + j * 2))
		box(self, base + Vector3.UP * .42, Vector3(1.3, 1.1, 1.35), plank, Vector3.ZERO, true)
		for a in [-1, 1]:
			box(self, base + Vector3(a * .45, .45, 0), Vector3(.09, 1.2, 1.39), iron)
	for k in [-1, 1]:
		for j in 15 if index in [0, 3] else 4:
			var base = floor_at(p + Vector3(k * 6, 0, 23 + j * 2.7))
			box(self, base + Vector3.UP * .46, Vector3(.15, 1.65, .15), plank)
			for y in [.48, 1.0]:
				box(
					self,
					base + Vector3(0, y, -1.32),
					Vector3(.09, .11, 2.84),
					plank,
					Vector3(-.14, 0, 0)
				)
		for j in 6:
			var base = floor_at(p + Vector3(k * (10 + j * 3), 0, 5))
			box(self, base + Vector3.UP * .29, Vector3(3.0, 1.28, .6), stone, Vector3.ZERO, true)
	if index == 1 or index == 4:
		return
	for j in 5:
		var b = floor_at(p + Vector3(-5, 0, -45 + j * 23))
		box(self, b + Vector3.UP * 3.6, Vector3(.21, 8.5, .21), plank)
		box(self, b + Vector3.UP * 7.4, Vector3(2.7, .14, .15), plank)
		if j == 4:
			continue
		var b2 = floor_at(b + Vector3(0, 0, 23))
		for x in [-1.17, 1.17]:
			for i in 5:
				var a = b.lerp(b2, (i + .5) / 5.)
				a += Vector3(x, 7.5 - sin((i + .5) * PI / 5), 0)
				box(
					self,
					a,
					Vector3(.033, .033, 4.8),
					dark,
					Vector3(atan((b.y - b2.y + PI * cos((i + .5) * PI / 5)) / 23), 0, 0)
				)


func ground():
	var surf = SurfaceTool.new()
	surf.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N = 201
	for i in N:
		for j in N:
			var p = Vector3((i - 100) * 3, 0, (j - 100) * 3)
			var n = Vector3(
				height(p.x - 1, p.z) - height(p.x + 1, p.z),
				2,
				height(p.x, p.z - 1) - height(p.x, p.z + 1)
			)
			surf.set_normal(n.normalized())
			surf.add_vertex(floor_at(p))
			if i > 0 and j > 0:
				var k = i * N + j
				for f in [k - N - 1, k - 1, k, k - N - 1, k, k - N]:
					surf.add_index(f)
	var mesh = MeshInstance3D.new()
	mesh.mesh = surf.commit()
	var m = ShaderMaterial.new()
	m.shader = load("res://terrain.gdshader")
	m.set_shader_parameter("earth", load("res://art/" + EARTH[zone] + ".jpg"))
	m.set_shader_parameter(
		"track", load("res://art/" + ("snow_02" if zone == 3 else "brown_mud_rocks_01") + ".jpg")
	)
	m.set_shader_parameter("tint", Color(["abb985", "edcf99", "bd9b78", "dbe8ff", "b5a098"][zone]))
	mesh.material_override = m
	add_child(mesh)


func forest(name_, count, low, high, grass = false):
	var m = StandardMaterial3D.new()
	m.albedo_texture = load("res://art/" + name_ + ".png")
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = .4
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	m.billboard_keep_scale = true
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_BURLEY
	m.albedo_color = Color(["e4dc9e", "f0c699", "efac77", "c4d2ec", "b1a58e"][zone])
	var transforms = []
	for i in count:
		var x = rng.randf_range(-220, 220)
		var z = rng.randf_range(-220, 220)
		var dx = abs(fposmod(x + 60, 120) - 60)
		var dz = abs(fposmod(z + 60, 120) - 60)
		if dx < 3 or dz < 3:
			continue
		if not grass and dx < 9 and dz <= 60:
			continue
		if not grass and dx < 29 and abs(fposmod(z, 120) - 42) < 19:
			continue
		if not grass and dz < 23 and dx < 23:
			continue
		var h = rng.randf_range(low, high)
		var pos = floor_at(Vector3(x, 0, z))
		pos.y += h * (.34 if grass else .47)
		transforms.append(Transform3D(Basis.from_scale(Vector3(h, h, h)), pos))
	var quad = QuadMesh.new()
	batch(quad, m, transforms, not grass)


func make(id):
	zone = id
	rng.seed = 500 + id
	var env = Environment.new()
	var we = WorldEnvironment.new()
	env.background_mode = Environment.BG_SKY
	sky = Sky.new()
	var sk = PanoramaSkyMaterial.new()
	sk.panorama = load("res://art/" + SKIES[id] + "_puresky.jpg")
	sky.sky_material = sk
	env.sky = sky
	env.sky_rotation.y = [-.94, -1.7, -2.1, .3, -1.4][id]
	env.background_energy_multiplier = 1.04
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("acc0d9")
	env.ambient_light_energy = .47
	env.fog_enabled = true
	env.fog_light_color = Color(["c2b4a1", "d7e1df", "d3c1a8", "b2c2d2", "dfb490"][id])
	env.fog_density = [.005, .0032, .006, .007, .005][id]
	env.fog_sky_affect = .22
	env.fog_sun_scatter = .075
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-23 if zone != 3 else -34, -142, 0)
	sun.light_color = Color(["ffd395", "ffe8c9", "ffcd91", "dfefff", "ffb778"][id])
	sun.light_energy = 1.55
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 105
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	add_child(sun)
	ground()
	plank = mat("937151", "wood_table_worn", .55)
	roof = mat(["6c7278", "b45b35", "8b6555", "d9e3eb", "593c31"][id], "grey_roof_tiles", .54)
	stone = mat("af9885", "brick_wall_04", .42)
	wall = mat(["e6d5bd", "ffe0ac", "bfb2a6", "acafab", "ad978b"][id], "damaged_plaster", .72)
	iron = mat("414738", "metal_plate", .65, .3)
	dark = mat("181d1e")
	for index in SITES.size():
		village(SITES[index], index)
	for m in batches:
		batch(BoxMesh.new(), m, batches[m])
	forest("tree_small_02", [650, 540, 220, 90, 160][zone], 5, 14)
	forest("fir_tree_01_solo", [140, 35, 670, 900, 60][zone], 7, 20)
	forest("pine_tree_01_solo", [190, 480, 500, 680, 200][id], 10, 23)
	forest("grass_medium_01_solo", 3200 if id == 3 else 8500, .35, 1.3, true)
	verge()


func verge():
	var m = StandardMaterial3D.new()
	m.albedo_texture = load("res://art/grass_medium_01_solo.png")
	m.albedo_color = Color(["b7b269", "d4b467", "c98952", "b1b8c2", "a6916d"][zone])
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.alpha_scissor_threshold = .32
	var ts = []
	for site in SITES:
		for i in 1450:
			var z = rng.randf_range(1, 72)
			var x = rng.randf_range(2.4, 11) * (-1 if i % 2 else 1) - sin((site.z + z) * .055) * 2.1
			var h = rng.randf_range(.24, .56 if zone == 3 else 1.28)
			var p = floor_at(site + Vector3(x, 0, z)) + Vector3.UP * h * .36
			ts.append(
				Transform3D(
					(
						Basis(Vector3.UP, rng.randf_range(0, PI))
						* Basis.from_scale(Vector3(h * 1.6, h, h))
					),
					p
				)
			)
	batch(QuadMesh.new(), m, ts, false)


func landmark(center, index, flip):
	var p = floor_at(center + Vector3(-flip * 32, 0, -13))
	match zone:
		0:
			# Barricade on the road shoulder.
			for i in 4:
				var q = floor_at(center + Vector3(flip * 4, 0, 18 + i * 3))
				for angle in [-.78, .78]:
					box(
						self,
						q + Vector3.UP * .58,
						Vector3(.17, 2.1, .19),
						iron,
						Vector3(0, 0, angle)
					)
				box(self, q + Vector3.UP * .61, Vector3(.16, .18, 2.16), iron, Vector3(.21, 0, 0))
		1:
			# Stone windmill.
			round_part(self, p + Vector3.UP * 5, 3.55, 12, wall, Vector3.ZERO, 2.67, 18)
			round_part(self, p + Vector3.UP * 12.7, 3.2, 3.9, roof, Vector3.ZERO, .14, 18)
			blocks.append(AABB(p - Vector3(2.6, 0, 2.6), Vector3(5.2, 11, 5.2)))
			for a in 4:
				var angle = a * PI / 2 + .39
				var hub = p + Vector3(0, 9.3, 3.6)
				box(
					self,
					hub + Vector3(0, 3.4, 0).rotated(Vector3.BACK, angle),
					Vector3(.22, 7, .21),
					plank,
					Vector3(0, 0, angle)
				)
				box(
					self,
					hub + Vector3(.61, 4.35, 0).rotated(Vector3.BACK, angle),
					Vector3(1.05, 4.7, .12),
					wall,
					Vector3(0, 0, angle)
				)
		2:
			for i in 8:
				for j in 4 - i % 3:
					round_part(
						self,
						p + Vector3(i * .65, j * .58 + .28, 0),
						.32,
						7,
						plank,
						Vector3(PI / 2, 0, 0)
					)
			for j in 4:
				house(p + Vector3(14 * j - 13, 0, -29), 1)
		3:
			for i in 6:
				var b = floor_at(p + Vector3(i * 5, 0, 0))
				box(self, b + Vector3.UP * 1.6, Vector3(5, 5, 7), stone, Vector3.ZERO, true)
				box(self, b + Vector3.UP * 4.44, Vector3(5.1, .68, 8.35), wall)
				box(self, b + Vector3(0, 2.6, 3.52), Vector3(3.43, .44, .12), dark)
		4:
			for i in 3:
				var q = p + Vector3(i * 6, 0, -12)
				round_part(self, q + Vector3.UP * 13, 1.9, 30, stone, Vector3.ZERO, 1.05, 16)
				for k in 6:
					round_part(self, q + Vector3.UP * (9 + k * 3.65), 1.69 - k * .108, .24, iron)
			for k in 3:
				house(p + Vector3(10 * k, 0, 0), 3)
	if index % 2 == 0 or zone == 4:
		plume(p + Vector3(0, 7 if zone != 4 else 29, -12))


func plume(p):
	var part = CPUParticles3D.new()
	part.position = p
	part.amount = 21
	part.lifetime = 11
	part.preprocess = 10
	part.direction = Vector3(.48, 1, 0)
	part.gravity = Vector3(.45, .1, 0)
	part.initial_velocity_min = 2
	part.initial_velocity_max = 3.5
	part.spread = 11
	part.scale_amount_min = 5.
	part.scale_amount_max = 9.
	var curve = Curve.new()
	curve.max_value = 5
	curve.add_point(Vector2(0, .35))
	curve.add_point(Vector2(1, 4))
	part.scale_amount_curve = curve
	var ramp = Gradient.new()
	ramp.set_color(0, Color(.11, .12, .13, .69))
	ramp.set_color(1, Color(.32, .33, .31, 0))
	part.color_ramp = ramp
	var gradient = GradientTexture2D.new()
	gradient.width = 128
	gradient.height = 128
	gradient.fill = GradientTexture2D.FILL_RADIAL
	gradient.fill_from = Vector2(.5, .5)
	gradient.fill_to = Vector2(1, .5)
	gradient.gradient = Gradient.new()
	gradient.gradient.set_color(0, Color.WHITE)
	gradient.gradient.set_color(1, Color(1, 1, 1, 0))
	var m = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = gradient
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.billboard_keep_scale = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	part.mesh = QuadMesh.new()
	part.mesh.material = m
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)


func snow(cam):
	var flakes = CPUParticles3D.new()
	flakes.amount = 930
	flakes.lifetime = 5.5
	flakes.preprocess = 5.
	flakes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	flakes.emission_box_extents = Vector3(19, 5, 19)
	flakes.gravity = Vector3(.35, -.73, .12)
	flakes.direction = Vector3.DOWN
	flakes.initial_velocity_min = 1.6
	flakes.initial_velocity_max = 2.1
	flakes.scale_amount_min = .013
	flakes.scale_amount_max = .052
	var m = StandardMaterial3D.new()
	m.albedo_color = Color("f1f5ff")
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.billboard_keep_scale = true
	flakes.mesh = QuadMesh.new()
	flakes.mesh.material = m
	flakes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(flakes)
	flakes.position = cam.position + Vector3.UP * 8
	return flakes


func sparks(p, blast = false):
	var fire = OmniLight3D.new()
	add_child(fire)
	fire.position = p
	fire.light_color = Color("ffb762")
	fire.light_energy = 7 if blast else 2
	fire.omni_range = 6 if blast else 2.4
	fire.shadow_enabled = false
	var tween = create_tween()
	tween.tween_property(fire, "light_energy", 0., .38 if blast else .12)
	tween.tween_callback(fire.queue_free)
	var fx = CPUParticles3D.new()
	fx.position = p
	fx.one_shot = true
	fx.amount = 63 if blast else 16
	fx.explosiveness = .98
	fx.lifetime = .89 if blast else .44
	fx.direction = Vector3.UP
	fx.spread = 71
	fx.gravity = Vector3.DOWN * 10
	fx.initial_velocity_min = 1.5
	fx.initial_velocity_max = 6.5 if blast else 3.8
	fx.scale_amount_min = .03
	fx.scale_amount_max = .12 if blast else .04
	var m = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color("ffda7a" if blast else "bb9764")
	fx.mesh = BoxMesh.new()
	fx.mesh.material = m
	fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(fx)
	fx.finished.connect(fx.queue_free)
	fx.emitting = true
