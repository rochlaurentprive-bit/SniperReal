extends RefCounted
## Dispatch case. A bevelled leather shell, a rolled flap, brass fittings and a stitched label.
## Assembled once per region. Only silhouette pieces survive the distant bake.
var w
var shell
var strap
var lining
var brass
var root


func _init(model):
	w = model.w
	shell = model.field.finish("b97948", "metal_plate", .22, 0., .24)
	strap = model.field.finish("61341f", "metal_plate", .17, 0., .15)
	lining = model.field.finish("dbc395", "damaged_plaster", .16, 0., .3)
	brass = model.field.brass


func part(p, dims, material, detail = false, turn = 0.):
	w.box(root, p, dims, material, Vector3(0., 0., turn))
	if detail:
		root.get_child(-1).set_meta("detail_only", true)


func cushion(p, size, radius, material):
	var source = BoxMesh.new()
	source.size = size
	source.subdivide_width = 5
	source.subdivide_height = 5
	source.subdivide_depth = 3
	var data = source.surface_get_arrays(0)
	var half = size * .5
	var bound = half - Vector3.ONE * radius
	var vertices = data[Mesh.ARRAY_VERTEX]
	var normals = data[Mesh.ARRAY_NORMAL]
	for i in vertices.size():
		var v = vertices[i]
		for k in 3:
			var a = absf(v[k]) / half[k]
			if a < .98:
				v[k] = signf(v[k]) * minf(bound[k], a * bound[k] * 1.6)
		var inside = v.clamp(-bound, bound)
		var normal = (v - inside).normalized()
		normals[i] = normal
		vertices[i] = inside + normal * radius
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_NORMAL] = normals
	var piece = MeshInstance3D.new()
	piece.mesh = ArrayMesh.new()
	piece.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	piece.material_override = material
	root.add_child(piece)
	piece.position = p


func build():
	root = Node3D.new()
	cushion(Vector3(0, .234, 0), Vector3(.652, .483, .226), .032, strap)
	cushion(Vector3(0, .235, .09), Vector3(.616, .404, .131), .032, shell)
	cushion(Vector3(0, .385, .027), Vector3(.672, .227, .31), .033, shell)
	part(Vector3(0, .277, .179), Vector3(.604, .013, .012), strap)
	part(Vector3(0, .579, .01), Vector3(.23, .032, .049), strap)
	part(Vector3(0, .386, .188), Vector3(.172, .082, .012), brass, true)
	part(Vector3(0, .386, .197), Vector3(.149, .061, .007), lining, true)
	for n in 3:
		part(
			Vector3(-.005 * n, .402 - .016 * n, .202),
			Vector3(.118 - .023 * n, .005, .003),
			strap,
			true
		)
	for side in [-1., 1.]:
		part(Vector3(side * .126, .545, .01), Vector3(.029, .102, .042), strap, false, side * .39)
		part(Vector3(side * .142, .507, .01), Vector3(.063, .022, .066), brass, true)
		var x = side * .215
		part(Vector3(x, .502, .029), Vector3(.061, .013, .269), strap)
		part(Vector3(x, .297, .182), Vector3(.061, .374, .022), strap)
		part(Vector3(x, .258, -.127), Vector3(.061, .419, .018), strap)
		part(Vector3(x, .126, .172), Vector3(.075, .166, .023), strap, true)
		for edge in [-1., 1.]:
			part(Vector3(x + edge * .038, .207, .201), Vector3(.009, .071, .015), brass, true)
			part(Vector3(x, .207 + edge * .035, .201), Vector3(.084, .009, .015), brass, true)
		for j in 9:
			part(
				Vector3(side * (.018 + .019 * j), .293, .184),
				Vector3(.012, .003, .003),
				lining,
				true
			)
		part(Vector3(x, .209, .213), Vector3(.009, .059, .009), brass, true)
		for y in [.119, .412]:
			var stud = w.round_part(
				root, Vector3(x, y, .197), .009, .011, brass, Vector3(PI / 2, 0, 0), -1., 8
			)
			stud.set_meta("detail_only", true)
	return root
