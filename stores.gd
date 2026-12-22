extends RefCounted
## One shared single-surface mesh per level and one draw per visible depot.
## Keep hit geometry independent of the current level and the player's lens.
const FINISH = preload("res://stores.gdshader")
const WOOD = preload("res://art/wood_table_worn.jpg")
const STEEL = preload("res://art/metal_plate.jpg")
const CORE = Vector3(1.3, 1.1, 1.35)
const CENTER = Vector3(0., .42, 0.)
const STRAP = Vector3(.09, 1.077, 1.39)
var depots = []
var origins = []
var full: ArrayMesh
var low: ArrayMesh
var economy = false
var builder = SurfaceTool.new()


func place(w, base):
	origins.append(base)
	w.blocks.append(AABB(base + CENTER - CORE * .5, CORE))
	# Only register boards, rails and straps large enough to leave a mark.
	hit(w, base + CENTER, CORE, w.plank)
	for i in 5:
		hit(w, base + Vector3(0, .051 + i * .203, 0), Vector3(1.314, .193, 1.366), w.plank)
		hit(w, base + Vector3((i - 2) * .26, .984, 0), Vector3(.251, .032, 1.35), w.plank)
	for side in [-1, 1]:
		hit(w, base + Vector3(side * .45, .468, 0), STRAP, w.iron)
		hit(w, base + Vector3(side * .652, .835, 0), Vector3(.058, .17, 1.355), w.plank)


func hit(w, p, size, mat):
	w.impacts.register(w, Transform3D(Basis.from_scale(size), p), mat)


func part(shape, p, size, finish, tint):
	var data = shape.get_mesh_arrays()
	for i in data[Mesh.ARRAY_INDEX]:
		builder.set_normal(data[Mesh.ARRAY_NORMAL][i])
		builder.set_uv2(Vector2(finish, tint))
		builder.add_vertex(p + size * data[Mesh.ARRAY_VERTEX][i])


func bake(fine):
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cube = BoxMesh.new()
	if fine:
		part(cube, CENTER, CORE, 0., .56)
		for i in 5:
			part(
				cube,
				Vector3(0, .051 + i * .203, 0),
				Vector3(1.314, .193, 1.366),
				0.,
				.89 + (i % 3) * .09
			)
			part(
				cube,
				Vector3((i - 2) * .26, .984, 0),
				Vector3(.251, .032, 1.35),
				0.,
				.92 + (i % 2) * .1
			)
	else:
		part(cube, Vector3(0, .435, 0), Vector3(1.314, 1.13, 1.366), 0., .98)
	var rivet = SphereMesh.new()
	rivet.radius = .5
	rivet.height = 1.
	rivet.radial_segments = 6
	rivet.rings = 2
	for side in [-1, 1]:
		var x = side * .45
		part(cube, Vector3(x, .468, 0), STRAP, 1., .74)
		part(cube, Vector3(side * .652, .835, 0), Vector3(.058, .17, 1.355), 0., .84)
		if not fine:
			continue
		for end in [-1, 1]:
			part(cube, Vector3(x, .752, end * .704), Vector3(.125, .178, .028), 1., 1.25)
			part(cube, Vector3(x, .771, end * .728), Vector3(.066, .077, .034), 1., .52)
			for y in [.16, .63, .91]:
				part(rivet, Vector3(x, y, end * .696), Vector3(.033, .033, .019), 1., 1.38)
			# Turned lip at the foot of each clasp.
			part(cube, Vector3(x, .679, end * .723), Vector3(.129, .024, .033), 1., 1.42)
	builder.index()
	return builder.commit()


func finish(w, ink):
	full = bake(true)
	low = bake(false)
	var paint = ShaderMaterial.new()
	paint.shader = FINISH
	paint.set_shader_parameter("boards", WOOD)
	paint.set_shader_parameter("iron", STEEL)
	paint.set_shader_parameter("stencil", ink)
	paint.set_shader_parameter("wet", [.48, .05, .8, .16, .93][w.zone])
	for index in w.SITES.size():
		var node = MultiMeshInstance3D.new()
		var multi = MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = low
		multi.instance_count = 5
		var center = origins[index * 5 + 2]
		node.position = center
		for i in 5:
			multi.set_instance_transform(
				i, Transform3D(Basis.IDENTITY, origins[index * 5 + i] - center)
			)
		node.multimesh = multi
		node.material_override = paint
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.add_child(node)
		depots.append(node)


func detail(frame, scale_, aspect):
	for node in depots:
		var p = frame * (node.position + CENTER)
		var depth = maxf(-p.z, 0.) * scale_
		var near = node.multimesh.mesh == full
		# Bound the entire line of five cases, including the two end caps.
		var visible = p.z < 6. and absf(p.x) < depth * aspect + 9. and absf(p.y) < depth + 8.
		var limit = (5.5 if economy else 10.) + (2. if near else 0.)
		var close = visible and depth < limit
		if close != near:
			node.multimesh.mesh = full if close else low
