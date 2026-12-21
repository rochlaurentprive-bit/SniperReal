extends RefCounted
## Visual surface queries run once per missed shot. Movement, perception and the
## campaign's cover checks still use the original, coarser collision volumes.
const LIMIT = 24
const TYPES = ["wood", "steel", "stone", "soil", "snow", "glass"]
const LABELS = ["Bois", "Métal", "Pierre", "Terre", "Neige", "Verre"]
const WOOD = 0
const STEEL = 1
const STONE = 2
const SOIL = 3
const SNOW = 4
const GLASS = 5
var fracture = preload("res://fracture.gd").new()
const COLORS = ["e9b879", "ffbc4b", "c6b7a4", "946844", "eef6ff", "b3daeb"]
const UNIT = AABB(-Vector3.ONE * .5, Vector3.ONE)
var surfaces: Array[AABB] = []
var inverse: Array[Transform3D] = []
var kinds = PackedByteArray()
var marks: Array[MeshInstance3D] = []
var textures = {}
var snow_patches = []
var rng = RandomNumberGenerator.new()


func register(world, transform: Transform3D, mat):
	var size = transform.basis.get_scale().abs()
	if size[size.max_axis_index()] < .32 or size[size.min_axis_index()] < .012:
		return
	var kind = STONE
	if mat is StandardMaterial3D:
		var path = mat.albedo_texture.resource_path if mat.albedo_texture else ""
		if mat == world.plank or "wood" in path or "bark" in path:
			kind = WOOD
		elif mat == world.iron or mat == world.dark or mat.metallic > .15 or "metal" in path:
			kind = STEEL
		elif "snow" in path:
			kind = SNOW
	surfaces.append(transform * UNIT)
	inverse.append(transform.affine_inverse())
	kinds.append(kind)


# Traverse the actual 3 m terrain cells front to back. Use terrain_tile's
# diagonal and vertices, including between height samples and at tile seams.
func ground(world, a: Vector3, ray: Vector3, limit: float):
	var x = floorf(a.x / 3.) * 3.
	var z = floorf(a.z / 3.) * 3.
	var sx = signf(ray.x) * 3.
	var sz = signf(ray.z) * 3.
	var tx = (x + maxf(0., sx) - a.x) / ray.x if sx else INF
	var tz = (z + maxf(0., sz) - a.z) / ray.z if sz else INF
	var dx = sx / ray.x if sx else INF
	var dz = sz / ray.z if sz else INF
	var end = a + ray * limit
	while x >= -300 and x < 300 and z >= -300 and z < 300:
		var b = Vector3(x, world.height(x, z), z)
		var c = Vector3(x + 3, world.height(x + 3, z), z)
		var d = Vector3(x + 3, world.height(x + 3, z + 3), z + 3)
		var e = Vector3(x, world.height(x, z + 3), z + 3)
		var p = Geometry3D.segment_intersects_triangle(a, end, b, c, d)
		var q = Geometry3D.segment_intersects_triangle(a, end, b, d, e)
		if p != null or q != null:
			var first = (
				q == null or (p != null and a.distance_squared_to(p) <= a.distance_squared_to(q))
			)
			var n = (d - b).cross(c - b) if first else (e - b).cross(d - b)
			return {
				"point": p if first else q,
				"normal": n.normalized(),
				"kind": SNOW if world.zone == 3 else SOIL
			}
		if minf(tx, tz) >= limit:
			break
		if tx < tz:
			x += sx
			tx += dx
		else:
			z += sz
			tz += dz
	return {}


func trace(world, a: Vector3, ray: Vector3, limit = 310.):
	var result = {}
	var end = a + ray * limit
	for i in surfaces.size():
		if surfaces[i].intersects_segment(a, end) == null:
			continue
		var inv = inverse[i]
		var local = UNIT.intersects_segment(inv * a, inv * end)
		if local == null:
			continue
		var axis = local.abs().max_axis_index()
		var outward = Vector3.ZERO
		outward[axis] = signf(local[axis])
		var normal = (inv.basis.transposed() * outward).normalized()
		if normal.dot(ray) >= 0.:
			continue
		var hit = inv.affine_inverse() * local
		limit = a.distance_to(hit)
		end = hit
		result = {"point": hit, "normal": normal, "kind": kinds[i]}
	for patch in snow_patches:
		if patch[0].intersects_segment(a, end) == null:
			continue
		var faces = patch[1]
		for k in range(0, faces.size(), 3):
			var b = faces[k]
			var c = faces[k + 1]
			var d = faces[k + 2]
			var hit = Geometry3D.segment_intersects_triangle(a, end, b, c, d)
			if hit != null:
				end = hit
				limit = a.distance_to(end)
				result = {"point": hit, "normal": (d - b).cross(c - b).normalized(), "kind": SNOW}
	var vehicle = world.fleet.trace(world, a, end)
	if vehicle:
		result = vehicle
		limit = a.distance_to(vehicle.point)
	var house = world.architecture.trace(world, a, a + ray * limit)
	if house:
		result = house
		limit = a.distance_to(house.point)
	var terrain = ground(world, a, ray, limit)
	return result if terrain.is_empty() else terrain


# Procedural alpha maps shared by all marks and plumes within the region.
func material(kind: int):
	if textures.has(kind):
		return textures[kind]
	var img = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var noise = RandomNumberGenerator.new()
	noise.seed = 129 + kind
	for y in 64:
		for x in 64:
			var v = (Vector2(x, y) - Vector2.ONE * 31.5) / 32.
			var r = v.length()
			var color = Color.WHITE
			if kind == -1:
				color.a = pow(maxf(0., 1. - r * r), 3.) * noise.randf_range(.8, 1.)
			else:
				var angle = v.angle()
				var jitter = (
					sin(angle * 7.) * .034
					+ cos(angle * 19.) * .019
					+ noise.randf_range(-.046, .046)
				)
				if kind == WOOD:
					r = Vector2(v.x * .64, v.y * 1.52).length() + sin(v.y * 164.) * .081
				var edge = r + jitter
				var crack = pow(maxf(0., cos(angle * 9. + r * 1.9 + sin(angle * 4.) * 2.)), 26.)
				color = Color("1b1512") if edge < .22 else Color(COLORS[kind])
				if kind == STEEL and edge >= .22:
					color = Color("dce1e4")
				color.a = (1. - smoothstep(.29, .44, edge)) * .96
				if edge > .36:
					color = Color(
						.13,
						.1,
						.08,
						(
							maxf(.36 - smoothstep(.35, .91, edge) * .36, crack * .85)
							* (1. - smoothstep(.46, .93, r))
						)
					)
			img.set_pixel(x, y, color)
	img.generate_mipmaps()
	var m = StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if kind == -1:
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.billboard_keep_scale = true
		m.vertex_color_use_as_albedo = true
	textures[kind] = m
	return m


func reset():
	for mark in marks:
		mark.queue_free()
	marks.clear()


func stamp(world, hit):
	var n = hit.normal
	var axis = Vector3.UP if absf(n.y) < .96 else Vector3.FORWARD
	var tangent = axis.cross(n).normalized()
	var basis = Basis(tangent, n.cross(tangent), n)
	var mark = MeshInstance3D.new()
	mark.mesh = QuadMesh.new()
	mark.mesh.size = Vector2.ONE * [.225, .082, .194, .245, .31][hit.kind]
	mark.mesh.material = material(hit.kind)
	mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var angle = rng.randf_range(-.14, .14) if hit.kind == WOOD else rng.randf_range(-PI, PI)
	mark.transform = Transform3D(basis.rotated(n, angle), hit.point + n * .004)
	remember(world, mark)


func remember(world, mark):
	world.add_child(mark)
	marks.append(mark)
	if marks.size() > LIMIT:
		marks.pop_front().queue_free()


func spray(world, hit, dust):
	var kind = hit.kind
	var hot = kind == STEEL
	var fx = CPUParticles3D.new()
	fx.position = hit.point + hit.normal * .025
	fx.one_shot = true
	fx.explosiveness = .96
	fx.direction = (hit.normal + Vector3.UP * .32).normalized()
	fx.spread = 46 if dust else 67
	fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if dust:
		fx.amount = 7
		fx.lifetime = .86
		fx.initial_velocity_min = .32
		fx.initial_velocity_max = 1.18
		fx.gravity = Vector3(.31, .43, 0)
		fx.scale_amount_min = .3
		fx.scale_amount_max = .65
		fx.scale_amount_curve = Curve.new()
		fx.scale_amount_curve.add_point(Vector2(0., .16))
		fx.scale_amount_curve.add_point(Vector2(.6, .9))
		fx.scale_amount_curve.add_point(Vector2(1., 1.))
		var tint = Color(COLORS[kind])
		fx.color_ramp = Gradient.new()
		fx.color_ramp.colors = PackedColorArray([Color(tint, .52), Color(tint, 0.)])
		fx.mesh = QuadMesh.new()
		fx.mesh.material = material(-1)
	else:
		fx.amount = 21 if hot else 14
		fx.lifetime = .29 if hot else .44
		fx.initial_velocity_min = 1.3
		fx.initial_velocity_max = 6.7 if hot else 3.6
		fx.gravity = Vector3.DOWN * 11.
		fx.scale_amount_min = .008
		fx.scale_amount_max = .021 if hot else .034
		fx.particle_flag_align_y = true
		if kind == GLASS:
			fx.amount = 11 if world.surface.get_shader_parameter("economy") else 23
			fx.mesh = fracture.sliver()
			fx.scale_amount_min = .006
			fx.scale_amount_max = .027
			fx.particle_flag_rotate_y = true
			fx.angle_min = -180.
			fx.angle_max = 180.
			fx.angular_velocity_min = -680.
			fx.angular_velocity_max = 680.
			fx.lifetime = .55
		else:
			fx.mesh = BoxMesh.new()
			fx.mesh.size = (
				Vector3(.45, 4.8, .45)
				if hot
				else (Vector3(.58, 2.4, .4) if kind == WOOD else Vector3(1., .72, .88))
			)
			var m = StandardMaterial3D.new()
			m.albedo_color = Color(COLORS[kind])
			if hot:
				m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			fx.mesh.material = m
	world.add_child(fx)
	fx.finished.connect(fx.queue_free)
	fx.emitting = true


func play(g, hit):
	if hit.is_empty():
		return
	if hit.kind == GLASS:
		g.world.architecture.blackout(g.world, hit)
		remember(g.world, fracture.create(hit))
	else:
		stamp(g.world, hit)
	spray(g.world, hit, false)
	if hit.kind not in [STEEL, GLASS]:
		spray(g.world, hit, true)
	g.sound("impact_" + TYPES[hit.kind], -11 if hit.kind == STEEL else -14, hit.point)
