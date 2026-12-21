extends Node3D
## A supply run in world coordinates. All motion is driven by mission time,
## so pausing or restarting also freezes or rewinds the delivery.
const LAND = 5.2
var plane
var rotors = []
var load_box
var silk
var lines = []
var engine
var clock = 0.
var landed = false
var picked = false
var drift = Vector3.ZERO
var contact
var cloth
var terrain


func _init(model, site):
	var world = model.w
	terrain = world
	position = world.floor_at(site + Vector3(0, 0, 38))
	plane = model.group(self, Vector3.ZERO)
	build_plane(model, plane, rotors)
	load_box = model.group(self, Vector3.ZERO)
	var straps = world.mat("52452c", "damaged_plaster", .15)
	var boards = world.mat("cb945a", "wood_table_worn", .32)
	var trim = world.mat("656353", "metal_plate", .28, .37)
	var ivory = world.mat("f9ebcc")
	world.box(load_box, Vector3.UP * .56, Vector3(1.62, 1.06, 1.05), boards)
	for sign_ in [-1, 1]:
		world.box(load_box, Vector3(sign_ * .51, .56, 0), Vector3(.108, 1.14, 1.13), straps)
		world.box(load_box, Vector3(0, .57, sign_ * .54), Vector3(.6, .35, .02), ivory)
		for y in [.12, 1.]:
			world.box(load_box, Vector3(0, y, sign_ * .535), Vector3(1.67, .13, .05), trim)
		for j in 4:
			world.box(load_box, Vector3(-.16 + .1 * j, .57, .556), Vector3(.059, .19, .008), straps)
		world.box(load_box, Vector3(sign_ * .51, .53, .582), Vector3(.15, .19, .04), trim)
	silk = model.group(self, Vector3.ZERO)
	canopy()
	for i in 20:
		var rope = world.round_part(
			self, Vector3.ZERO, .014, 1., world.mat("cbb587"), Vector3.ZERO, -1, 5
		)
		rope.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lines.append(rope)
	contact = model.oval(self, Vector3(0, .005, 0), Vector3(1.7, .02, 1.21), world.mat("403b2b"))
	contact.visible = false
	pose()


static func build_plane(m, plane, rotors):
	var w = m.w
	var paint = w.mat("606752", "damaged_plaster", .32)
	var silver = w.mat("a9aa94", "metal_plate", .34, .2)
	var glass = w.mat("182631", "", 1, .42)
	var black = w.mat("252824")
	var stripe = w.mat("ddd9b9")
	m.oval(plane, Vector3.ZERO, Vector3(2.86, 3.16, 18.3), paint)
	m.oval(plane, Vector3(0, .59, -6.72), Vector3(2.37, 1.82, 3.64), glass)
	m.oval(plane, Vector3(0, .23, 5.1), Vector3(1.92, 1.83, 11.), paint)
	var rudder = m.oval(plane, Vector3(0, 1.71, 8.79), Vector3(.24, 4.85, 3.78), paint)
	rudder.rotation.x = .32
	m.oval(plane, Vector3(0, .6, 8.59), Vector3(9.7, .24, 3.), paint)
	for side in [-1, 1]:
		var wing = m.oval(plane, Vector3(6.55 * side, -.41, -1.), Vector3(15.5, .78, 4.58), paint)
		wing.rotation = Vector3(0, -.103 * side, .062 * side)
		for j in 3:
			w.box(
				plane,
				Vector3((7.55 + j * .5) * side, -.424 + j * .028, -.87 + j * .05),
				Vector3(.51, .73, 3.94 - j * .14),
				stripe if j != 1 else black,
				wing.rotation
			)
		for j in 6:
			w.box(plane, Vector3(1.345 * side, .49, -3.8 + j * .98), Vector3(.1, .44, .53), glass)
		var pod = m.group(plane, Vector3(4.34 * side, -.37, -2.26))
		m.oval(pod, Vector3.ZERO, Vector3(1.65, 1.85, 5.62), silver)
		m.tube(pod, -1.6, 0, .84, 1.64, paint)
		m.tube(pod, -2.37, 0, .78, .26, black)
		var hub = m.group(pod, Vector3(0, 0, -2.71))
		rotors.append(hub)
		for j in 3:
			var arm = m.group(hub, Vector3.ZERO)
			arm.rotation.z = TAU * j / 3.
			m.oval(arm, Vector3.UP * .98, Vector3(.22, 2., .11), black)
		m.oval(hub, Vector3.ZERO, Vector3(.52, .52, .68), silver)
	plane.rotation = Vector3(.04, -1.46, -.12)


# A vent and twenty stitched gores with raised centres and a scalloped hem.
func fabric_point(i, j):
	var angle = i * TAU / 80.
	var t = j / 10.
	var rib = sin(PI * (i % 4) / 4.)
	var r = .16 + 3.42 * sin(t * 1.44) + .16 * rib * t
	var y = 8.48 - 3.17 * (1. - cos(t * 1.53)) + .16 * rib * t * t
	return Vector3(sin(angle) * r, y, cos(angle) * r)


func canopy():
	var surf = SurfaceTool.new()
	surf.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 81:
		for j in 11:
			var seam = .65 if i % 4 == 0 else 1.
			var col = Color("d86428") if (i + 2) % 20 < 8 else Color("fff1c9")
			if j == 10 or j == 0:
				col = Color("ba6133")
			surf.set_color(Color(col.r * seam, col.g * seam, col.b * seam))
			surf.add_vertex(fabric_point(i, j))
			if i and j:
				var k = i * 11 + j
				for ix in [k - 12, k - 11, k, k - 12, k, k - 1]:
					surf.add_index(ix)
	surf.generate_normals()
	cloth = MeshInstance3D.new()
	cloth.mesh = surf.commit()
	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = .87
	mat.emission_enabled = true
	mat.emission = Color("ffc18c")
	mat.emission_energy_multiplier = .11
	cloth.material_override = mat
	silk.add_child(cloth)


func preview(seconds):
	var saved = clock
	clock = seconds
	pose()
	clock = saved


func pose():
	var u = clampf(clock / LAND, -1., 1.)
	var rest = smoothstep(0., 1.37, clock - LAND)
	var t = maxf(0., clock - LAND)
	plane.position = Vector3(-39. + clock * 36., 53. + clock * 1.2, -44. - clock * 4.)
	plane.visible = clock < 5.1
	for rotor in rotors:
		rotor.rotation.z = clock * 44.
	drift = Vector3(-3.5 * (1. - u) + sin(clock * 1.74) * (1. - u), 14.5 * (1. - u), 0.)
	load_box.position = drift + Vector3.UP * .16 * absf(sin(t * 14.)) * exp(-t * 5.)
	load_box.rotation = Vector3(
		.12 * sin(clock * 3.1) * (1. - u), .18, .19 * sin(clock * 2.3) * (1. - u)
	)
	silk.position = drift + Vector3(3.93 * rest, 0., -1.9 * rest)
	var base = position + silk.position
	var dy = terrain.height(base.x, base.z) - position.y
	silk.position.y += rest * (dy - .052)
	silk.rotation.z = (
		.095 * sin(clock * 2.3) * (1. - u)
		+ (
			rest
			* atan((terrain.height(base.x + 1., base.z) - terrain.height(base.x - 1., base.z)) * .5)
		)
	)
	silk.rotation.x = (
		-rest
		* atan((terrain.height(base.x, base.z + 1.) - terrain.height(base.x, base.z - 1.)) * .5)
	)
	silk.scale = Vector3(1. - .24 * rest, 1. - .984 * rest, 1. - .55 * rest)
	for i in lines.size():
		var rope = lines[i]
		var end = silk.transform * fabric_point(i * 4, 10)
		var foot = (
			load_box.transform * Vector3(.51 * signf(end.x - drift.x), 1.08, .44 * signf(end.z))
		)
		var dir = end - foot
		rope.visible = rest < .62 and not picked
		rope.position = foot + dir * .5
		rope.basis = (
			Basis(Quaternion(Vector3.UP, dir.normalized()))
			* Basis.from_scale(Vector3(1, dir.length(), 1))
		)
	contact.visible = landed and not picked
	load_box.visible = not picked


func advance(g, dt):
	if clock == 0.:
		engine = g.sound("transport", -1, global_position + plane.position)
	clock += dt
	if is_instance_valid(engine):
		engine.position = global_position + plane.position
		engine.unit_size = 52.
		engine.pitch_scale = lerpf(1.04, .93, smoothstep(.9, 1.8, clock))
	if not landed and clock >= LAND:
		landed = true
		g.sound("landing", -4, global_position)
		g.patrol.noise(g, global_position, 16., 3.)
	if clock - dt < LAND + 1.8:
		pose()


func collect():
	picked = true
	load_box.hide()
	contact.hide()
	for rope in lines:
		rope.hide()


func quiet():
	if is_instance_valid(engine):
		engine.stop()
		engine.queue_free()
