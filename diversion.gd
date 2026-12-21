extends RefCounted
## One precomputed flight serves both the dotted preview and the moving stone.
## Only the first physical contact sends a noise into the patrol simulation.
const STEP = 1. / 30.
const RADIUS = .038
const GRAVITY = Vector3(0., -9.81, 0.)
const KEYBOARD = -2
const GAMEPAD = -3
var owner = -1
var stock = 3
var curve = PackedVector3Array()
var length_s = 0.
var age = -1.
var ripple = 0.
var wall = false
var heard = 0
var stone
var origin
var velocity
var previous_angle = Vector2.ZERO
var previous_pos = Vector3.ZERO
var previous_crouch = false
var tilt = 0.
const SWING = .16


func setup(g):
	stone = MeshInstance3D.new()
	var mesh = SphereMesh.new()
	mesh.radial_segments = 15
	mesh.rings = 8
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color("998f80")
	mat.albedo_texture = preload("res://art/brown_mud_rocks_01.jpg")
	mat.emission_enabled = true
	mat.emission_texture = mat.albedo_texture
	mat.emission = Color("383732")
	mat.uv1_scale = Vector3(.24, .24, .24)
	mat.uv1_offset = Vector3(.53, .41, .0)
	mat.roughness = .95
	mesh.material = mat
	var surface = mesh.surface_get_arrays(0)
	var vertices = surface[Mesh.ARRAY_VERTEX]
	for i in vertices.size():
		var v = vertices[i]
		v *= 1. + .083 * sin(v.x * 9. + v.z * 6.) + .037 * sin(v.z * 16. - v.y * 7.)
		vertices[i] = Vector3(v.x, v.y, v.z + .11 * v.y)
	surface[Mesh.ARRAY_VERTEX] = vertices
	var rock = ArrayMesh.new()
	rock.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface)
	stone.mesh = rock
	stone.material_override = mat
	stone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stone.scale = Vector3(.068, .057, .064)
	g.add_child(stone)
	reset()


func reset():
	stock = 3
	age = -1.
	ripple = 0.
	heard = 0
	tilt = 0.
	owner = -1
	curve.clear()
	stone.hide()


func begin(g, id):
	if g.state != "play" or owner != -1 or g.scope or g.ads > .1 or age >= 0.:
		return
	if g.cool > 0. or g.reload_time > 0. or g.reload_pending:
		return
	if stock <= 0:
		g.msg("Plus de galets")
		return
	ripple = 0.
	owner = id
	predict(g)


func release(g, id, canceled = false):
	if owner == -1 or owner != id:
		return
	owner = -1
	stone.hide()
	if canceled or g.state != "play" or g.scope or g.cool > 0. or g.reload_time > 0.:
		return
	predict(g)
	stock -= 1
	age = 0.
	heard = 0
	stone.position = origin
	stone.show()
	g.sound("swing", -11.)


func at(t):
	return origin + velocity * t + .5 * GRAVITY * t * t


func predict(g):
	# The world collision boxes are static for a deployment. Holding a
	# stationary preview costs no further terrain or obstacle probes.
	var aim = Vector2(g.yaw, g.pitch)
	if (
		not curve.is_empty()
		and previous_pos == g.pos
		and previous_angle == aim
		and previous_crouch == g.crouch
	):
		return
	previous_pos = g.pos
	previous_angle = aim
	previous_crouch = g.crouch
	# Exclude all blocks outside the horizontal extent of this throw once.
	var forward = Vector3.FORWARD.rotated(Vector3.UP, g.yaw)
	var angle = clampf(.32 + .9 * g.pitch, -.6, .76)
	origin = g.pos + Vector3.UP * (1.02 if g.crouch else 1.54)
	origin += Vector3(.17, 0., -.19).rotated(Vector3.UP, g.yaw)
	velocity = (forward * cos(angle) + Vector3.UP * sin(angle)) * 14.2
	var bounds = AABB(origin, Vector3.ZERO).expand(origin + forward * 43.)
	bounds.position.y -= 36.
	bounds.size.y = 48.
	var nearby = []
	bounds = bounds.grow(.1)
	for box in g.world.blocks:
		if bounds.intersects(box):
			nearby.append(box.grow(RADIUS))
	curve.clear()
	curve.append(origin)
	wall = false
	for n in range(1, 91):
		var a = curve[-1]
		var b = at(n * STEP)
		var end = b
		for box in nearby:
			var hit = box.intersects_segment(a, end)
			if hit != null:
				end = hit
				wall = true
		var ground = end.y <= g.world.height(end.x, end.z) + RADIUS
		if ground:
			wall = false
			var lo = a
			for j in 8:
				var mid = (lo + end) * .5
				if mid.y > g.world.height(mid.x, mid.z) + RADIUS:
					lo = mid
				else:
					end = mid
		curve.append(end)
		if wall or ground:
			length_s = (n - 1 + a.distance_to(end) / maxf(.00001, a.distance_to(b))) * STEP
			return
	length_s = 90. * STEP


func busy():
	return owner != -1 or (age >= 0. and age < SWING + .18)


func cancel():
	owner = -1
	if age < 0. and stone:
		stone.hide()


func hand(g):
	var gun = g.gun
	var reach = smoothstep(0., 1., tilt)
	var launch = smoothstep(0., SWING, age)
	var finger = smoothstep(SWING * .67, SWING + .055, age)
	var shift = sin(g.clock * 2.4) * .003
	var grasp = Vector3(.078, -.080 + shift, -.396)
	var release_point = Vector3(.17, -.06, -.22)
	if age >= 0.:
		release_point = g.cam.to_local(origin).limit_length(.44)
	var palm = grasp.lerp(release_point, launch)
	palm += Vector3(.039, .062, .031) * sin(launch * PI)
	palm += Vector3(-.015, -.027, -.166) * finger
	var wrist = Basis.from_euler(
		Vector3(.33 - .66 * finger, .83 - .67 * launch, -1.46 + 1.04 * finger)
	)
	var hold = Vector3(-.004, -.020, -.011)
	var local = gun.transform.affine_inverse() * Transform3D(wrist, palm - wrist * hold)
	gun.glove.transform = gun.glove.transform.interpolate_with(local, reach)
	gun.sleeve.position = gun.glove.position + gun.glove.basis * Vector3(0, .003, .103)
	var flex = Vector4(.21 + .65 * finger, .12 * (1. - finger), .25 + .54 * finger, 0.)
	gun.paint.set_shader_parameter("flex", gun.gesture.lerp(flex, reach))
	if age < SWING:
		stone.show()
		stone.global_position = gun.glove.global_transform * hold
		stone.global_rotation = gun.glove.global_rotation


func tick(g, dt):
	ripple = maxf(0., ripple - dt)
	if g.scope or g.cool > 0. or g.reload_time > 0.:
		cancel()
	if owner != -1:
		predict(g)
	if age >= 0.:
		age += dt
	var lower = owner != -1 or (age >= 0. and age < SWING + .12)
	tilt = move_toward(tilt, 1. if lower else 0., dt * 5.)
	g.gun.position += Vector3(-.163, -.086, -.052) * tilt
	g.gun.rotation.x -= .22 * tilt
	if tilt > 0. and (owner != -1 or age >= 0.) and g.cool <= 0. and g.reload_time <= 0.:
		hand(g)
	var flight = age - SWING
	if flight < 0.:
		return
	stone.rotation = Vector3(16., 5., 9.) * flight
	if flight < length_s:
		stone.position = at(flight)
		return
	age = -1.
	stone.hide()
	var point = curve[-1]
	var clip = "clack" if wall else "gravel"
	var voice = g.sound(clip, -6., point + Vector3.UP * .07)
	if voice:
		voice.pitch_scale = 1. + .04 * (stock - 1)
	heard = g.patrol.divert(g, point, 21. if wall else 17.)
	ripple = .86


func draw(h):
	var g = h.g
	if curve.is_empty() or g.ads >= .74:
		return
	var preview = owner != -1
	var point = curve[-1]
	var ink = h.GOLD if wall else h.WHITE
	if preview:
		var last = Vector2(-100., -100.)
		for j in range(1, curve.size() - 1):
			if not g.cam.is_position_behind(curve[j]):
				var dot_ = g.cam.unproject_position(curve[j])
				if last.distance_to(dot_) < 13.:
					continue
				last = dot_
				h.draw_circle(dot_, 3.2, Color("06121bc9"))
				h.draw_circle(dot_, 2., ink)
		var y = 97 if g.patrol.status == g.patrol.ROUTINE else 148
		h.draw_rect(Rect2(h.c.x - 194, y - 24, 388, 34), h.PANEL)
		h.label(
			(
				"GALET ×%d    •    %d m    /    Relâcher pour lancer"
				% [stock, roundi(point.distance_to(g.pos))]
			),
			h.c.x,
			y,
			19,
			h.GOLD,
			1
		)
	if not preview and ripple <= 0.:
		return
	if g.cam.is_position_behind(point):
		return
	var p = g.cam.unproject_position(point)
	if preview:
		h.ring(p, 12., Color("101920af"), 5.)
		h.ring(p, 12., ink, 2.)
		h.draw_circle(p, 3., ink)
	else:
		var t = 1. - ripple / .86
		for i in 2:
			var f = (t - .2 * i) / .8
			if f > 0. and f < 1.:
				h.ring(p, 7. + f * 31., Color(h.GOLD, 1. - f), 2.)
