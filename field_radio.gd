extends RefCounted
## Fictional wartime field receiver. Model origin is the foot of its timber chest.
## Geometry is baked once per front. Near parts share eight materials.
const Damage = preload("res://short_circuit.gd")
const PANEL = preload("res://art/relay/panel.jpg")
const SCALE = preload("res://art/relay/dial.png")
var w
var shell
var metal
var brass
var wire
var planks
var backing
var dial
var face
var ruins = []
var spent


func _init(world):
	w = world
	shell = finish("838875", "metal_plate", .36, .22, .25)
	metal = finish("827c71", "metal_plate", .25, .37, .21)
	brass = finish("deb579", "", .19, .32, .28)
	wire = finish("282621", "", .2, .14, .095)
	planks = finish("ac8358", "wood_table_worn", .31, 0., .24)
	backing = finish("503c30", "wood_table_worn", .38, 0., .07)
	face = StandardMaterial3D.new()
	face.albedo_texture = PANEL
	face.emission_enabled = true
	face.emission = Color.WHITE
	face.emission_texture = PANEL
	face.emission_energy_multiplier = .145
	dial = StandardMaterial3D.new()
	dial.albedo_texture = SCALE
	dial.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED


func finish(tint, texture, size, metallic, level):
	var m = w.mat(tint, texture, size, metallic).duplicate()
	m.emission_enabled = true
	m.emission = Color(tint)
	m.emission_texture = m.albedo_texture
	m.emission_energy_multiplier = level
	return m


func panel(n, center, size, m):
	var part = MeshInstance3D.new()
	part.mesh = QuadMesh.new()
	part.mesh.size = size
	part.material_override = m
	n.add_child(part)
	part.position = center


func rod(n, a: Vector3, b: Vector3, r, m, segments = 8):
	var direction = (b - a).normalized()
	var axis = Vector3.RIGHT if absf(direction.z) > .97 else Vector3.BACK
	var x = direction.cross(axis).normalized()
	var piece = w.round_part(n, (a + b) * .5, r, a.distance_to(b), m, Vector3.ZERO, -1., segments)
	piece.basis = Basis(x, direction, x.cross(direction))


func lead(n, a, b, c, d, r = .008):
	var start = a
	for j in range(1, 13):
		var end = a.bezier_interpolate(b, c, d, j / 12.)
		rod(n, start, end, r, wire, 6)
		start = end


func front(n, x, y, z, r, depth, m, segments = 12):
	w.round_part(n, Vector3(x, y, z), r, depth, m, Vector3(PI / 2, 0, 0), -1., segments)


func chest(n):
	w.box(n, Vector3(0, .437, 0), Vector3(1.32, .874, .66), backing)
	w.box(n, Vector3(0, .865, 0), Vector3(1.38, .07, .73), planks)
	for side in [-1, 1]:
		w.box(n, Vector3(.54 * side, .445, 0), Vector3(.065, .907, .743), metal)
		rod(n, Vector3(side * .713, .618, -.102), Vector3(side * .713, .618, .102), .022, wire)
		for j in [-1, 1]:
			w.box(n, Vector3(.54 * j, .746, .4 * side), Vector3(.062, .113, .032), brass)


func chest_detail(n):
	for side in [-1, 1]:
		for i in 5:
			w.box(n, Vector3(0, .095 + i * .166, side * .337), Vector3(1.32, .155, .031), planks)
		for j in [-1, 1]:
			var x = .54 * j
			w.box(n, Vector3(x, .78, .377 * side), Vector3(.126, .145, .028), metal)
			for y in [.14, .58, .846]:
				front(n, x, y, .393 * side, .013, .018, wire, 8)
		w.box(n, Vector3(.67 * side, .64, 0), Vector3(.045, .092, .29), metal)
	# Two folding stays on the front of the case.
	for x in [-.365, .365]:
		w.box(n, Vector3(x, .708, .366), Vector3(.038, .151, .031), wire)
		front(n, x, .693, .39, .011, .017, brass)


func build():
	var n = Node3D.new()
	chest(n)
	w.box(n, Vector3(0, 1.21, 0), Vector3(.988, .62, .552), shell)
	w.box(n, Vector3(0, 1.22, .286), Vector3(.946, .576, .034), metal)
	panel(n, Vector3(0, 1.22, .305), Vector2(.908, .558), face)
	panel(n, Vector3(.211, 1.35, .326), Vector2(.354, .147), dial)
	rod(n, Vector3(-.402, 1.48, 0), Vector3(-.402, 1.71, 0), .048, wire)
	rod(n, Vector3(-.402, 1.7, 0), Vector3(-.402, 3.4, 0), .012, metal)
	for x in [.119, .312]:
		front(n, x, 1.101, .345, .061, .073, wire, 20)
	# Keep this outer loop of the lead in the silhouette at distance.
	rod(n, Vector3(-.302, 1.038, .35), Vector3(-.421, .893, .473), .009, wire)
	var simple_count = n.get_child_count()
	chest_detail(n)
	for side in [-1, 1]:
		for y in [.945, 1.492]:
			w.box(n, Vector3(.477 * side, y, 0), Vector3(.067, .072, .588), metal)
		# Ventilation slots on both sides and bolts on the face plate.
		for z in 8:
			w.box(n, Vector3(.495 * side, 1.31, z * .052 - .18), Vector3(.007, .19, .023), wire)
		for y in [.98, 1.46]:
			front(n, .412 * side, y, .313, .013, .014, brass)
			w.box(
				n,
				Vector3(.412 * side, y, .322),
				Vector3(.019, .003, .003),
				wire,
				Vector3(0, 0, .49)
			)
		w.box(n, Vector3(.211 + .19 * side, 1.35, .321), Vector3(.019, .18, .045), brass)
		# Side guards protect the two tuning knobs.
		var x = side * .451
		for y in [1.02, 1.42]:
			rod(n, Vector3(x, y, .273), Vector3(x, y, .394), .015, metal)
		rod(n, Vector3(x, 1.01, .394), Vector3(x, 1.43, .394), .016, metal)
	for y in [1.256, 1.444]:
		w.box(n, Vector3(.211, y, .321), Vector3(.399, .018, .045), brass)
	# Cloth-covered speaker behind horizontal stamped ribs.
	for i in range(-3, 4):
		var width = 2. * sqrt(.154 * .154 - pow(.038 * i, 2.))
		w.box(
			n,
			Vector3(-.216, 1.234 + i * .038, .318),
			Vector3(width, .017, .02),
			shell,
			Vector3(-.3, 0, 0)
		)
	for j in 2:
		var x = .119 + j * .193
		front(n, x, 1.101, .314, .071, .014, brass, 20)
		front(n, x, 1.101, .384, .048, .01, metal, 20)
		front(n, x, 1.101, .392, .032, .008, wire, 16)
		var angle = .68 if j else -.89
		w.box(
			n,
			Vector3(x + sin(angle) * .026, 1.101 + cos(angle) * .026, .397),
			Vector3(.007, .048, .004),
			brass,
			Vector3(0, 0, -angle)
		)
		for i in 16:
			var a = i * TAU / 16
			w.box(
				n,
				Vector3(x + .061 * sin(a), 1.101 + .061 * cos(a), .348),
				Vector3(.007, .005, .052),
				metal,
				Vector3(0, 0, -a)
			)
		var terminal = -.302 + .162 * j
		front(n, terminal, 1.038, .329, .025, .041, brass)
		front(n, terminal, 1.038, .353, .017, .021, wire)
	# Insulator rings, antenna ferrule, carrying handle and hanging cables.
	for j in 4:
		w.round_part(
			n, Vector3(-.402, 1.545 + j * .038, 0), .055, .018, brass, Vector3.ZERO, -1., 10
		)
	for x in [-.171, .171]:
		w.box(n, Vector3(x, 1.56, 0), Vector3(.04, .09, .052), metal)
	rod(n, Vector3(-.19, 1.6, 0), Vector3(.19, 1.6, 0), .029, wire)
	lead(
		n,
		Vector3(-.421, .893, .473),
		Vector3(-.76, .63, .48),
		Vector3(-.76, 1.21, .29),
		Vector3(-.48, 1.19, .07)
	)
	lead(
		n,
		Vector3(-.14, 1.038, .35),
		Vector3(-.06, .62, .505),
		Vector3(.48, .499, .47),
		Vector3(.54, .775, .404)
	)
	# All secondary parts share the same material batches on the close mesh.
	for i in range(simple_count, n.get_child_count()):
		n.get_child(i).set_meta("detail_only", true)
	return n


func wreck():
	var n = Node3D.new()
	chest(n)
	chest_detail(n)
	w.box(n, Vector3(.03, 1.04, 0), Vector3(.951, .27, .53), wire, Vector3(.085, .022, -.026))
	w.box(n, Vector3(.03, 1.08, -.24), Vector3(.946, .36, .054), metal, Vector3(-.19, 0, .048))
	for side in [-1, 1]:
		w.box(
			n,
			Vector3(side * .466, 1.176, 0),
			Vector3(.042, .51, .503),
			metal,
			Vector3(.1, 0, -.18 * side)
		)
	for i in 5:
		var x = -.284 + i * .129
		w.round_part(
			n,
			Vector3(x, 1.184, -.04),
			.049,
			.154 + .024 * (i % 2),
			metal,
			Vector3(.1, 0, .6 * sin(i)),
			.036,
			8
		)
		w.box(n, Vector3(x, 1.033, .28), Vector3(.086, .064, .027), metal)
	rod(n, Vector3(-.48, 1.32, 0), Vector3(-.82, 1.563, .17), .014, wire)
	lead(
		n,
		Vector3(-.36, 1.159, .252),
		Vector3(-.377, .58, .76),
		Vector3(.29, .38, .52),
		Vector3(.34, 1.12, .244)
	)
	return n


func prepare(actors):
	var source = wreck()
	spent = actors.bake(source)[0]
	source.free()


func destroy(g, radio):
	var remains = Damage.new()
	w.add_child(remains)
	remains.transform = radio.transform
	remains.start(spent, g.economy)
	ruins.append(remains)
	var clip = g.sound("arc", -3., radio.position + Vector3.UP * 1.26)
	if clip:
		clip.unit_size = 36.
		remains.audio = clip


func reset():
	for remains in ruins:
		if is_instance_valid(remains):
			remains.free()
	ruins.clear()
