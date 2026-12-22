extends MeshInstance3D
## Left forearm, in the baked support mesh's bind space (armory.support).
## Local +Y is the case normal and +Z runs down the sleeve to the elbow.
const WRIST = Vector3(-.043, -.072, -.431)
const CUFF = Vector3(.54, -.67, .22)
const CENTRE = Vector3(0., .085, .099)
const CANT = .50
const READ = 5.
const RAISE = .54
var timer = 0.
var progress = 0.
var bearing = 0.
var heading = 0.
var distance = 0.
var personal = false
var finish = ShaderMaterial.new()
var bind = Transform3D(Basis.from_euler(CUFF), WRIST)
var grip
var hide_material


func _init(hand, weather):
	grip = hand
	hide_material = hand.material_override.duplicate()
	hand.material_override = hide_material
	hide_material.set_shader_parameter("cuff", bind.basis)
	hide_material.set_shader_parameter("joint", WRIST)
	finish.shader = preload("res://wrist.gdshader")
	finish.set_shader_parameter("card", preload("res://art/post/dial.jpg"))
	finish.set_shader_parameter("grain", preload("res://art/weapon/patina.res"))
	finish.set_shader_parameter("sky_map", weather.panorama)
	finish.set_shader_parameter("alignment", weather.alignment)
	material_override = finish
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	transform = bind
	mesh = build()
	hand.add_child(self)


func reset():
	progress = 0.
	timer = 0.
	grip.transform = Transform3D.IDENTITY
	hide_material.set_shader_parameter("release_left", 0.)
	hide_material.set_shader_parameter("roll_left", 0.)


func toggle():
	timer = READ if timer <= 0. else 0.


func advance(g, dt, speed):
	var urgent = g.cool > 0. or g.reload_time > 0. or g.scope or g.lure.busy()
	if urgent or speed > 5. or g.controls.lean.active():
		timer = 0.
	if timer > 0.:
		timer = maxf(0., timer - dt)
	var duration = RAISE if timer > 0. else (.15 if urgent else .38)
	var previous = progress
	progress = move_toward(progress, float(timer > 0.), dt / duration)
	if previous < .12 and progress >= .12:
		g.sound("manche", -13.)
	elif previous >= .68 and progress < .68 and not urgent:
		g.sound("prise", -13.)
	heading = wrapf(-g.yaw, 0., TAU)
	if progress > 0.:
		personal = g.chart.pins.has(g.mission)
		var goal = Vector2(g.chart.pins[g.mission]) if personal else g.chart.flat(g.target())
		var delta = goal - g.chart.flat(g.pos)
		distance = delta.length()
		bearing = wrapf(atan2(delta.x, -delta.y), 0., TAU) if distance > .01 else heading
	# Same sign convention as the ribbon. No dependence on pitch or camera roll.
	finish.set_shader_parameter("angles", Vector3(heading, bearing - heading, progress))


func pose(gun, clock):
	if progress == 0.:
		if grip.transform != Transform3D.IDENTITY:
			grip.transform = Transform3D.IDENTITY
			hide_material.set_shader_parameter("release_left", 0.)
			hide_material.set_shader_parameter("roll_left", 0.)
		return
	var leave = smoothstep(.0, .29, progress)
	var lift = smoothstep(.12, .96, progress)
	var twist = smoothstep(.21, .92, progress)
	var rest = gun.transform * bind
	# Move the fore-end clear as the glove drops off the stock.
	var lower = smoothstep(.06, .84, progress)
	gun.position += Vector3(.10, -.071, -.033) * lower
	gun.basis = Basis.from_euler(Vector3(-.27, -.17, -.36) * lower) * gun.basis
	var sway = gun.offset * .49 + Vector2(sin(clock * 1.8), cos(clock * 2.2)) * .002
	var tilted = (
		Basis(Vector3.RIGHT, -.23) * Basis(Vector3.BACK, CANT - PI * .5 + .018 * sin(clock * 2.))
	)
	var raised = tilted * Basis(Vector3.RIGHT, PI * .5)
	var face = Vector3(-.012 + sway.x, -.013 + sway.y, -.181)
	var wrist = rest.origin.lerp(face - raised * CENTRE, lift)
	wrist += Vector3(-.152, -.095, .027) * sin(PI * lift)
	wrist += Vector3(-.036, -.084, 0.) * leave * (1. - lift)
	var orient = rest.basis.slerp(raised, twist)
	grip.transform = (
		gun.transform.affine_inverse() * Transform3D(orient, wrist) * bind.affine_inverse()
	)
	hide_material.set_shader_parameter("roll_left", twist)
	hide_material.set_shader_parameter("release_left", leave * (1. - .81 * twist))


# Revolve a sequence of rings. Keep separate normals at each machined edge.
# UV is the centred dial coordinate or the unwrapped strap, UV2 the finish.
func point(s, ring, angle, norm, id, strap):
	var radial = Vector3(cos(angle), sin(angle), 0.)
	var uv = Vector2(angle, ring.y)
	var p = radial * ring.x + Vector3.BACK * ring.y
	var n = radial * norm.x + Vector3.BACK * norm.y
	if not strap:
		var right = Vector3(sin(CANT), 0, -cos(CANT))
		var up = Vector3(-cos(CANT), 0, -sin(CANT))
		var frame = Basis(right, up, Vector3.UP)
		uv = Vector2(p.x, -p.y) / 27.
		p = frame * p + Vector3(0, 0, 99)
		n = frame * n
	s.set_uv(uv)
	s.set_uv2(Vector2(id, 0))
	s.set_normal(n)
	s.add_vertex(p * .001)


func lathe(s, rings, count, strap, offset = 0):
	for k in range(1, rings.size()):
		var a = Vector2(rings[k - 1][0], rings[k - 1][1])
		var b = Vector2(rings[k][0], rings[k][1])
		var normal_ = (b - a).orthogonal().normalized()
		var start = offset + (k - 1) * 2 * (count + 1)
		for j in count + 1:
			var theta = TAU * j / count
			point(s, a, theta, normal_, rings[k][2], strap)
			point(s, b, theta, normal_, rings[k][2], strap)
			if j:
				var i = start + 2 * j
				for idx in [i - 2, i - 1, i, i, i - 1, i + 1]:
					s.add_index(idx)

	return offset + (rings.size() - 1) * 2 * (count + 1)


func build():
	var s = SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var next = lathe(
		s, [[54, 76], [65, 76, 2], [67, 78, 1], [67, 120, 1], [65, 122, 1], [53, 122, 2]], 40, true
	)
	lathe(
		s,
		[
			[19, 52],
			[30, 63, 2],
			[31, 68, 2],
			[34, 70, 3],
			[34, 73, 4],
			[33, 74, 3],
			[33, 76, 2],
			[34, 77, 3],
			[34, 81, 5],
			[33, 83, 4],
			[32, 84, 3],
			[30, 84, 2],
			[29, 84.5, 4],
			[28, 84, 3],
			[27, 82, 2],
			[27, 81, 4],
			[0, 81, 0]
		],
		72,
		false,
		next
	)
	return s.commit()
