extends RefCounted
## Clip static colour-only batches by conservative sub-volumes. The shadow
## groups, collision boxes and impact query keep the complete world.
var batches = []
var updates = 0
var bytes_sent = 0
var simple = false
const STEP = .42
const TURN = .014
var last_pose = Transform3D.IDENTITY
var selections = 0
var last_scale = -1.
var last_aspect = -1.


class Cell:
	var full = PackedFloat32Array()
	var light = PackedFloat32Array()
	var box = AABB()
	var center: Vector3
	var radius: float

	func append(t: Transform3D, grass: bool, keep: bool):
		var b = t.basis
		var p = t.origin
		var bounds = t * AABB(-Vector3.ONE * .5, Vector3.ONE)
		if grass:
			# Include the entire swept quad, even edge-on and at peak wind.
			var r = b.x.length() * .5 + b.y.length() * .25
			var half = Vector3(r, b.y.length() * .5, r)
			bounds = AABB(p - half, half * 2.)
		box = bounds if full.is_empty() else box.merge(bounds)
		# MultiMesh packs the three rows of a 3x4 transform consecutively.
		var data = PackedFloat32Array(
			[b.x.x, b.y.x, b.z.x, p.x, b.x.y, b.y.y, b.z.y, p.y, b.x.z, b.y.z, b.z.z, p.z]
		)
		full.append_array(data)
		if keep:
			light.append_array(data)

	func finish():
		center = box.get_center()
		radius = box.size.length() * .5 + .35


class Batch:
	var mesh: MultiMesh
	var cells: Array[Cell] = []
	var mask = -1
	var grass = false

	func refresh(bits: int, eco: bool) -> int:
		if bits == mask:
			return 0
		mask = bits
		var stream = PackedFloat32Array()
		for i in cells.size():
			if bits & (1 << i):
				stream.append_array(cells[i].light if grass and eco else cells[i].full)
		var count = stream.size() / 12
		if count:
			stream.resize(mesh.instance_count * 12)
			mesh.buffer = stream
		mesh.visible_instance_count = count
		return stream.size() * 4


func add(node, transforms, grass):
	if transforms.size() < 12:
		return
	var bins = {}
	var pitch = 22. if grass else 29.
	var keep = int(transforms.size() * .58)
	for i in transforms.size():
		var t = transforms[i]
		var key = Vector2i(roundi(t.origin.x / pitch), roundi(t.origin.z / pitch))
		if not bins.has(key):
			bins[key] = Cell.new()
		bins[key].append(t, grass, grass and i < keep)
	# Reserve the sign bit for the invalid state.
	if bins.size() < 2 or bins.size() > 63:
		return
	var batch = Batch.new()
	batch.mesh = node.multimesh
	batch.grass = grass
	for cell in bins.values():
		cell.finish()
		batch.cells.append(cell)
	batches.append(batch)


func quality(eco):
	simple = eco
	last_scale = -1.
	for batch in batches:
		if batch.grass:
			batch.mask = -1


func detail(frame: Transform3D, scale_: float, aspect: float):
	var pose = frame.affine_inverse()
	if (
		last_scale == scale_
		and last_aspect == aspect
		and last_pose.origin.distance_squared_to(pose.origin) < STEP * STEP
	):
		if (
			last_pose.basis.get_rotation_quaternion().angle_to(pose.basis.get_rotation_quaternion())
			< TURN
		):
			return
	last_pose = pose
	selections += 1
	last_scale = scale_
	last_aspect = aspect
	var x = scale_ * aspect
	var nx = sqrt(1. + x * x)
	var ny = sqrt(1. + scale_ * scale_)
	for batch: Batch in batches:
		var mask = 0
		for i in batch.cells.size():
			var cell = batch.cells[i]
			var p = frame * cell.center
			# Each unit frustum normal moves by at most TURN radians
			# before the next selection. Cover translation and that arc.
			var r = cell.radius + STEP + p.length() * (TURN + .0005)
			if p.z <= r and absf(p.x) + p.z * x <= nx * r and absf(p.y) + p.z * scale_ <= ny * r:
				mask |= 1 << i
		if mask != batch.mask:
			updates += 1
			bytes_sent += batch.refresh(mask, simple)
