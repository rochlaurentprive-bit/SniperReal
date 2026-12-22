extends RefCounted
## The canopy keeps one cut-out per plant. A single reusable mesh supplies the
## flared root, tapered bole and two broken limbs at walking distance.
const LEAVES = preload("res://leaves.gdshader")
const BARK = preload("res://bark.gdshader")
const CELL = 10.
const RADIUS = 26.
const GUARD = 7.08  # strictly larger than the half diagonal of a cell
const SIDES = 8
var bins = {}
var materials = {}
var center = Vector2.INF
var simple = false
var pool: MultiMesh
var live = []
var count = 0
var updates = 0
var builder = SurfaceTool.new()


func register(positions, broad, world):
	for i in positions.size():
		var t = positions[i]
		var h = t.basis.y.length()
		var base = world.floor_at(t.origin)
		var key = bucket(base)
		if not bins.has(key):
			bins[key] = []
		var angle = fposmod(base.x * 5.15 + base.z * 1.43, TAU)
		var radius = clampf(t.basis.x.length() * (.019 if broad else .0098), .084, .28)
		var frame = Transform3D(
			Basis(Vector3.UP, angle) * Basis.from_scale(Vector3(radius, h, radius)), base
		)
		bins[key].append([frame, i < int(positions.size() * .58)])
		count += 1


func bucket(p):
	return Vector2i(roundi(p.x / CELL), roundi(p.z / CELL))


func finish(world):
	pool = MultiMesh.new()
	pool.transform_format = MultiMesh.TRANSFORM_3D
	pool.mesh = geometry()
	var node = MultiMeshInstance3D.new()
	node.multimesh = pool
	var bark = ShaderMaterial.new()
	bark.shader = BARK
	bark.set_shader_parameter("grain", preload("res://art/bark_brown_01.jpg"))
	bark.set_shader_parameter("frost", 1. if world.zone == 3 else 0.)
	bark.set_shader_parameter("reach", RADIUS)
	node.material_override = bark
	# Alpha-tested tree silhouettes already cast directional shadows.
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(node)


func paint(source, zone):
	if materials.has(source):
		return materials[source]
	var m = ShaderMaterial.new()
	m.shader = LEAVES
	var file = source.albedo_texture.resource_path.get_file()
	var tree = "tree" in file
	var grass = "grass" in file
	m.set_shader_parameter("leaves", source.albedo_texture)
	m.set_shader_parameter("tint", source.albedo_color)
	m.set_shader_parameter("cutout", source.alpha_scissor_threshold)
	m.set_shader_parameter("drift", .013 if tree else (.19 if grass else .052))
	m.set_shader_parameter("frost", .85 if zone == 3 and not grass else 0.)
	m.set_shader_parameter(
		"fixed_plane", source.billboard_mode == BaseMaterial3D.BILLBOARD_DISABLED
	)
	m.set_shader_parameter("tree", tree)
	m.set_shader_parameter("root", .47 if "small" in file else (.486 if "pine" in file else .5))
	materials[source] = m
	return m


func detail(eye, eco):
	var key = bucket(eye)
	var next = Vector2(key) * CELL
	if next == center and simple == eco:
		return
	center = next
	simple = eco
	updates += 1
	live.clear()
	var reach = RADIUS + GUARD
	var span = ceili(reach / CELL)
	for x in range(-span, span + 1):
		for z in range(-span, span + 1):
			var k = key + Vector2i(x, z)
			if not bins.has(k):
				continue
			for item in bins[k]:
				var p = item[0].origin
				if (
					(not eco or item[1])
					and Vector2(p.x, p.z).distance_squared_to(next) <= reach * reach
				):
					live.append(item[0])
	if pool.instance_count < live.size():
		pool.instance_count = maxi(16, nearest_po2(live.size()))
	for i in live.size():
		pool.set_instance_transform(i, live[i])
	if pool.instance_count > 0:
		pool.visible_instance_count = live.size()


func limb(rings, sides, phase, trunk):
	# Cross-sections use a common azimuth. Fit shading normals to the taper
	# explicitly because trunk height and radius are scaled independently.
	# Model stubs in units of trunk radius, then compress the vertical
	# component in local space to counter the instance height scale.
	var scale_y = Vector3(1., 1. if trunk else .014, 1.)
	var axis = Vector3.UP if trunk else ((rings[-1][0] - rings[0][0]) / scale_y).normalized()
	var side = axis.cross(Vector3.FORWARD).normalized()
	var radial = side.cross(axis)
	for j in rings.size() - 1:
		var taper = (
			(rings[j][1] - rings[j + 1][1]) / ((rings[j][0] - rings[j + 1][0]) / scale_y).length()
		)
		for i in sides:
			for corner in [0, 1, 2, 1, 3, 2]:
				var u = float(i + corner % 2) / sides
				var k = j + (corner >> 1)
				var a = u * TAU + phase
				var r = side * cos(a) + radial * sin(a)
				var foot = (1. + .23 * cos(4. * a)) if trunk and k <= 1 else 1.
				builder.set_uv(Vector2(u, rings[k][0].y * 4.))
				builder.set_normal(((r + taper * axis) / scale_y).normalized())
				builder.add_vertex(rings[k][0] + r * scale_y * rings[k][1] * foot)


func geometry():
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	limb(
		[
			[Vector3(0., -.055, 0.), 2.2],
			[Vector3(0., .014, 0.), 1.58],
			[Vector3(.04, .055, .03), 1.03],
			[Vector3(-.06, .25, .09), .76],
			[Vector3(.15, .44, 0.), .48],
			[Vector3(0., .62, -.1), .04]
		],
		SIDES,
		0.,
		true
	)
	for s in [-1, 1]:
		var root = Vector3(0., .245 + .058 * s, 0.)
		limb(
			[
				[root, .27],
				[root + Vector3(1.87 * s, .021, .37), .19],
				[root + Vector3(2.01 * s, .023, .39), .01]
			],
			4,
			.3,
			false
		)
	builder.index()
	return builder.commit()
