extends RefCounted
## Generate one indexed surface for all four elevations. UV is measured in
## metres from the centre of each opening. UV2 carries finish and exposure.
const WOOD = 0
const IRON = 1
const MASONRY = 2
const GLASS = 3
const SHUTTER = 4
const FRAME = 5
const PANEL = 6
const SHADE = 7
const GABLE = 8
var verts = PackedVector3Array()
var norms = PackedVector3Array()
var tags = PackedVector2Array()
var uv = PackedVector2Array()
var indices = PackedInt32Array()
var origin: Vector3
var right: Vector3
var out: Vector3
var room = 0
var opening = 0
var low: bool
var region: int


func quad(c: Vector3, dx: Vector3, dy: Vector3, kind: int, energy: float):
	var n = dx.cross(dy).normalized()
	var start = verts.size()
	for q in [c - dx - dy, c - dx + dy, c + dx + dy, c + dx - dy]:
		verts.append(origin + q)
		norms.append(n)
		uv.append(Vector2(q.dot(right), q.y))
		tags.append(Vector2(kind + 16 * opening, energy))
	for i in [0, 1, 2, 0, 2, 3]:
		indices.append(start + i)


# Flush backs always meet a supporting surface. Omit them and reduce
# relief details to a single face on the long-distance mesh.
func trim(x, y, z, w, h, d, kind, energy = 1.):
	var c = right * x + Vector3.UP * y + out * z
	var a = right * w * .5
	var b = Vector3.UP * h * .5
	var t = out * d * .5
	quad(c + t, a, b, kind, energy)
	if low or d == 0.:
		return
	quad(c + a, -t, b, kind, energy * .69)
	quad(c - a, t, b, kind, energy * .73)
	quad(c + b, a, -t, kind, energy)
	quad(c - b, a, t, kind, energy * .42)


func window():
	trim(0., 0., .012, 1.28, 1.74, 0., SHADE)
	trim(0., -.832, .145, 1.51, .156, .29, MASONRY)
	trim(0., .861, .105, 1.46, .18, .21, MASONRY, .93)
	for j in [-1, 1]:
		trim(j * .545, 0., .085, .09, 1.54, .17, FRAME, .85)
		trim(j * .857, 0., .101, .485, 1.61, .119, SHUTTER)
		if low:
			continue
		trim(j * .613, 0., .066, .055, 1.56, .13, WOOD, .66)
		for edge in [-1, 1]:
			trim(j * .857 + .206 * edge, 0., .172, .069, 1.59, .024, SHUTTER, 1.18)
		for y in [-.71, 0., .71]:
			trim(j * .857, y, .174, .371, .076, .027, SHUTTER, 1.16)
		for y in [-.54, .54]:
			trim(j * .785, y, .198, .317, .045, .024, IRON)
			trim(j * .628, y, .205, .037, .109, .044, IRON, 1.3)
			trim(j * .906, y, .219, .018, .018, .019, IRON, 1.6)
	for y in [-.748, .748]:
		trim(0., y, .109, 1.018, .06, .114, FRAME, .81)
	trim(0., 0., .138, .05, 1.49, .066, FRAME)
	for y in [-.24, .24]:
		trim(0., y, .117, 1., .033, .051, FRAME, .85)
	# Six independent impact quads. All share one continuous room.
	if low:
		trim(0., 0., .062, 1., 1.44, 0., GLASS)
	else:
		for j in [-1, 1]:
			for k in [-1, 0, 1]:
				trim(j * .25, k * .48, .062, .5, .48, 0., GLASS)
		trim(0., .979, .102, 1.54, .06, .235, MASONRY)
		trim(0., .874, .22, .207, .27, .048, MASONRY, 1.14)
		trim(0., -.733, .11, 1.09, .036, .166, WOOD)


func door():
	trim(0., 0., .025, 1.56, 2.22, .05, SHADE)
	for j in [-1, 1]:
		trim(j * .778, 0., .11, .162, 2.25, .22, MASONRY)
		trim(j * .655, 0., .123, .087, 2.13, .128, WOOD, .71)
	trim(0., 1.172, .142, 1.86, .229, .284, MASONRY)
	trim(0., 0., .069, 1.25, 2.12, .064, PANEL)
	if low:
		return
	trim(0., 1.312, .175, 1.96, .06, .35, MASONRY, 1.12)
	for y in [-.85, .026, .807]:
		trim(0., y, .124, 1.22, .1, .046, WOOD)
		trim(-.406, y, .161, .412, .061, .03, IRON)
	for j in [-1, 1]:
		trim(.557 * j, 0., .124, .087, 2.123, .046, WOOD)
		for k in 4:
			trim(j * .779, .83 - .55 * k, .222, .17, .532, .033, MASONRY, 1.07 - .1 * (k % 2))
	trim(.438, -.065, .154, .074, .211, .026, IRON)
	trim(.376, -.026, .201, .172, .035, .072, IRON, 1.54)


func apex(h):
	var slope = .22 if region == 1 else .51
	var peak = .75 if region == 1 else 1.89
	var start = verts.size()
	for q in [-right * 3.5, Vector3.UP * peak, right * 3.5]:
		verts.append(origin + q + Vector3.UP * h)
		uv.append(Vector2(q.dot(right), q.y))
		norms.append(out)
		tags.append(Vector2(GABLE, .84))
	for i in 3:
		indices.append(start + i)
	for j in [-1, 1]:
		var axis = right * cos(slope) - Vector3.UP * j * sin(slope)
		quad(
			right * j * 1.96 + Vector3.UP * (h + peak * .48) + out * .449,
			axis * 2.31,
			out.cross(axis) * .104,
			WOOD,
			.79
		)
	if region != 1:
		origin += Vector3.UP * (h + .73)
		trim(0., 0., .054, .74, .68, .108, WOOD)
		trim(0., 0., .117, .58, .54, 0., SHADE)
		if not low:
			for k in 5:
				trim(0., -.21 + k * .105, .14, .575, .049, .059, SHUTTER)


func build(zone, floors, church, distant):
	region = zone
	low = distant
	var h = floors * 3.2
	for face in [Vector3.BACK, Vector3.FORWARD, Vector3.RIGHT, Vector3.LEFT]:
		out = face
		right = Vector3.UP.cross(out)
		var end = out.x != 0.
		var mid = out * (4. if end else 3.5)
		if end:
			origin = mid
			apex(h)
		else:
			origin = mid
			trim(0., h - .167, .404, 8.89, .142, .114, IRON, 1.46)
			if not low:
				trim(3.743, h * .5, .191, .107, h - .12, .113, IRON, 1.46)
				for k in floors:
					trim(3.743, .68 + k * 3.2, .189, .144, .076, .162, IRON)
			if church and face == Vector3.BACK:
				continue
		for f in floors:
			for slot in [-1, 0, 1]:
				if slot == 0 and end:
					continue
				if slot == 0 and f == 0:
					origin = mid + Vector3.UP * 1.32
					door()
				else:
					origin = (
						mid + right * slot * (1.8 if end else 2.52) + Vector3.UP * (1.65 + 3.2 * f)
					)
					opening = room + 1
					window()
					opening = 0
					room += 1
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_INDEX] = indices
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = tags
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
