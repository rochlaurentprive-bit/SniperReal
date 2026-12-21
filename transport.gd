extends RefCounted
## Static vehicles share their geometry, regional material and shot query.
const CLOSE = preload("res://art/lorry_near.res")
const MIDDLE = preload("res://art/lorry_middle.res")
const DISTANT = preload("res://art/lorry_far.res")
const AXLES = [-2.38, -1.155, 2.1]
var economy = false
var vehicles = []
var paint = []
var collider: TriangleMesh
var panes = {}
var finishes = PackedByteArray()


func prepare(world):
	var region = world.zone
	for level in 2:
		var shader = CLOSE.surface_get_material(0).duplicate()
		shader.set_shader_parameter("simple", level == 1)
		shader.set_shader_parameter("sky_map", world.sky.sky_material.panorama)
		shader.set_shader_parameter("sky_angle", world.atmosphere.sky_rotation.y)
		shader.set_shader_parameter(
			"paint",
			[
				Vector3(.86, .93, .79),
				Vector3(1.34, 1.14, .87),
				Vector3(.76, .84, .81),
				Vector3(.95, 1.01, 1.04),
				Vector3(.94, .9, .83)
			][region]
		)
		shader.set_shader_parameter(
			"dust",
			[
				Vector3(.41, .332, .24),
				Vector3(.67, .535, .36),
				Vector3(.32, .275, .21),
				Vector3(.57, .582, .60),
				Vector3(.4, .343, .28)
			][region]
		)
		shader.set_shader_parameter("snow", 1. if region == 3 else 0.)
		shader.set_shader_parameter("rain", [.33, 0., .68, .21, .87][region])
		paint.append(shader)


func ground(world, p):
	var face = world.contact_plane(p)
	return p.y - face.distance_to(p) / face.normal.y


func place(world, p):
	if paint.is_empty():
		prepare(world)
	# Fit pitch and roll to the outer wheel contact points, not the
	# analytical height at the centre. The axles remain rigid.
	var rise = 0.
	var pitch = 0.
	var roll = 0.
	for side in [-1, 1]:
		for z in [AXLES[0], AXLES[2]]:
			var h = ground(world, p + Vector3(side * .992, 0., z))
			roll += side * h
			pitch += signf(z) * h
			rise += h
	roll /= 4. * .992
	pitch /= 2. * (AXLES[2] - AXLES[0])
	var forward = Vector3(0., pitch, 1.).normalized()
	var up = Vector3(-roll, 1., -pitch).normalized()
	var rotation = Basis(up.cross(forward), up, forward)
	p.y = rise * .25 + pitch * .14
	var node = MeshInstance3D.new()
	node.mesh = DISTANT
	node.material_override = paint[1]
	node.transform = Transform3D(rotation, p)
	# Keep the same silhouette in shadow cascades when a player zooms.
	# Only the forward pass needs to resolve wheel treads and fine trim.
	var caster = MeshInstance3D.new()
	caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	caster.mesh = DISTANT
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(caster)
	world.add_child(node)
	vehicles.append(node)
	for side in [-1, 1]:
		for z in AXLES:
			world.shade_patch(node.transform * Vector3(side * .992, 0, z), .32, .48, .55, .82)


func detail(frame, scale_, aspect):
	for truck in vehicles:
		var view = frame * (truck.position + truck.basis.y * 1.45)
		var depth = -view.z * scale_
		var visible = (
			view.z < 4. and absf(view.x) < depth * aspect + 4. and absf(view.y) < depth + 4.
		)
		var close = (5. if economy else 9.) + (1.5 if truck.mesh == CLOSE else 0.)
		var medium = (14. if economy else 18.) + (2. if truck.mesh != DISTANT else 0.)
		var model = DISTANT
		if visible and depth < medium:
			model = CLOSE if depth < close else MIDDLE
		if truck.mesh != model:
			truck.mesh = model
			truck.material_override = paint[0 if model == CLOSE else 1]


func build_query():
	var arrays = CLOSE.surface_get_arrays(0)
	var tags = arrays[Mesh.ARRAY_TEX_UV2]
	var indices = arrays[Mesh.ARRAY_INDEX]
	for i in range(0, indices.size(), 3):
		var finish = roundi(tags[indices[i]].x)
		finishes.append(finish)
		if finish == 3:
			# face() triangulates every window quad as two triangles
			# starting at the same vertex. Keep the entire physical pane.
			var first = i - 3 if i > 0 and indices[i - 3] == indices[i] else i
			var pane = PackedVector3Array()
			for j in range(first, first + 6):
				pane.append(arrays[Mesh.ARRAY_VERTEX][indices[j]])
			panes[i / 3] = pane
	collider = TriangleMesh.new()
	collider.create_from_faces(CLOSE.get_faces())


func trace(world, origin, end):
	var result = {}
	for truck in vehicles:
		var inv = truck.transform.affine_inverse()
		var a = inv * origin
		var b = inv * end
		if CLOSE.get_aabb().intersects_segment(a, b) == null:
			continue
		if not collider:
			build_query()
		var hit = collider.intersect_segment(a, b)
		if hit.is_empty():
			continue
		end = truck.transform * hit.position
		var normal = truck.basis * hit.normal
		var kind = world.impacts.WOOD if finishes[hit.face_index] == 7 else world.impacts.STEEL
		if world.zone == 3 and normal.y > .82 and hit.position.y > 1.28:
			kind = world.impacts.SNOW
		result = {"point": end, "normal": normal, "kind": kind}
		if panes.has(hit.face_index):
			result.kind = world.impacts.GLASS
			result.pane = truck.transform * panes[hit.face_index]
	return result
