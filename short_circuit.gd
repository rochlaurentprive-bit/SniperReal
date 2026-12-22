extends Node3D
## A destroyed set persists until redeployment. Sample the transient effects at
## absolute simulation time, so pausing freezes them and no tweens outlive a map.
const PLUME = preload("res://art/relay/soot.png")
const GLARE = preload("res://art/relay/flare.png")
const ORIGIN = Vector3(0., 1.28, .23)
const END = 5.4
var audio
var pending = false
var age = 0.
var burst
var flash
var flare
var smoke
var trails
var fragments
var sparks = []
var scraps = []
var clouds = []


func batch(mesh, count, texture = null, bright = false):
	return make_batch(burst, mesh, count, texture, bright)


static func make_batch(parent, mesh, count, texture = null, bright = false):
	var m = StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if bright or texture:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if texture:
		m.albedo_texture = texture
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.billboard_keep_scale = true
	if bright:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	var inst = MultiMeshInstance3D.new()
	inst.material_override = m
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var multi = MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = mesh
	multi.instance_count = count
	inst.multimesh = multi
	parent.add_child(inst)
	return multi


func start(mesh, economy):
	var shell = MeshInstance3D.new()
	shell.mesh = mesh
	add_child(shell)
	burst = Node3D.new()
	add_child(burst)
	if not economy:
		flash = OmniLight3D.new()
		flash.position = ORIGIN + Vector3.BACK * .26
		flash.omni_range = 4.1
		flash.light_color = Color("ffbb74")
		burst.add_child(flash)
	flare = batch(QuadMesh.new(), 5, GLARE, true)
	var rng = RandomNumberGenerator.new()
	rng.seed = 416
	for i in 23 if economy else 46:
		var v = (
			Vector3(rng.randf_range(-1., 1.), rng.randf_range(-.35, 1.2), rng.randf_range(-.36, 1.))
			. normalized()
		)
		sparks.append(
			[v * rng.randf_range(1.6, 6.8), rng.randf_range(.16, .53), .16 if i % 5 == 1 else 0.]
		)
	for i in 5 if economy else 10:
		var p = ORIGIN + Vector3(rng.randf_range(-.31, .31), .014, .06)
		var v = Vector3(
			rng.randf_range(-2., 2.), rng.randf_range(.83, 2.69), rng.randf_range(1.3, 3.12)
		)
		var spin = rng.randf_range(-16., 16.)
		var axis = Vector3(rng.randf(), rng.randf(), rng.randf()).normalized()
		var size = Vector3(rng.randf_range(.034, .099), .014, rng.randf_range(.033, .096))
		scraps.append([p, v, spin, axis, size])
	for i in 10 if economy else 19:
		var drift = Vector3(
			rng.randf_range(-.36, .57), rng.randf_range(.52, 1.09), rng.randf_range(-.23, .28)
		)
		var p = ORIGIN + Vector3(rng.randf_range(-.25, .25), .0, rng.randf_range(-.16, .16))
		var delay = 0. if i < 4 else rng.randf_range(.13, 3.03)
		clouds.append([p, drift, delay, rng.randf_range(1.56, 2.28), rng.randf_range(.71, 1.33)])
	smoke = batch(QuadMesh.new(), clouds.size(), PLUME)
	trails = batch(BoxMesh.new(), sparks.size(), null, true)
	var shard = PrismMesh.new()
	shard.left_to_right = .21
	fragments = batch(shard, scraps.size())
	step(0.)


static func sprite(multi, index, p, size, tint):
	multi.set_instance_transform(index, Transform3D(Basis.from_scale(Vector3.ONE * size), p))
	multi.set_instance_color(index, tint)


func step(dt):
	if age >= END:
		return
	age += dt
	if age >= END:
		burst.free()
		flare = null
		smoke = null
		trails = null
		fragments = null
		sparks.clear()
		scraps.clear()
		clouds.clear()
		return
	if age < .8:
		var power = (
			exp(-age * 15.) + .61 * exp(-absf(age - .17) * 54.) + .21 * exp(-absf(age - .39) * 42.)
		)
		if flash:
			flash.light_energy = 13. * power
		sprite(flare, 0, ORIGIN + Vector3.BACK * .17, 2.71, Color(1., .55, .14, power))
		sprite(
			flare, 1, ORIGIN + Vector3.BACK * .19, 1.16, Color(.89, .91, 1., minf(1., 2. * power))
		)
		emit_sparks()
	else:
		trails.visible_instance_count = 0
		for i in 2:
			flare.set_instance_color(i, Color.TRANSPARENT)
		if flash:
			flash.visible = false
	if age < 3.3:
		for i in 3:
			var level = (.68 + .31 * sin(age * 19. + i * 2.4)) * (1. - smoothstep(.16, 3.3, age))
			sprite(
				flare, i + 2, Vector3(-.25 + .23 * i, 1.21, .113), .45, Color(1., .27, .035, level)
			)
	else:
		flare.visible_instance_count = 0
	if age < 1.9:
		scatter()
	else:
		fragments.visible_instance_count = 0
	var live = 0
	for puff in clouds:
		var t = age - puff[2]
		if t < 0 or t >= puff[3]:
			continue
		var u = t / puff[3]
		var size = (.21 + sqrt(u) * 1.08) * puff[4]
		var p = puff[0] + puff[1] * t + Vector3(.16 * t * t, 0., 0.)
		var tint = Color("392f29").lerp(Color("767774"), u)
		if age < .24:
			tint = tint.lerp(Color("ef8731"), .82 * (1. - age / .24))
		tint.a = .67 * (1. - smoothstep(.12, .99, u)) * minf(1., t * 12.)
		sprite(smoke, live, p, size, tint)
		live += 1
	smoke.visible_instance_count = live


func emit_sparks():
	var live = 0
	for particle in sparks:
		var t = age - particle[2]
		if t < 0 or t >= particle[1]:
			continue
		var u = t / particle[1]
		var v = particle[0]
		var p = ORIGIN + v * t + Vector3.DOWN * 4.9 * t * t
		var velocity = v + Vector3.DOWN * 9.8 * t
		var y = velocity.normalized()
		var x = y.cross(Vector3.BACK).normalized()
		var basis = (
			Basis(x, y, x.cross(y))
			* Basis.from_scale(Vector3(.011, velocity.length() * .032, .011))
		)
		trails.set_instance_transform(live, Transform3D(basis, p))
		trails.set_instance_color(
			live, Color(1., .36 + .59 * (1. - u), .11 + .62 * (1. - u), 1. - u * u)
		)
		live += 1
	trails.visible_instance_count = live


func trajectory(part):
	# Closed-form flight and first rebound on the local village ground plane.
	var origin = part[0]
	var v = part[1]
	var contact = (v.y + sqrt(v.y * v.y + 19.6 * (origin.y - .014))) / 9.8
	var rebound = .28 * (9.8 * contact - v.y)
	var t = minf(age, contact)
	var p = origin + v * t + Vector3.DOWN * 4.9 * t * t
	var after = clampf(age - contact, 0., 2. * rebound / 9.8)
	p += Vector3(v.x * .56, rebound, v.z * .56) * after + Vector3.DOWN * 4.9 * after * after
	var scale_ = part[4] * (1. - smoothstep(1.45, 1.92, age))
	var basis = Basis(part[3], part[2] * (t + after)) * Basis.from_scale(scale_)
	return Transform3D(basis, p)


func scatter():
	for i in scraps.size():
		fragments.set_instance_transform(i, trajectory(scraps[i]))
		fragments.set_instance_color(i, Color("c6975b") if i % 4 == 0 else Color("353930"))


func pause_audio(paused):
	if not is_instance_valid(audio):
		return
	if paused:
		audio.stream_paused = true
		# AudioStreamPlayer3D starts on a physics tick. A pause in the same
		# tick as a shot must also cancel the pending start.
		if not audio.stream_paused:
			audio.stop()
			pending = true
	elif pending:
		pending = false
		audio.play()
	else:
		audio.stream_paused = false


func _exit_tree():
	if is_instance_valid(audio):
		audio.stop()
		audio.queue_free()
