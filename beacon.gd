extends RefCounted
## A short, optional insert before the aerial shot. Never touch gameplay bones
## or advance AI while the report is open. The double shares the courier mesh.
const STRIKE = .7083333333333334
const STEP = .055
var original
var actor
var handle
var light
var plume
var hiss
var trail = PackedVector3Array()
var previous = -1.
var tip = Vector3.ZERO
var side = 1.
var yaw = 0.
var radius = 1.
var established = false
var fired = false
var reduced = false


func begin(g, site):
	original = g.courier.body
	var heading = site - original.position
	yaw = atan2(heading.x, heading.z)
	reduced = g.economy
	# Test the entire dolly in descending order of preference. Leave the
	# original flypast alone when no ground shot fits this extraction.
	for scale_ in [1., .72]:
		radius = scale_
		for turn in [0., -.62, .62, -1.26, 1.26, PI]:
			for sign_ in [1., -1.]:
				side = sign_
				var facing = Basis(Vector3.UP, yaw + turn)
				var placement = Transform3D(facing, original.position)
				if not clear(g, placement):
					continue
				actor = preload("res://sentry.gd").new()
				actor.unarmed = true
				g.world.add_child(actor)
				actor.transform = placement
				g.model.actors.soldier(actor, false, g.courier.MESHES)
				original.hide()
				build(g)
				established = true
				return true
	return false


func dolly(u):
	var angle = side * lerpf(.58, -.08, u)
	var depth = radius * lerpf(3.48, 2.64, u)
	return Vector3(sin(angle) * depth, lerpf(1.28, 1.02, u), -cos(angle) * depth)


func clear(g, placement):
	for frame in 9:
		var eye = placement * dolly(frame / 8.)
		if eye.y < g.world.height(eye.x, eye.z) + .42:
			return false
		for box in g.world.blocks:
			if box.grow(.21).has_point(eye):
				return false
		for target in [Vector3(0, 1.42, 0), Vector3(.52, 2.14, .08), Vector3(.53, 1.22, .18)]:
			if not g.clear_path(eye, placement * target):
				return false
	return true


func build(g):
	handle = Node3D.new()
	actor.add_child(handle)
	var grip = g.world.mat("312820")
	var paint = g.world.mat("a8361e")
	var tin = g.world.mat("9c917b", "metal_plate", .18, .72)
	for part in [
		[-.028, .029, .193, grip],
		[.127, .035, .152, paint],
		[.053, .038, .024, tin],
		[.197, .037, .023, tin],
		[.14, .036, .038, g.world.mat("e2cda2")]
	]:
		g.world.round_part(handle, Vector3.UP * part[0], part[1], part[2], part[3])
	light = OmniLight3D.new()
	light.light_color = Color("ff5a1e")
	light.omni_range = 3.5
	light.light_energy = 0.
	light.shadow_enabled = false
	handle.add_child(light)
	light.position.y = .26
	var coords = PackedVector3Array()
	var uvs = PackedVector2Array()
	var indices = PackedInt32Array()
	for i in 74:
		if reduced and ((i < 24 and i % 2 > 0) or (i >= 24 and i < 72 and i % 3 > 0)):
			continue
		var k = coords.size()
		for corner in [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN]:
			coords.append(Vector3(corner.x - .5, .5 - corner.y, i))
			uvs.append(corner)
		indices.append_array([k, k + 1, k + 2, k, k + 2, k + 3])
	var data = []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = coords
	data[Mesh.ARRAY_TEX_UV] = uvs
	data[Mesh.ARRAY_INDEX] = indices
	plume = MeshInstance3D.new()
	plume.mesh = ArrayMesh.new()
	plume.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	plume.material_override = ShaderMaterial.new()
	plume.material_override.shader = preload("res://beacon.gdshader")
	plume.material_override.set_shader_parameter("field", preload("res://art/weapon/patina.res"))
	plume.material_override.set_shader_parameter(
		"wind", actor.basis.x * (1.41 + .14 * g.zone) + actor.basis.z * .26
	)
	plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plume.custom_aabb = AABB(Vector3(-4, -2, -4), Vector3(8, 7, 8))
	handle.add_child(plume)
	plume.position.y = .234
	trail.resize(24)


func sample(g, t):
	var u = smoothstep(0., g.ending.CUT, t)
	var lift = smoothstep(.26, 1.28, t)
	actor.signal_arm = lift
	actor.beacon_pose = t
	actor.animate(0., t + .52, 0., false, 0.)
	var hand = actor.get_bone_pose(9) * Vector3(0, -.314, 0)
	handle.transform = Transform3D(
		Basis(Vector3.BACK, -.29 + .16 * lift + .025 * sin(7. * t)), hand
	)
	var last = tip
	tip = plume.global_position
	# Time-based history keeps smoke detached from the lifting arm.
	if previous < 0. or t < previous or t - previous > .25:
		trail.fill(tip)
	else:
		for i in range(23, 0, -1):
			var f = (t - previous) / STEP
			var j = maxf(0., i - f)
			if j == 0. and f > 0.:
				trail[i] = last.lerp(tip, 1. - i / f)
			else:
				trail[i] = trail[floori(j)].lerp(trail[ceili(j)], fmod(j, 1.))
	trail[0] = tip
	previous = t
	g.cam.position = actor.transform * dolly(u)
	g.cam.look_at(actor.transform * Vector3(.19, 1.18 + .655 * lift, .08))
	g.cam.fov = rad_to_deg(2. * atan(tan(deg_to_rad(18.9 + 1.55 * u)) / radius))
	plume.visible = t >= STRIKE
	if plume.visible:
		var age = t - STRIKE
		if not fired:
			fired = true
			hiss = g.sound("beacon", -5., tip)
			if hiss:
				hiss.unit_size = 3.
				hiss.max_distance = 24.
		if is_instance_valid(hiss):
			hiss.position = tip
			hiss.volume_db = -5. - 32. * smoothstep(g.ending.CUT - .25, g.ending.CUT, t)
		light.light_energy = (
			2.55 + .32 * sin(age * 77.) + .24 * cos(age * 43.) + 2.8 * exp(-age * 14.)
		)
		plume.material_override.set_shader_parameter("trail", trail)
		plume.material_override.set_shader_parameter("seconds", age)
	else:
		light.light_energy = 0.


func close():
	if is_instance_valid(hiss):
		hiss.stop()
		hiss.queue_free()
		hiss = null
	if is_instance_valid(original):
		original.show()
	if is_instance_valid(actor):
		actor.free()
	established = false
