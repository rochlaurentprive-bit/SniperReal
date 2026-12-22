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
var sight_cells = preload("res://sight_cells.gd").new()
var landscape = preload("res://landscape.gd").new()
var architecture = preload("res://architecture.gd").new()
var fleet = preload("res://transport.gd").new()
var impacts = preload("res://impacts.gd").new()
var zone = 0
var blocks: Array[AABB] = []
var mats = {}
var batches = {}
var cylinders = {}
var stores = preload("res://stores.gd").new()
var surface: ShaderMaterial
var atmosphere: Environment
var base_fog: float
var focus_amount = 0.0
var shade: Image
var ridge_noise = FastNoiseLite.new()
var relief
var scenery = preload("res://scenery.gd").new()
const CURVES = [.35, 1.65, 1.15, .58, .12]
const TRACKS = [
	"brown_mud_rocks_01", "coast_sand_03", "brown_mud_rocks_01", "snow_02", "brown_mud_rocks_01"
]
var rng = RandomNumberGenerator.new()
var wall
var roof
var plank
var iron
var stone
var dark
var foliage = []
var reeds = preload("res://reeds.gd").new()
var grove = preload("res://grove.gd").new()
var sky
var weather = preload("res://weather.gd").new()
var valley = preload("res://valley_light.gd").new()
var mills = []
var sun


# Region-specific relief. The playable villages stay level, and the horizon
# picks up a wider band of hills beyond the mission area.
func height(x, z):
	var hills = sin(x * .039 + zone) * cos(z * .034) + sin(z * .05 + .1 * x) * .27
	var ridge = smoothstep(12, 65, absf(fposmod(z + 60, 120) - 60))
	var rim = smoothstep(198, 297, maxf(absf(x), absf(z)))
	var result = hills * (1.15 + zone * .3) + ridge * [6., 4.7, 9.4, 7.5, 5.][zone]
	if rim > 0.:
		var detail = ridge_noise.get_noise_2d(x * .43, z * .43)
		result += rim * [6., 11., 13., 9., 7.][zone] * (1.0 + detail * .57)
	return result


func bend(v):
	return 2.1 * sin(v * .055) + CURVES[zone] * sin(v * .104 + zone)


# Soft shadows at ground contact, sampled once per fragment in the terrain
# shader. This map is assembled only on loading a region.
func shade_patch(p, width, depth, radius, strength):
	var center = Vector2(p.x, p.z) * 2.0 + Vector2(512, 512)
	var half = Vector2(width, depth)
	var extent = half + Vector2.ONE * (2.0 * radius)
	for y in range(maxi(0, floori(center.y - extent.y)), mini(1024, ceili(center.y + extent.y))):
		var dy = maxf(0, absf(y + .5 - center.y) - half.y)
		for x in range(
			maxi(0, floori(center.x - extent.x)), mini(1024, ceili(center.x + extent.x))
		):
			var dx = maxf(0, absf(x + .5 - center.x) - half.x)
			var d2 = (dx * dx + dy * dy) / (4. * radius * radius)
			if d2 >= 1.:
				continue
			var darkness = 1. - strength * (1. - d2) * (1. - d2)
			if darkness < shade.get_pixel(x, y).r:
				shade.set_pixel(x, y, Color(darkness, 0, 0))


# Blend a contrast correction into the scope without changing any occluders.
func focus(amount: float):
	var factor = clampf(amount, 0., 1.)
	if factor == focus_amount:
		return
	focus_amount = factor
	valley.set_focus(factor)
	relief.material.set_shader_parameter("focus", factor)
	atmosphere.fog_density = base_fog * lerpf(1., .41, factor)
	atmosphere.fog_sun_scatter = scenery.LIGHTS[zone][9] * lerpf(1., .15, factor)
	atmosphere.ambient_light_energy = scenery.LIGHTS[zone][5] * lerpf(1., 1.24, factor)


# Match the detailed terrain under the player. Gameplay movement still
# uses the continuous hill function, so a planted sole needs its own sample.
func contact_plane(at: Vector3) -> Plane:
	var x = floorf(at.x / 3.) * 3.
	var z = floorf(at.z / 3.) * 3.
	var h = height(x, z)
	var far = height(x + 3., z + 3.)
	var dx = 0.
	var dz = 0.
	if at.x - x > at.z - z:
		var corner = height(x + 3., z)
		dx = corner - h
		dz = far - corner
	else:
		var corner = height(x, z + 3.)
		dx = far - corner
		dz = corner - h
	return Plane(Vector3(-dx, 3., -dz).normalized(), Vector3(x, h, z))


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
		var placement = Transform3D(Basis.from_euler(angles) * Basis.from_scale(s), p)
		impacts.register(self, placement, m)
		batches[m].append(placement)
		return
	var inst = MeshInstance3D.new()
	inst.mesh = BoxMesh.new()
	inst.mesh.size = s
	inst.material_override = m
	parent.add_child(inst)
	inst.position = p
	inst.rotation = angles


# Split only the largest batches. A single world-sized AABB would submit
# every house and roadside verge even when looking through a narrow scope.
func batch(mesh, m, transforms, shadows = true):
	var grass = mesh is QuadMesh and not shadows and transforms.size() > 2000
	var structures = (
		(mesh is BoxMesh and transforms.size() >= 300)
		or (mesh is CylinderMesh and transforms.size() >= 60)
	)
	if not (grass or structures):
		submit(mesh, m, transforms, shadows)
		return
	var width = 88. if grass else 120.
	var cells = {}
	for transform in transforms:
		var p = transform.origin
		var cell = Vector2i(floori(p.x / width + .5), floori(p.z / width + .5))
		if not cells.has(cell):
			cells[cell] = []
		cells[cell].append(transform)
	for cell in cells.values():
		submit(mesh, m, cell, shadows)


func submit(mesh, m, transforms, shadows):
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
	n.material_override = m
	if (
		mesh is QuadMesh
		and m is StandardMaterial3D
		and m.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	):
		foliage.append(n)
		if m.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED and not shadows:
			# Grass rotates about Y, so also bound it edge-on at cell borders.
			n.extra_cull_margin = .7
		n.material_override = grove.paint(m, zone)
		if "tree" in m.albedo_texture.resource_path:
			n.extra_cull_margin = 12.
			if shadows:
				grove.register(transforms, "small" in m.albedo_texture.resource_path, self)
	if not shadows:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mesh is BoxMesh:
			sight_cells.add(n, transforms, false)
		elif (
			mesh is QuadMesh
			and m is StandardMaterial3D
			and m.albedo_texture
			and "grass_medium" in m.albedo_texture.resource_path
		):
			sight_cells.add(n, transforms, true)
	add_child(n)
	return n


func round_part(parent, p, r, h, m, rot = Vector3.ZERO, top = -1.0, segments = 12):
	# Static wheels, logs and trim share a mesh per material and profile.
	if parent == self:
		var ratio = 1. if top < 0 else top / r
		var key = [m, segments, ratio]
		if not cylinders.has(key):
			cylinders[key] = []
		cylinders[key].append(
			Transform3D(Basis.from_euler(rot) * Basis.from_scale(Vector3(r, h, r)), p)
		)
		return null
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
	var fac = wall if rng.randf() > .35 or zone == 1 else stone
	box(self, p + Vector3.UP * (h / 2 - 1), Vector3(w, h + 2, l), fac, Vector3.ZERO, true)
	box(self, p + Vector3.UP * .15, Vector3(w + .24, 1.1, l + .24), stone)
	box(self, p + Vector3.UP * (h - .2), Vector3(w + .24, .25, l + .24), plank)
	for sign_ in [-1, 1]:
		if zone != 1:
			box(
				self,
				p + Vector3(0, h + .84, sign_ * 1.88),
				Vector3(8.9, .26, 4.7),
				roof,
				Vector3(.51 * sign_, 0, 0)
			)
		else:
			box(
				self,
				p + Vector3(0, h + .33, sign_ * 1.85),
				Vector3(8.65, .23, 3.95),
				roof,
				Vector3(.22 * sign_, 0, 0)
			)
	if zone != 1:
		box(self, p + Vector3(2.9, h + 1.4, .9), Vector3(.77, 3.65, .83), stone)
	var lights = scenery.facade(self, p, h, floors)
	architecture.place(self, p, floors, church, lights)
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
	fleet.place(self, p)
	# Keep the original cover and navigation volumes for existing routes.
	blocks.append(AABB(p + Vector3(-1.16, .56, -3.2), Vector3(2.32, .56, 6.4)))
	blocks.append(AABB(p - Vector3(1, 0, 3), Vector3(2, 2.7, 5)))


# All deposits use the same worn ink, composited in the solid colour pass.
func crate_labels():
	var ink = Image.create(256, 64, false, Image.FORMAT_RGBA8)
	var wear = RandomNumberGenerator.new()
	wear.seed = 1944
	var color = Color("e1ce9f")
	for arrow in [23, 65]:
		for y in range(8, 56):
			for x in range(-19, 20):
				if absi(x) <= 3 or (absi(y - 9 - absi(x)) < 5 and y < 29):
					ink.set_pixel(arrow + x, y, color)
	ink.fill_rect(Rect2i(5, 55, 80, 4), color)
	# LOT 44
	var glyphs = [
		[4, 4, 4, 4, 7],
		[7, 5, 5, 5, 7],
		[7, 2, 2, 2, 2],
		[0, 0, 0, 0, 0],
		[5, 5, 7, 1, 1],
		[5, 5, 7, 1, 1]
	]
	for n in glyphs.size():
		for y in 5:
			for x in 3:
				if glyphs[n][y] & (4 >> x):
					ink.fill_rect(Rect2i(112 + n * 24 + x * 6, 14 + y * 7, 6, 7), color)
	ink.fill_rect(Rect2i(111, 55, 140, 3), color)
	for y in 64:
		for x in 256:
			if wear.randf() < .11:
				ink.set_pixel(x, y, Color.TRANSPARENT)
			elif ink.get_pixel(x, y).a > .5:
				ink.set_pixel(x, y, color.darkened(wear.randf_range(.02, .29)))
	ink.generate_mipmaps()
	stores.finish(self, ImageTexture.create_from_image(ink))


func shadow_groups():
	# The depth pass does not need separate batches for timber, stone and iron.
	# Bound small groups spatially so off-camera casters can still cast into view.
	var groups = {}
	for entries in batches.values():
		for t in entries:
			var key = Vector2i(roundi(t.origin.x / 56.), roundi(t.origin.z / 56.))
			if not groups.has(key):
				groups[key] = []
			groups[key].append(t)
	for base in stores.origins:
		var key = Vector2i(roundi(base.x / 56.), roundi(base.z / 56.))
		if not groups.has(key):
			groups[key] = []
		groups[key].append(
			Transform3D(Basis.from_scale(Vector3(1.314, 1.14, 1.39)), base + Vector3.UP * .44)
		)
	var shape = BoxMesh.new()
	for entries in groups.values():
		var caster = submit(shape, null, entries, true)
		caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY


func village(p, index):
	var flip = 1 if (index + zone) % 2 == 0 else -1
	if index in [0, 3] or zone == 4:
		house(p + Vector3(15 * flip, 0, -16), 2, zone in [0, 2, 3] and index == 0)
	else:
		truck(p + Vector3(14 * flip, 0, -12))
		if index == 4:
			tower(p + Vector3(12 * flip, 0, -25))
	landmark(p, index, flip)
	scenery.local_detail(self, p, index, flip)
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
		stores.place(self, base)
	for k in [-1, 1]:
		if zone in [0, 3]:
			# Leave openings on the old field crossings and at the message post.
			# Rails follow the local slope, including the steep snowy shoulder.
			var runs = (
				[[20.3, 3], [31.1, 3], [53.2, 1], [61.0, 1]] if index in [0, 3] else [[20.3, 3]]
			)
			for run in runs:
				var last = Vector3.ZERO
				for j in run[1] + 1:
					var base = floor_at(p + Vector3(k * 6, 0, run[0] + j * 2.7))
					box(
						self,
						base + Vector3.UP * .46,
						Vector3(.15, 1.65, .15),
						plank,
						Vector3.ZERO,
						true
					)
					if j > 0:
						var slope = Vector3(atan2(last.y - base.y, 2.7), 0, 0)
						var mid = (last + base) * .5
						for y in [.48, 1.]:
							box(
								self,
								mid + Vector3.UP * y,
								Vector3(.09, .11, last.distance_to(base) + .04),
								plank,
								slope
							)
						# A low collision strip leaves standing eye lines clear.
						blocks.append(AABB(mid + Vector3(-.05, .14, -1.35), Vector3(.1, .83, 2.7)))
					last = base
		for j in 6:
			var base = floor_at(p + Vector3(k * (10 + j * 3), 0, 5))
			box(self, base + Vector3.UP * .29, Vector3(3.0, 1.28, .6), stone, Vector3.ZERO, true)
	if index in [1, 4] or zone in [1, 2, 4]:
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
	var m = ShaderMaterial.new()
	m.shader = load("res://terrain.gdshader")
	surface = m
	m.set_shader_parameter("parcels", preload("res://art/parcels.png"))
	for pair in [["earth", EARTH[zone]], ["track", TRACKS[zone]]]:
		m.set_shader_parameter(pair[0], load("res://art/" + pair[1] + ".jpg"))
		var slot = "road_normal" if pair[0] == "track" else "field_normal"
		m.set_shader_parameter(slot, load("res://art/surface/" + pair[1] + "_normal.jpg"))
	m.set_shader_parameter("tint", Color(["bad085", "edcc80", "b2a483", "c2d3ed", "a7958a"][zone]))
	m.set_shader_parameter(
		"wheel_colour", Color(["856645", "967954", "68534b", "8794a7", "554639"][zone])
	)
	m.set_shader_parameter("wet", [.46, .05, .8, .17, .95][zone])
	m.set_shader_parameter("scale", [5., 6., 4., 7., 4.][zone])
	m.set_shader_parameter("curves", CURVES[zone])
	m.set_shader_parameter("phase", float(zone))
	for x in range(-300, 300, 120):
		for z in range(-300, 300, 120):
			landscape.tile(self, x, z)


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
		if (
			absf(fposmod(x + 60., 120.) - 60. + bend(z)) < 2.8
			or absf(fposmod(z + 60., 120.) - 60. + bend(x)) < 2.8
		):
			continue
		if not grass and dx < 9:
			continue
		if not grass and dx < 29 and abs(fposmod(z, 120) - 42) < 19:
			continue
		if not grass and dz < 23 and dx < 23:
			continue
		var h = rng.randf_range(low, high)
		var pos = floor_at(Vector3(x, 0, z))
		if not grass:
			shade_patch(pos, .26, .26, clampf(h * .15, .8, 2.35), .44)
		pos.y += h * (.34 if grass else .47)
		transforms.append(Transform3D(Basis.from_scale(Vector3(h, h, h)), pos))
	var quad = QuadMesh.new()
	batch(quad, m, transforms, not grass)


func make(id):
	zone = id
	rng.seed = 500 + id
	ridge_noise.seed = 702 + id
	ridge_noise.frequency = .017
	ridge_noise.fractal_octaves = 4
	shade = Image.create(1024, 1024, false, Image.FORMAT_R8)
	shade.fill(Color.WHITE)
	var env = Environment.new()
	var we = WorldEnvironment.new()
	env.background_mode = Environment.BG_SKY
	sky = Sky.new()
	env.sky = sky
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	scenery.light(env, sun, id)
	atmosphere = env
	base_fog = env.fog_density
	add_child(sun)
	weather.configure(self)
	relief = preload("res://relief.gd").new()
	relief.build(id, scenery.LIGHTS[id], sun)
	add_child(relief)
	ground()
	weather.apply(surface)
	plank = mat("937151", "wood_table_worn", .55)
	roof = mat(
		["727881", "ed7745", "82695f", "ffffff", "583b36"][id],
		"snow_02" if zone == 3 else "grey_roof_tiles",
		.54
	)
	stone = mat("af9885", "brick_wall_04", .42)
	wall = mat(
		["eadfc9", "ffe6bf", "a68469", "a4a8b1", "a48677"][id],
		"wood_table_worn" if zone == 2 else "damaged_plaster",
		.72
	)
	iron = mat("414738", "metal_plate", .65, .3)
	dark = mat("181d1e")
	scenery.prepare(self)
	for index in SITES.size():
		village(SITES[index], index)
	if zone == 0:
		truck(Vector3(4.3, 0, 45))
	crate_labels()
	scenery.finish(self)
	for key in cylinders:
		var shape = CylinderMesh.new()
		shape.radial_segments = key[1]
		shape.rings = 0
		shape.bottom_radius = 1
		shape.top_radius = key[2]
		shape.height = 1
		batch(shape, key[0], cylinders[key])
	shadow_groups()
	for m in batches:
		batch(BoxMesh.new(), m, batches[m], false)
	batches.clear()
	cylinders.clear()
	for block in blocks:
		shade_patch(block.get_center(), block.size.x, block.size.z, 1.55, .54)
	forest("tree_small_02", [650, 540, 220, 90, 160][zone], 5, 14)
	forest("fir_tree_01_solo", [140, 35, 670, 900, 60][zone], 7, 20)
	forest("pine_tree_01_solo", [190, 480, 500, 680, 200][id], 10, 23)
	forest("grass_medium_01_solo", 3200 if id == 3 else 8500, .35, 1.3, true)
	verge()
	relief.woodland(self)
	grove.finish(self)
	reeds.build(self)
	shade.generate_mipmaps()
	surface.set_shader_parameter("contact", ImageTexture.create_from_image(shade))
	shade = null
	valley.make(self)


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
			var x = rng.randf_range(2.4, 11) * (-1 if i % 2 else 1) - bend(site.z + z)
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
				# Keep both patrols and the player outside the crossed steel beams.
				blocks.append(AABB(q - Vector3(.74, 0, 1.06), Vector3(1.48, 1.27, 2.12)))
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
			var sails = Node3D.new()
			add_child(sails)
			sails.position = p + Vector3(0, 9.3, 3.6)
			mills.append(sails)
			sails.rotation.z = index * .57
			round_part(sails, Vector3.ZERO, .47, .65, iron, Vector3(PI / 2, 0, 0))
			for a in 4:
				var angle = a * PI / 2 + .39
				box(
					sails,
					Vector3(0, 3.4, 0).rotated(Vector3.BACK, angle),
					Vector3(.22, 7, .21),
					plank,
					Vector3(0, 0, angle)
				)
				box(
					sails,
					Vector3(.61, 4.35, 0).rotated(Vector3.BACK, angle),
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
