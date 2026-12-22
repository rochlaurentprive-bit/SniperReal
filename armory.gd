extends RefCounted
## Build the close-up meshes in local space. Profile coordinates are millimetres.
var w
var economy = false
var m
# The authoring script uses these materials only as surface identifiers.
# The Android build loads the seven precompiled meshes directly.
var steel = StandardMaterial3D.new()
var rim = StandardMaterial3D.new()
var iron = StandardMaterial3D.new()
var wood = StandardMaterial3D.new()
var hide = StandardMaterial3D.new()
var welt = StandardMaterial3D.new()
var twill = StandardMaterial3D.new()
var gold = StandardMaterial3D.new()
var ink = StandardMaterial3D.new()
var brass = StandardMaterial3D.new()
var lens = StandardMaterial3D.new()
var binding = StandardMaterial3D.new()
var thread = StandardMaterial3D.new()
var copper = StandardMaterial3D.new()
var scale_ring = StandardMaterial3D.new()
var surfaces = [
	steel,
	rim,
	iron,
	wood,
	hide,
	welt,
	twill,
	gold,
	ink,
	brass,
	lens,
	binding,
	thread,
	copper,
	scale_ring
]


func _init(model):
	m = model
	w = model.w


# Small raised segments along a line of stitching.
func seam(parent, a, b, count, size = .00054):
	var step = (b - a) / count
	for i in count:
		var at = a + step * (i + .5)
		var t = Basis(Quaternion(Vector3.UP, step.normalized()))
		w.round_part(parent, at, size, step.length() * .62, thread, t.get_euler(), -1, 5)


# Smooth oval cross sections along local Z. Each row specifies Z, centre Y,
# half-width and half-height. The end rings are buried inside adjoining parts.
func shape(parent, material, rows, count = 20):
	if economy:
		count = maxi(8, count / 2)
	var mesh = SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in rows.size():
		var row = rows[j]
		var a = rows[maxi(0, j - 1)]
		var b = rows[mini(j + 1, rows.size() - 1)]
		for i in count:
			var u = TAU * i / count
			var x = cos(u)
			var y = sin(u)
			var along = Vector3(x * (b[2] - a[2]), b[1] - a[1] + y * (b[3] - a[3]), b[0] - a[0])
			var around = Vector3(-row[2] * y, row[3] * x, 0)
			mesh.set_normal(around.cross(along).normalized())
			mesh.set_uv(Vector2(float(i) / count, float(j) / rows.size()))
			mesh.add_vertex(Vector3(row[2] * x, row[1] + row[3] * y, row[0]) * .001)
			if j:
				var k = (j - 1) * count + i
				var l = (j - 1) * count + (i + 1) % count
				for ix in [k, k + count, l, l, k + count, l + count]:
					mesh.add_index(ix)
	var n = MeshInstance3D.new()
	n.mesh = mesh.commit()
	n.material_override = material
	parent.add_child(n)
	return n


func barrel(g):
	shape(
		g,
		wood,
		[
			[-790, -14, 16, 14],
			[-767, -14, 21, 23],
			[-559, -13, 25, 28],
			[-527, -13, 26, 28],
			[-332, -15, 28, 32],
			[-300, -19, 31, 36],
			[-245, -29, 32, 37],
			[-197, -38, 32, 33],
			[-55, -38, 31, 36],
			[-12, -33, 30, 31],
			[16, -36, 27, 29],
			[57, -52, 25, 28],
			[84, -58, 25, 30],
			[119, -56, 28, 39],
			[141, -48, 30, 47],
			[341, -72, 36, 72]
		],
		32
	)
	m.tube(g, -.633, 0, .017, .708, steel, .011)
	m.tube(g, -.97, 0, .015, .021, iron)
	for z in [-.768, -.536, -.302]:
		var r = .027 if z < -.7 else (.031 if z < -.5 else .039)
		m.tube(g, z, -.014, r, .022, iron)
		m.tube(g, z + .011, -.014, r + .0003, .0017, rim)
		w.round_part(g, Vector3(0, -.024, z), .006, r * 2 + .002, steel, Vector3(0, 0, PI * .5))
	w.box(g, Vector3(0, -.052, -.127), Vector3(.052, .044, .185), iron)
	m.tube(g, -.239, .001, .027, .108, steel)
	m.tube(g, -.216, .001, .028, .004, rim)
	# Leave a channel in the receiver for the moving bolt and rounds.
	for side in [-1, 1]:
		w.box(g, Vector3(.021 * side, -.007, -.115), Vector3(.009, .027, .154), steel)
		w.box(g, Vector3(.021 * side, .006, -.115), Vector3(.009, .002, .138), rim)
		w.round_part(g, Vector3(.031 * side, -.031, -.207), .008, .005, iron, Vector3(0, 0, PI / 2))
	w.box(g, Vector3(0, -.018, -.119), Vector3(.04, .006, .144), ink)
	m.tube(g, -.037, 0, .026, .032, iron)
	optics(g)


func optics(g):
	var y = .082
	for z in [-.283, -.044]:
		w.box(g, Vector3(0, .04, z), Vector3(.03, .059, .028), steel)
		m.tube(g, z, y, .03, .023, iron)
		for side in [-1, 1]:
			var p = Vector3(side * .028, y, z)
			w.box(g, p, Vector3(.014, .013, .022), steel)
			w.round_part(g, p, .006, .02, rim, Vector3(0, 0, PI / 2), -1, 16)
			w.box(
				g,
				p + Vector3.RIGHT * side * .01,
				Vector3(.001, .002, .009),
				ink,
				Vector3(.55, 0, 0)
			)
	m.tube(g, -.174, y, .023, .351, steel)
	m.tube(g, -.363, y, .023, .097, steel, .04)
	m.tube(g, -.427, y, .041, .045, iron)
	m.tube(g, .002, y, .034, .06, steel, .027)
	m.tube(g, .04, y, .035, .032, iron)
	for z in [-.433, -.414, -.315, -.145, -.116, -.083, -.026, .019, .027, .053]:
		var radius = .042 if z < -.41 else (.036 if z > 0 else .024)
		m.tube(g, z, y, radius, .002, rim if z in [-.414, -.145, .019, .053] else iron)
	for j in range(0, 64, 4 if economy else 1):
		var phi = TAU * j / 64.
		w.box(
			g,
			Vector3(.035 * sin(phi), y + .035 * cos(phi), .04),
			Vector3(.0014, .002, .018),
			steel,
			Vector3(0, 0, -phi)
		)
	m.tube(g, .056, y, .034, .006, steel)
	m.tube(g, .059, y, .032, .003, ink)
	m.tube(g, .061, y, .028, .002, lens)
	# Stepped ocular rim, locking ring and a brass index stud.
	m.tube(g, .058, y, .033, .001, rim)
	m.tube(g, .0606, y, .0297, .00065, steel)
	m.tube(g, .012, y, .035, .008, scale_ring)
	m.tube(g, .0168, y, .0356, .0013, rim)
	w.round_part(g, Vector3(-.012, y + .033, .003), .0017, .003, gold, Vector3(0., 0., .31))
	for side in [-1, 1]:
		for z in [-.044, -.283]:
			w.box(g, Vector3(.017 * side, .035, z), Vector3(.005, .018, .04), iron)
			for off in [-.011, .011]:
				w.round_part(
					g,
					Vector3(.020 * side, .035, z + off),
					.0045,
					.003,
					rim,
					Vector3(0, 0, PI / 2),
					-1,
					16
				)
				w.box(
					g,
					Vector3(.0216 * side, .035, z + off),
					Vector3(.00055, .001, .007),
					ink,
					Vector3(.73, 0, 0)
				)
	# Shoulder and receiver reinforcement on the sides of the stock.
	for side in [-1, 1]:
		for z in [-.21, -.071, .109]:
			w.round_part(
				g, Vector3(.030 * side, -.037, z), .0065, .004, steel, Vector3(0, 0, PI / 2), -1, 16
			)
			w.round_part(
				g, Vector3(.032 * side, -.037, z), .004, .0016, rim, Vector3(0, 0, PI / 2), -1, 16
			)
			w.box(
				g,
				Vector3(.033 * side, -.037, z),
				Vector3(.0006, .0013, .007),
				iron,
				Vector3(-.4, 0, 0)
			)
	for z in [-.176, -.151]:
		m.tube(g, z, y, .0246, .002, rim)
	for tilt in [0., -PI * .5]:
		var dial = m.group(g, Vector3(0, y, -.165))
		dial.rotation.z = tilt
		w.round_part(dial, Vector3.UP * .032, .019, .034, iron, Vector3.ZERO, -1, 32)
		w.round_part(dial, Vector3.UP * .043, .022, .013, steel, Vector3.ZERO, -1, 32)
		w.round_part(dial, Vector3.UP * .054, .022, .011, iron, Vector3.ZERO, -1, 32)
		w.round_part(dial, Vector3.UP * .06, .02, .002, rim, Vector3.ZERO, -1, 32)
		w.round_part(dial, Vector3.UP * .061, .018, .002, steel, Vector3.ZERO, -1, 32)
		w.box(dial, Vector3.UP * .062, Vector3(.019, .001, .002), ink)
		for i in range(0, 36, 3 if economy else 1):
			var a = TAU * i / 36.
			var p = Vector3(sin(a), 0, cos(a)) * .022
			w.box(dial, p + Vector3.UP * .054, Vector3(.0015, .01, .002), steel, Vector3(0, a, 0))
			w.box(
				dial,
				p + Vector3.UP * .043,
				Vector3(.0009, .01 if i % 3 == 0 else .005, .0008),
				gold,
				Vector3(0, a, 0)
			)


func action(node):
	m.tube(node, -.059, 0, .016, .157, rim)
	m.tube(node, .011, 0, .021, .024, steel)
	m.tube(node, .024, 0, .018, .004, iron)
	m.tube(node, .027, 0, .011, .005, rim)
	w.round_part(node, Vector3(.046, -.009, 0), .008, .082, steel, Vector3(0, 0, 1.34), .011, 16)
	m.oval(node, Vector3(.087, -.019, 0), Vector3(.036, .034, .035), steel)
	m.tube(node, .031, 0, .009, .003, iron)
	m.tube(node, .033, 0, .006, .002, rim)
	w.box(node, Vector3(0, 0, .034), Vector3(.009, .001, .0007), ink, Vector3(0, 0, -.42))
	for z in [-.102, -.046, .003, .018]:
		m.tube(node, z, 0, .0164 if z < 0. else .02135, .002, iron)
	w.box(node, Vector3(.012, .011, -.058), Vector3(.007, .004, .127), steel, Vector3(0, 0, .77))
	for z in [.012, .018]:
		m.tube(node, z, 0, .0216, .00085, rim)
	w.round_part(node, Vector3(.067, -.015, 0), .009, .006, rim, Vector3(0, 0, 1.34))


func cartridge(node, live):
	m.tube(node, .002, 0, .008, .054, brass, .007)
	m.tube(node, .031, 0, .008, .003, gold)
	m.tube(node, -.027, 0, .007, .006, brass, .005)
	m.tube(node, -.033, 0, .005, .006, gold)
	m.tube(node, .026, 0, .00813, .0011, iron)
	m.tube(node, .0274, 0, .00818, .00064, gold)
	m.tube(node, .033, 0, .0038, .0012, copper)
	m.tube(node, .03372, 0, .0028, .0005, gold)
	if not live:
		m.tube(node, .034, 0, .0012, .0005, iron)
	if live:
		m.tube(node, -.042, 0, .0045, .013, copper, .0008)
	else:
		m.tube(node, -.036, 0, .004, .001, ink)


func cuff(node):
	shape(
		node,
		twill,
		[
			[0, 0, 38, 33],
			[8, 0, 48, 41],
			[31, 0, 46, 40],
			[34, 0, 51, 45],
			[39, 0, 48, 44],
			[44, 0, 58, 51],
			[52, 2, 59, 50],
			[70, 3, 54, 50],
			[88, 2, 63, 60],
			[103, 1, 57, 53],
			[117, 2, 62, 56],
			[128, 1, 59, 54],
			[161, -3, 65, 59],
			[350, 0, 82, 80]
		]
	)
	shape(node, hide, [[3, 0, 44, 39], [7, 0, 49, 43], [25, 0, 48, 42], [29, 0, 46, 40]])
	for z in [8, 24]:
		shape(node, welt, [[z, 0, 49, 43], [z + 1, 0, 49, 43]])
	w.round_part(node, Vector3(0, .043, .015), .006, .004, rim)
	w.round_part(node, Vector3(0, .045, .015), .0038, .0013, iron)
	for z in [67, 108, 140]:
		shape(node, twill, [[z - 17, 0, 56, 50], [z - 3, 1, 62, 57], [z, 0, 64, 58], [z + 6, 0, 58, 52]], 18).rotation.z = (
			z * .013
		)
	for side in [-1, 1]:
		seam(node, Vector3(.026 * side, .042, .038), Vector3(.028 * side, .056, .13), 15)
		seam(node, Vector3(.028 * side, .056, .13), Vector3(.036 * side, .069, .32), 25)
	for i in 32:
		var angle = i * TAU / 32.
		w.box(
			node,
			Vector3(.0485 * sin(angle), .0426 * cos(angle), .011),
			Vector3(.005, .001, .0012),
			thread,
			Vector3(0, 0, -angle)
		)


func support(node):
	# Left glove rests underneath the fore-end. Fingertips curl back over it.
	# Fitted leather over the back of the hand. The pads line up with
	# each metacarpal, with thinner layers towards the little finger.
	shape(node, hide, [[-518, -60, 3, 3], [-513, -62, 24, 15], [-506, -64, 37, 23], [-492, -65, 43, 28], [-474, -65, 46, 29], [-452, -65, 48, 30], [-430, -66, 47, 29], [-415, -65, 39, 22], [-407, -62, 25, 13], [-403, -62, 5, 4]]).position.x = -.009
	for j in 4:
		var at = -.498 + .024 * j
		var top = [-.081, -.085, -.086, -.080][j]
		var knuckle = m.oval(node, Vector3(.015, top, at), Vector3(.044, .017, .021), binding)
		knuckle.rotation.z = .28
		var ridge = Vector3(.001, top - .012, at)
		var heel = Vector3(-.038, top - .005, lerpf(at, -.431, .43))
		seam(node, ridge, heel, 7, .00073)
		seam(node, Vector3(.028, top - .005, at), ridge, 5, .00069)
		m.oval(node, Vector3(.029, -.062, at), Vector3(.028, .038, .023), hide)
	# Reinforced patch at the base of the thumb.
	var patch = m.oval(node, Vector3(-.038, -.065, -.473), Vector3(.049, .045, .076), binding)
	patch.rotation.y = .31
	seam(node, Vector3(-.047, -.077, -.496), Vector3(-.054, -.078, -.45), 8, .0007)
	for i in 4:
		var finger = m.group(node, Vector3(0, 0, -.502 + .026 * i))
		finger.rotation.y = (2 - i) * .066
		var finger_mesh = shape(
			finger,
			hide,
			[
				[-26, 8, 1, 1],
				[-19, 19, 11, 12],
				[-8, 29, 12, 13],
				[6, 33, 12, 12],
				[13, 34, 11, 11],
				[25, 34, 10, 11],
				[33, 29, 9, 10],
				[37, 24, 2, 2]
			],
			12
		)
		finger_mesh.rotation.x = -PI * .5
		finger_mesh.rotation.y = -PI * .5
		finger_mesh.position.y = -.044
	var thumb = shape(
		node,
		hide,
		[
			[-511, -15, 2, 2],
			[-506, -12, 11, 14],
			[-485, -13, 15, 16],
			[-477, -12, 14, 15],
			[-453, -16, 17, 19],
			[-435, -29, 21, 23],
			[-420, -51, 24, 25],
			[-405, -64, 18, 21]
		]
	)
	thumb.position.x = -.041
	shape(node, welt, [[-501, 0, 1, 1], [-480, 2, 1, 1], [-458, -1, 1, 1], [-437, -12, 1, 1], [-420, -33, 1, 1]], 8).position.x = -.048
	var sleeve = m.group(node, Vector3(-.043, -.072, -.431))
	sleeve.set_meta("fixed", true)
	sleeve.rotation = Vector3(.54, -.67, .22)
	cuff(sleeve)


func grip(node):
	# Right hand coordinates are relative to the centre of the grasp.
	shape(
		node,
		hide,
		[
			[-20, 12, 6, 6],
			[-16, 15, 41, 17],
			[-3, 18, 46, 20],
			[21, 19, 45, 19],
			[39, 18, 42, 16],
			[67, 12, 37, 18],
			[93, 7, 36, 24],
			[123, 1, 34, 26]
		]
	)
	for i in 4:
		var x = (i - 1.5) * .021
		var digit = m.group(node, Vector3(x, 0, .004 if i == 3 else 0.))
		digit.set_meta("digit", i + 1)
		digit.rotation.y = -x * 2
		digit.scale = Vector3.ONE * (.86 if i == 3 else 1.)
		finger(digit)
	var thumb = shape(
		node,
		hide,
		[
			[-25, -10, 1, 1],
			[-23, -10, 7, 7],
			[-19, -9, 10, 11],
			[-12, -8, 12, 13],
			[5, -5, 15, 15],
			[16, -6, 14, 15],
			[31, -5, 17, 17],
			[53, 2, 19, 21],
			[70, 8, 13, 14]
		]
	)
	thumb.set_meta("digit", 5)
	thumb.position.x = -.039
	thumb.rotation.y = .23
	# Raised leather pads across the metacarpals, stitched at the wrist.
	for i in 4:
		var x = (i - 1.5) * .019
		var pad = m.oval(node, Vector3(x, .034, .019), Vector3(.017, .012, .031), binding)
		pad.set_meta("digit", i + 1)
		seam(node, Vector3(x, .039, .034), Vector3(x * .79, .031, .062), 6)
	for side in [-1, 1]:
		seam(node, Vector3(.035 * side, .029, .012), Vector3(.029 * side, .021, .073), 11)
	shape(node, welt, [[57, 12, 39, 18], [60, 12, 39, 18], [61, 12, 38, 17]])
	shape(node, hide, [[76, 6, 35, 22], [88, 4, 40, 27], [111, 3, 40, 29], [136, 2, 38, 28]])
	shape(node, binding, [[77, 4, 39, 26], [79, 4, 41, 28], [96, 4, 41, 29], [98, 4, 40, 28]])
	for z in [80, 94]:
		shape(node, welt, [[z, 4, 41.5, 28.7], [z + 1.2, 4, 41.5, 28.7]])
		seam(node, Vector3(-.014, .031, z * .001), Vector3(.014, .031, z * .001), 6)
	w.round_part(node, Vector3(.009, .033, .087), .005, .003, rim)
	w.round_part(node, Vector3(.009, .0345, .087), .0035, .001, iron)
	w.box(node, Vector3(-.006, .034, .087), Vector3(.016, .003, .012), hide)


# Cross-sections follow the finger's curved centreline. Two weights on each
# ring prevent opposite sides of a bent fingertip from stretching apart.
func finger(parent):
	var rows = [
		[-23, -25, .8],
		[-22, -30, 6.],
		[-19, -34, 8.7],
		[-15, -37, 9.6],
		[-9, -39, 10.],
		[-4, -39, 10.5],
		[2, -38, 10.2],
		[9, -35, 10.7],
		[14, -31, 10.65],
		[18, -23, 10.9],
		[21, -14, 11.2],
		[22, -6, 11.3],
		[22, 3, 11.4],
		[21, 15, 10.7],
		[18, 28, 10.5]
	]
	var mesh = SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count = 10 if economy else 14
	for j in rows.size():
		var a = rows[maxi(j - 1, 0)]
		var b = rows[mini(j + 1, rows.size() - 1)]
		var tangent = Vector3(0, b[0] - a[0], b[1] - a[1])
		var axis = tangent.normalized().cross(Vector3.RIGHT)
		var center = Vector3(0, rows[j][0], rows[j][1])
		for i in count:
			var angle = TAU * i / count
			var dir = cos(angle) * Vector3.RIGHT + sin(angle) * axis
			var normal = (
				(dir - tangent.normalized() * (b[2] - a[2]) / tangent.length()).normalized()
			)
			mesh.set_normal(normal)
			mesh.set_uv(Vector2(1. - smoothstep(10., 14., j), 1. - smoothstep(6., 10., j)))
			mesh.add_vertex((center + rows[j][2] * dir) * .001)
			if j > 0:
				var k = (j - 1) * count + i
				var l = (j - 1) * count + (i + 1) % count
				for ix in [k, k + count, l, l, k + count, l + count]:
					mesh.add_index(ix)
	var n = MeshInstance3D.new()
	n.mesh = mesh.commit()
	n.material_override = hide
	n.set_meta("finger", true)
	parent.add_child(n)
