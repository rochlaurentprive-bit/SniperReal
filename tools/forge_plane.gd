extends SceneTree
## Original single-engine liaison aircraft. All dimensions in metres. Nose toward -Z.
var level = 0
var vertices = PackedVector3Array()
var normals = PackedVector3Array()
var paint = PackedColorArray()
var tags = PackedVector2Array()
var indices = PackedInt32Array()
const GREEN = Color("666e56")
const METAL = Color("9c9b8c")
const NIGHT = Color("272a27")
const SKY = Color("283e49")


func point(p, normal, c, id):
	vertices.push_back(p)
	normals.push_back(normal.normalized())
	paint.push_back(c)
	tags.push_back(Vector2(id, 0))


func face(a, b, c):
	if (vertices[b] - vertices[a]).cross(vertices[c] - vertices[a]).dot(normals[a]) > 0:
		indices.append_array(PackedInt32Array([a, c, b]))
	else:
		indices.append_array(PackedInt32Array([a, b, c]))


func join(n):
	var a = vertices.size() - 1
	face(a - n - 2, a - n - 1, a - 1)
	face(a, a - 1, a - n - 1)


# Retain nose, fuselage and airfoil stations at both lower levels. Reduce
# curvature samples before omitting the tiny struts and exhaust stacks.
func loft(stations, color, tag = 0, origin = Vector3.ZERO, n = 32, coarse = []):
	# Longitudinal stations (position, centre height, horizontal and vertical radius).
	n = mini(n, [32, 12, 8][level])
	# Preserve the vertical radius at a distance. Spend the saved rings
	# on an eight-sided cross-section and the two underwing fairings.
	if level == 2:
		var chosen = []
		for i in coarse:
			chosen.append(stations[i])
		stations = chosen
	for i in stations.size():
		var s = stations[i]
		var f = stations[maxi(0, i - 1)]
		var b = stations[mini(i + 1, stations.size() - 1)]
		for j in n + 1:
			var u = TAU * j / n
			var ca = cos(u)
			var sa = sin(u)
			var p = Vector3(s[2] * ca, s[1] + s[3] * sa, s[0])
			var tangent = Vector3((b[2] - f[2]) * ca, b[1] - f[1] + (b[3] - f[3]) * sa, b[0] - f[0])
			var normal = Vector3(-s[2] * sa, s[3] * ca, 0).cross(tangent)
			point(p + origin, normal, color, tag)
			if i and j:
				join(n)


func foil(side, stations, tag):
	var n = [32, 10, 4][level]
	for i in stations.size():
		var s = stations[i]
		for j in n + 1:
			var t = TAU * j / n
			var chord = (1. - cos(t)) * .5
			var x = s[0] * side
			var y = s[1] + s[4] * sin(t) * (1. - .43 * chord)
			var z = s[2] + s[3] * chord
			var normal = Vector3(-side * .058 * absf(sin(t)), -0., -2. * s[4] * cos(t) / s[3])
			normal.y = sin(t)
			var p = Vector3(x, y, z)
			if tag == 2:
				p = Vector3(y, x, z)
				normal = Vector3(normal.y, normal.x, normal.z)
			point(p, normal, GREEN, tag)
			if i and j:
				join(n)


func rod(a, b, r, color, n = 8):
	var axis = (b - a).normalized()
	var left = axis.cross(Vector3.UP if absf(axis.y) < .91 else Vector3.RIGHT).normalized()
	for end in [a, b]:
		for j in n + 1:
			var dir = left.rotated(axis, TAU * j / n)
			point(end + dir * r, dir, color, 3)
			if end == b and j:
				join(n)


func _initialize():
	for index in 3:
		level = index
		vertices.clear()
		normals.clear()
		paint.clear()
		tags.clear()
		indices.clear()
		var result = bake(["liaison", "liaison_mid", "liaison_far"][index])
		if result != OK:
			quit(1)
			return
	quit()


func bake(label):
	loft(
		[
			[-4.28, 0, .41, .41],
			[-4.16, 0, .5, .49],
			[-3.92, -.02, .57, .58],
			[-3.46, -.04, .61, .66],
			[-2.23, -.07, .65, .78],
			[-1.53, -.06, .68, .84],
			[-.64, -.04, .7, .86],
			[.35, 0, .67, .85],
			[1.3, .04, .59, .77],
			[2.5, .11, .44, .6],
			[3.5, .18, .305, .42],
			[4.68, .25, .155, .236],
			[5.21, .28, .04, .08],
			[5.26, .28, .002, .002]
		],
		GREEN,
		0,
		Vector3.ZERO,
		32,
		[0, 2, 4, 6, 8, 10, 11, 13]
	)
	loft(
		[
			[-4.92, 0, .005, .005],
			[-4.86, 0, .146, .146],
			[-4.7, 0, .29, .29],
			[-4.48, 0, .392, .392],
			[-4.31, 0, .419, .419],
			[-4.27, 0, .415, .415]
		],
		Color("bd5236"),
		3,
		Vector3.ZERO,
		32,
		[0, 2, 4, 5]
	)
	loft(
		[
			[-1.5, .65, .06, .08],
			[-1.29, .65, .35, .28],
			[-.92, .66, .458, .57],
			[-.62, .65, .481, .666],
			[.06, .65, .47, .67],
			[.57, .65, .42, .55],
			[1.28, .6, .29, .31],
			[1.64, .56, .13, .12]
		],
		SKY,
		4,
		Vector3.ZERO,
		32,
		[0, 2, 4, 6, 7]
	)
	for data in (
		[]
		if level > 0
		else [
			[-1.28, .36, .292],
			[-.87, .475, .615],
			[.23, .47, .664],
			[.61, .423, .55],
			[1.29, .293, .309]
		]
	):
		var last = Vector3(data[1], .65, data[0])
		for j in range(1, 17):
			var angle = PI * j / 16
			var p = Vector3(data[1] * cos(angle), .65 + data[2] * sin(angle), data[0])
			rod(last, p, .028, GREEN)
			last = p
	if level == 0:
		rod(Vector3(0, 1.256, -.92), Vector3(0, 1.34, -.6), .029, GREEN)
		rod(Vector3(0, 1.34, -.6), Vector3(0, 1.34, .11), .028, GREEN)
		rod(Vector3(0, .74, 1.54), Vector3(0, 1.61, 1.74), .035, NIGHT)
		rod(Vector3(0, 1.6, 1.74), Vector3(0, 1.86, 4.65), .008, NIGHT, 4)
	for side in [-1., 1.]:
		foil(
			side,
			[
				[0., -.4, -2.38, 3.38, .248],
				[.85, -.4, -2.38, 3.31, .26],
				[1.36, -.35, -2.24, 3.07, .232],
				[2.8, -.22, -2., 2.53, .17],
				[4.1, -.103, -1.78, 2.09, .128],
				[5.22, .01, -1.56, 1.59, .105],
				[5.63, .045, -1.44, 1.28, .087],
				[6., .07, -1.23, .83, .061],
				[6.14, .08, -1.04, .49, .046],
				[6.19, .08, -.87, .14, .018],
				[6.2, .08, -.82, .01, .004]
			],
			1
		)
		foil(
			side,
			[
				[0., .29, 3.18, 1.82, .13],
				[.46, .32, 3.32, 1.64, .097],
				[1.75, .39, 3.87, 1.04, .068],
				[2.08, .41, 4.12, .71, .047],
				[2.21, .41, 4.35, .34, .036],
				[2.24, .4, 4.48, .03, .005]
			],
			5
		)
		for k in 6 if level == 0 else 0:
			var a = Vector3((.56 + k * .012) * side, .12, -3.72 + .19 * k)
			rod(a, a + Vector3(side * .097, .058, .178), .073, Color("55443a"))
			rod(
				a + Vector3(side * .097, .058, .178),
				a + Vector3(side * .1, .058, .193),
				.067,
				NIGHT
			)
		loft(
			[
				[-1.9, 0, .12, .14],
				[-1.79, 0, .36, .23],
				[-1.42, 0, .4, .26],
				[-.42, .083, .31, .16],
				[.06, .13, .09, .07]
			],
			METAL,
			3,
			Vector3(side * 1.95, -.466, 0),
			6 if level == 2 else 12,
			[0, 2, 3, 4]
		)
		if level == 0:
			rod(Vector3(side * 5.49, .054, -1.31), Vector3(side * 5.49, .054, -2.2), .021, METAL)
			rod(Vector3(.46 * side, .725, -.79), Vector3(.4 * side, .756, .68), .032, GREEN)
	foil(
		1.,
		[
			[.22, 0, 3.1, 2.13, .134],
			[.55, 0, 3.51, 1.69, .126],
			[1.2, 0, 3.91, 1.26, .099],
			[1.72, 0, 4.25, .88, .074],
			[1.93, 0, 4.47, .53, .051],
			[1.97, 0, 4.59, .25, .033],
			[1.98, 0, 4.65, .035, .008]
		],
		2
	)
	var data = []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_NORMAL] = normals
	data[Mesh.ARRAY_COLOR] = paint
	data[Mesh.ARRAY_TEX_UV2] = tags
	data[Mesh.ARRAY_INDEX] = indices
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	print("AIRFRAME ", vertices.size(), " vertices, ", indices.size() / 3, " triangles")
	return ResourceSaver.save(mesh, "res://art/%s.res" % label, ResourceSaver.FLAG_COMPRESS)
