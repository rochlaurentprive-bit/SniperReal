extends RefCounted
## Distance-adaptive terrain. Keep the same 3 m samples on both sides of every
## tile seam, even when one neighbour uses the compact index buffer.
const N = 41
const LAST = N - 1
const PITCH = 3
const HALF = 60
const FULL = 56.
const FLAT = 103.
var tiles = []
var dense = PackedInt32Array()
var compact = PackedInt32Array()
var samples = PackedInt32Array()
var paint: ShaderMaterial
var last_position = Vector2.INF
var last_gain = -1.


func _init():
	for x in LAST:
		for z in LAST:
			var k = x * N + z
			dense.append_array(PackedInt32Array([k, k + N, k + N + 1, k, k + N + 1, k + 1]))
	# Each interior square uses the same diagonal as the detailed grid.
	# At an outside edge a triangle fan retains every original perimeter sample.
	var indices = {}
	for x in range(0, LAST, 2):
		for z in range(0, LAST, 2):
			var a = x * N + z
			var b = a + 2 * N
			var c = b + 2
			var d = a + 2
			var rim = [a]
			if z == 0:
				rim.append(a + N)
			rim.append(b)
			if x + 2 == LAST:
				rim.append(b + 1)
			rim.append(c)
			if z + 2 == LAST:
				rim.append(d + N)
			rim.append(d)
			if x == 0:
				rim.append(a + 1)
			if rim.size() == 4:
				for k in [a, b, c, a, c, d]:
					index(indices, k)
			else:
				for i in rim.size():
					index(indices, a + N + 1)
					index(indices, rim[i])
					index(indices, rim[(i + 1) % rim.size()])


func index(indices, k):
	if not indices.has(k):
		indices[k] = samples.size()
		samples.append(k)
	compact.append(indices[k])


func geometry(vertices, normals, shift, indices):
	var data = []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_NORMAL] = normals
	data[Mesh.ARRAY_TEX_UV] = shift
	data[Mesh.ARRAY_INDEX] = indices
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	# Bound both endpoints of the morph, including an outer edge whose
	# interpolated height can extend past this mesh's original extrema.
	var box = mesh.get_aabb()
	for i in vertices.size():
		box = box.expand(vertices[i] + Vector3.UP * shift[i].x)
	mesh.custom_aabb = box
	return mesh


func tile(world, x0, z0):
	paint = world.surface
	var vertices = PackedVector3Array()
	var normals = PackedVector3Array()
	var shift = PackedVector2Array()
	for i in N:
		for j in N:
			var p = Vector3(x0 + i * PITCH, 0, z0 + j * PITCH)
			var n = Vector3(
				world.height(p.x - 1, p.z) - world.height(p.x + 1, p.z),
				2,
				world.height(p.x, p.z - 1) - world.height(p.x, p.z + 1)
			)
			vertices.append(world.floor_at(p))
			normals.append(n.normalized())
	# Odd samples lie on a horizontal, vertical or diagonal edge of the
	# coarse grid. Store only the displacement, never move the collision plane.
	for i in N:
		for j in N:
			var k = i * N + j
			var offset = (i % 2) * N + j % 2
			var h = (vertices[k - offset].y + vertices[k + offset].y) * .5
			shift.append(Vector2(h - vertices[k].y, 0.))
	var reduced = PackedVector3Array()
	var normal = PackedVector3Array()
	var delta = PackedVector2Array()
	for k in samples:
		reduced.append(vertices[k])
		normal.append(normals[k])
		delta.append(shift[k])
	var node = MeshInstance3D.new()
	var high = geometry(vertices, normals, shift, dense)
	var low = geometry(reduced, normal, delta, compact)
	node.mesh = high
	node.material_override = paint
	world.add_child(node)
	tiles.append({"node": node, "high": high, "low": low, "center": Vector2(x0 + HALF, z0 + HALF)})


func detail(camera, scale_):
	# Use the main camera for both colour and shadow passes. A narrow lens
	# restores all terrain detail well before the target fills the eyepiece.
	var p = Vector2(camera.global_position.x, camera.global_position.z)
	var gain = clampf(scale_ / tan(deg_to_rad(27.)), .04, 1.)
	if p == last_position and gain == last_gain:
		return
	last_position = p
	last_gain = gain
	paint.set_shader_parameter("observer", p)
	paint.set_shader_parameter("morph", Vector2(FULL, FLAT) / gain)
	for item in tiles:
		var delta = (p - item.center).abs() - Vector2(HALF, HALF)
		var distance_ = delta.max(Vector2.ZERO).length() * gain
		if distance_ >= FLAT + 5. and item.node.mesh == item.high:
			item.node.mesh = item.low
		elif distance_ <= FLAT + 1. and item.node.mesh == item.low:
			item.node.mesh = item.high
