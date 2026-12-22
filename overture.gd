extends RefCounted
## Opening shot only. Everything is sampled at the cinematic clock, never
## connected to patrol perception, physics queries or the player's inventory.
const FX = preload("res://short_circuit.gd")
const SPEED = 343.
const TIMES = [0., 0., .62, 1.12, .91]
const CHUTES = [
	Vector3(-.18, 25., 56.),
	Vector3(.32, 28., 74.),
	Vector3(-.46, 22., 94.),
	Vector3(.02, 24., 100.),
	Vector3(.56, 34., 119.),
	Vector3(-.57, 35., 128.),
	Vector3(.15, 33., 139.),
	Vector3(-.32, 37., 144.),
	Vector3(.43, 23., 154.),
	Vector3(-.09, 41., 162.),
	Vector3(.67, 44., 176.),
	Vector3(-.69, 27., 181.)
]
static var silk
var next_vertex = 0
var root
var formation
var offsets = []
var point
var size
var debris
var fire
var vapor
var light
var particles = []
var audio = []
var heard = -1.
var echo = -1.


func begin(g):
	root = Node3D.new()
	g.world.add_child(root)
	var center = g.world.floor_at(g.World.SITES[g.site()])
	var flip = 1. if (g.site() + g.zone) % 2 == 0 else -1.
	if g.zone < 2:
		prepare_drop(g, center, flip)
		return
	var delta = [
		Vector3.ZERO,
		Vector3.ZERO,
		Vector3(-7., 0, -19.),
		Vector3(6., 0, 15.),
		Vector3(2. * flip, 0, -52.)
	][g.zone]
	point = g.world.floor_at(center + delta) + Vector3.UP * .78
	size = [0., 0., 1.32, .59, 1.65][g.zone]
	var count = 26 if g.economy else 64
	var rng = RandomNumberGenerator.new()
	rng.seed = 9067 + g.mission * 101
	for i in count:
		var side = Vector3.RIGHT.rotated(Vector3.UP, rng.randf_range(0., TAU))
		var speed = rng.randf_range(.4, 1.)
		particles.append([side * speed, rng.randf(), rng.randf(), rng.randf()])
	vapor = FX.make_batch(root, QuadMesh.new(), count, FX.PLUME)
	fire = FX.make_batch(root, QuadMesh.new(), 18, FX.GLARE, true)
	debris = FX.make_batch(root, BoxMesh.new(), count, null, true)
	if not g.economy:
		light = OmniLight3D.new()
		root.add_child(light)
		light.position = point + Vector3.UP * size * 2.
		light.omni_range = 24. * size
		light.light_color = Color("ff9a53")


func clear():
	if is_instance_valid(root):
		root.free()
	root = null
	quiet()


func quiet():
	for player in audio:
		if is_instance_valid(player):
			player.stop()
			player.queue_free()
	audio.clear()


func rod(surface, a, b, radius, color, segments = 4):
	var axis = (b - a).normalized()
	var unit = axis.cross(Vector3.FORWARD).normalized()
	var base = next_vertex
	next_vertex += 2 * (segments + 1)
	for j in segments + 1:
		var normal = unit.rotated(axis, TAU * j / segments)
		for p in [a, b]:
			surface.set_color(color)
			surface.set_normal(normal)
			surface.add_vertex(p + normal * radius)
		if j:
			var k = base + 2 * j
			for q in [k - 2, k - 1, k, k, k - 1, k + 1]:
				surface.add_index(q)


func build_chute():
	# Vented, scalloped 24-panel canopy, risers, harness and suspended figure.
	var s = SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 97:
		var radial = Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 96.)
		var rib = sin(PI * (i % 4) / 4.)
		for j in 9:
			var angle = .064 + j * .183
			var pos = (
				radial * (3.96 + .19 * rib) * sin(angle)
				+ Vector3.UP * (3.42 * cos(angle) + .2 * rib)
			)
			var value = (.67 + rib * .33) * (.72 + .28 * cos(angle)) * (.65 if j == 8 else 1.)
			s.set_color(Color("bcb895").darkened(1. - value))
			s.set_normal((radial * sin(angle) + Vector3.UP * cos(angle)).normalized())
			s.add_vertex(pos)
			if i and j:
				var k = i * 9 + j
				for n in [k - 10, k - 9, k, k - 10, k, k - 1]:
					s.add_index(n)
	next_vertex = 97 * 9
	for i in 16:
		var rim = Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 16.) * 3.94 + Vector3.UP * .23
		rod(s, rim, Vector3(signf(rim.x) * .23, -5.38, 0), .029, Color("524d3e"), 3)
	var wool = Color("434632")
	var dark = Color("242820")
	var hip = Vector3(0, -6.51, 0)
	rod(s, hip, hip + Vector3.UP * .76, .24, wool, 7)
	rod(s, hip + Vector3(0, .12, .18), hip + Vector3(0, .62, .18), .215, dark)
	rod(s, hip + Vector3.UP * .75, hip + Vector3.UP * 1.03, .16, dark, 7)
	rod(s, hip + Vector3.UP * .93, hip + Vector3.UP * 1.08, .193, dark, 8)
	rod(s, hip + Vector3(0, .12, -.2), hip + Vector3(0, .36, -.2), .157, Color("71664c"))
	for side in [-1, 1]:
		var knee = hip + Vector3(.186 * side, -.35, -.13)
		var boot = hip + Vector3(.22 * side, -.75 + .12 * side, .014)
		rod(s, hip + Vector3.RIGHT * .1 * side, knee, .104, wool)
		rod(s, knee, boot, .094, dark)
		rod(s, boot, boot + Vector3(.04 * side, .01, -.22), .081, dark)
		rod(s, hip + Vector3(side * .21, .61, 0), hip + Vector3(.25 * side, 1.15, 0), .067, wool)
	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = .98
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
	s.set_material(mat)
	return s.commit()


func prepare_drop(g, center, flip):
	if not silk:
		silk = build_chute()
	var inst = MultiMeshInstance3D.new()
	formation = MultiMesh.new()
	formation.transform_format = MultiMesh.TRANSFORM_3D
	formation.mesh = silk
	formation.instance_count = 6 if g.economy else CHUTES.size()
	inst.multimesh = formation
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(inst)
	var eye = center + Vector3(-6, 0, 29)
	var forward = Vector3(12, 0, -41).normalized()
	if g.zone == 1:
		eye = g.world.floor_at(center + Vector3(-15.5 * flip, 0, 8.5))
		forward = Vector3(-8 * flip, 0, -21.5).normalized()
	var right = forward.cross(Vector3.UP)
	for i in formation.instance_count:
		var v = CHUTES[i]
		var x = v.x if g.zone == 0 else (v.x - .05) * -flip
		var mid = eye + forward * v.z + right * x * v.z
		mid.y = maxf(eye.y + v.y, g.world.height(mid.x, mid.z) + 21.)
		offsets.append(mid)


func drop(t):
	var dt = t - 1.625
	for i in offsets.size():
		var phase = t * 1.53 + i * 2.39
		var angle = .135 * sin(phase)
		var pose = Basis.from_euler(Vector3(.06 * cos(phase), .69 * i + .12 * dt, angle))
		var origin = offsets[i] + Vector3(2.16 * dt, -4.45 * dt, dt * .84)
		formation.set_instance_transform(i, Transform3D(pose, origin))


func tail(g, t):
	# Keep the same plume behind the new camera. A skipped opening must
	# never start the distant report or rotate the objective camera.
	quiet()
	if light:
		light.visible = false
	bloom(g.zone, t - TIMES[g.zone])


func sample(g, t):
	if formation:
		drop(t)
		return
	var age = t - TIMES[g.zone]
	if light:
		light.visible = age >= 0. and age < .65
	if age < 0.:
		for batch in [vapor, fire, debris]:
			batch.visible_instance_count = 0
		return
	var listener = g.cam.position
	var delay = listener.distance_to(point) / SPEED
	if heard < 0. and age >= delay:
		heard = t
		cue(g, "salve", point, -5., [0., 0., .86, .95, .77][g.zone])
	if echo < 0. and age >= delay + .39:
		echo = t
		cue(g, "revers", point + g.cam.global_basis.x * (-58. if g.zone == 3 else 59.), -10., .89)
	if heard >= 0.:
		var u = t - heard
		var motion = .017 * exp(-u * 7.) * sin(u * 39.)
		g.cam.rotation += Vector3(motion, -.36 * motion, .66 * motion)
	for voice in audio:
		if is_instance_valid(voice):
			voice.volume_db = voice.get_meta("start_db") - 49. * smoothstep(2.77, 3.23, t)
	bloom(g.zone, age)


func cue(g, key, where, db, pitch):
	var voice = g.sound(key, db, where)
	if voice:
		voice.set_meta("start_db", db)
		voice.unit_size = 52.
		voice.max_distance = 370.
		voice.pitch_scale = pitch
		audio.append(voice)


func bloom(zone, t):
	var heat = exp(-t * 6.8)
	var spread = 1. - exp(-t * 4.4)
	if light:
		light.light_energy = heat * 21.
	var snow = zone == 3
	var haze = Color("b1bdc9") if snow else Color("685441")
	var smoke = Color("38302c") if zone != 2 else Color("49453d")
	var flies = 0
	for i in particles.size():
		var bit = particles[i]
		var side = bit[0]
		var ground = i % 4 == 0
		var lift = (.6 + bit[1]) * spread * (1. if ground else 8.7)
		var wind = Vector3(2.5, 1.38, -.45) * t * minf(lift * .15, 1.)
		var offset = side * spread * (11. if ground else 4.4) + Vector3.UP * lift + wind
		var tint = haze if ground or i % 3 == 0 else smoke
		tint = tint.lerp(Color("ff9740"), heat * (.22 + .78 * bit[3]))
		var opacity = smoothstep(.04, .49, t) * (1. - smoothstep(.76, 6.65, t))
		tint.a = (.32 + .5 * bit[2]) * opacity
		var diameter = size * (.24 + spread * (3. + 4.2 * bit[2]) + t * 1.2)
		FX.sprite(vapor, i, point + size * offset, diameter, tint)
		if i < 16 and t < .88:
			var flame = side * spread * 4. + Vector3.UP * lift * .78
			var alpha = 1. - smoothstep(.04, .37 + .48 * bit[3], t)
			FX.sprite(
				fire,
				i,
				point + size * flame,
				size * (4.5 + spread * 9.),
				Color(1., .31 + .42 * heat, .07, alpha)
			)
		if t > 1.32:
			continue
		var v = (side * 13. + Vector3.UP * (6. + bit[3] * 17.)) * size
		var pos = point + v * t - Vector3.UP * 9.8 * t * t
		var axis = (v - Vector3.UP * 19.6 * t).normalized()
		var x = axis.cross(Vector3.BACK).normalized()
		var basis = (
			Basis(x, axis, x.cross(axis)) * Basis.from_scale(Vector3(.046, 1.42, .046) * size)
		)
		debris.set_instance_transform(flies, Transform3D(basis, pos))
		debris.set_instance_color(
			flies, Color(1., .63, .22, 1. - smoothstep(.18, .5 + bit[2] * .82, t))
		)
		flies += 1
	if t < .88:
		FX.sprite(fire, 16, point + Vector3.UP * size * 2., size * 39., Color(1., .62, .27, heat))
		FX.sprite(fire, 17, point + Vector3.UP * size * 3., size * 17., Color(1., .9, .7, heat))
	fire.visible_instance_count = 18 if t < .88 else 0
	debris.visible_instance_count = flies
	vapor.visible_instance_count = particles.size()
