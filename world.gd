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
var impacts = preload("res://impacts.gd").new()
var zone = 0
var blocks: Array[AABB] = []
var mats = {}
var batches = {}
var cylinders = {}
var labels = []
var surface: ShaderMaterial
var atmosphere: Environment
var base_fog: float
var focus_amount = 0.0
var shade: Image
var ridge_noise = FastNoiseLite.new()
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
var sky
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
		var detail = ridge_noise.get_noise_2d(x, z)
		result += rim * [16., 31., 58., 42., 18.][zone] * (1.0 + detail * .88)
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
	atmosphere.fog_density = base_fog * lerpf(1., .41, factor)
	atmosphere.fog_sun_scatter = scenery.LIGHTS[zone][9] * lerpf(1., .15, factor)
	atmosphere.ambient_light_energy = scenery.LIGHTS[zone][5] * lerpf(1., 1.24, factor)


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
	if (
		mesh is QuadMesh
		and m is StandardMaterial3D
		and m.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	):
		foliage.append(n)
		if m.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED and not shadows:
			# Grass rotates about Y, so also bound it edge-on at cell borders.
			n.extra_cull_margin = .7
	n.material_override = m
	if not shadows:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)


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
			box(
				self,
				p + Vector3(0, h + .33, sign_ * 1.85),
				Vector3(8.65, .23, 3.95),
				roof,
				Vector3(.22 * sign_, 0, 0)
			)
			for step in 5:
				box(
					self,
					p + Vector3(0, h + step * .14, 0),
					Vector3(8., .18, 6.8 - step * 1.22),
					fac
				)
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
					box(
						self,
						p + Vector3(xx + k * .82, y, z),
						Vector3(.47, 1.63, .18),
						scenery.shutter
					)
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
	scenery.facade(self, p, h, floors)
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


# Retain the old cover volume. Seams, slats, battens and steel clasps share
# materials across all 25 crates to stay in the existing static batches.
func supply_crate(base, index):
	var grain = mat("bb956d", "wood_table_worn", .42)
	var weathered = mat("6c5034", "wood_table_worn", .5)
	var rim = mat("837862", "metal_plate", .45, .49)
	box(self, base + Vector3.UP * .42, Vector3(1.3, 1.1, 1.35), weathered, Vector3.ZERO, true)
	for j in 5:
		var y = .051 + j * .203
		box(
			self,
			base + Vector3.UP * y,
			Vector3(1.314, .193, 1.366),
			grain if (index + j) % 3 == 1 else plank
		)
		box(
			self,
			base + Vector3((j - 2) * .26, .984, 0),
			Vector3(.251, .032, 1.35),
			plank if j % 2 else grain
		)
	for side in [-1, 1]:
		box(self, base + Vector3(side * .45, .468, 0), Vector3(.09, 1.077, 1.39), iron)
		box(self, base + Vector3(side * .652, .835, 0), Vector3(.058, .17, 1.355), weathered)
		for a in [-1, 1]:
			box(self, base + Vector3(side * .45, .752, a * .704), Vector3(.125, .178, .028), rim)
			box(self, base + Vector3(side * .45, .771, a * .728), Vector3(.066, .077, .034), dark)
			for y in [.16, .91]:
				box(self, base + Vector3(side * .45, y, a * .7), Vector3(.033, .033, .016), rim)
		labels.append(
			Transform3D(
				Basis(Vector3.UP, 0. if side == 1 else PI), base + Vector3(0, .66, side * .685)
			)
		)


# One worn handling label on each end panel. Use a single shared cutout
# instead of submitting hundreds of tiny painted boxes to shadow passes.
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
	var paint = StandardMaterial3D.new()
	paint.albedo_texture = ImageTexture.create_from_image(ink)
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	paint.alpha_scissor_threshold = .32
	var label = QuadMesh.new()
	label.size = Vector2(.64, .16)
	batch(label, paint, labels, false)
	labels.clear()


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
		supply_crate(base, j)
	for k in [-1, 1]:
		var fence_count = 15 if index in [0, 3] else 4
		for j in fence_count if zone in [0, 3] else 0:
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


func terrain_tile(x0: int, z0: int):
	# Independent bounding boxes allow frustum and shadow-cascade culling.
	# Compute both sides of shared boundaries in the same world coordinates.
	const N = 41
	var surf = SurfaceTool.new()
	surf.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in N:
		for j in N:
			var p = Vector3(x0 + i * 3, 0, z0 + j * 3)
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
	mesh.material_override = surface
	add_child(mesh)


func ground():
	var m = ShaderMaterial.new()
	m.shader = load("res://terrain.gdshader")
	surface = m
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
			terrain_tile(x, z)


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
	var sk = PanoramaSkyMaterial.new()
	sk.panorama = load("res://art/" + SKIES[id] + "_puresky.jpg")
	sky.sky_material = sk
	env.sky = sky
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	scenery.light(env, sun, id)
	atmosphere = env
	base_fog = env.fog_density
	add_child(sun)
	ground()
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
	for m in batches:
		batch(BoxMesh.new(), m, batches[m])
	batches.clear()
	cylinders.clear()
	for block in blocks:
		shade_patch(block.get_center(), block.size.x, block.size.z, 1.55, .54)
	forest("tree_small_02", [650, 540, 220, 90, 160][zone], 5, 14)
	forest("fir_tree_01_solo", [140, 35, 670, 900, 60][zone], 7, 20)
	forest("pine_tree_01_solo", [190, 480, 500, 680, 200][id], 10, 23)
	forest("grass_medium_01_solo", 3200 if id == 3 else 8500, .35, 1.3, true)
	verge()
	shade.generate_mipmaps()
	surface.set_shader_parameter("contact", ImageTexture.create_from_image(shade))
	shade = null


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
