extends RefCounted
## A pair of anti-aircraft bursts fixed to the current sector. Light travels
## immediately. Sound meets the moving listener later, even after turning away.
const FX = preload("res://short_circuit.gd")
const MID = preload("res://art/liaison_mid.res")
const FAR = preload("res://art/liaison_far.res")
const Wake = preload("res://wing_wake.gd")
var wake
const SPEED = 343.
const GAP = .63
const WINDOW = .84
const FIRST = 1.88
const LENGTH = 7.8
var next = FIRST
var start = -1.
var salvo = 0
var sector = -1
var events = []
var voices = []
var covered = 0.
var masked_shots = 0
var root
var cloud
var glow
var streaks
var lamp
var count = 0
var aircraft = []
var rotors = []
var heading
var origin
var engine
var wing_engine


func stop():
	if is_instance_valid(root):
		root.free()
	root = null
	wake = null
	aircraft.clear()
	rotors.clear()
	engine = null
	wing_engine = null
	glow = null
	cloud = null
	streaks = null
	lamp = null
	events.clear()
	for voice in voices:
		if is_instance_valid(voice):
			voice.stop()
			voice.queue_free()
	voices.clear()
	covered = 0.
	start = -1.


func transition(g):
	if g.state not in ["play", "pause"]:
		stop()
		next = FIRST
		salvo = 0
		if g.state == "intro":
			masked_shots = 0
		return
	for voice in voices:
		if not is_instance_valid(voice):
			continue
		if g.state == "pause":
			voice.stream_paused = true
			if not voice.stream_paused:
				voice.stop()
				voice.set_meta("pending", true)
		elif voice.has_meta("pending"):
			voice.remove_meta("pending")
			voice.play()
		else:
			voice.stream_paused = false


func begin(g):
	start = next
	var rng = RandomNumberGenerator.new()
	rng.seed = 1944 + g.mission * 127 + salvo
	next = start + rng.randf_range(13., 19.)
	salvo += 1
	sector = g.site()
	var target = g.World.SITES[sector]
	var forward = g.spawn.direction_to(target)
	forward.y = 0.
	if forward.length() < .1:
		forward = Vector3.FORWARD
	forward = forward.normalized()
	var side = forward.cross(Vector3.UP)
	var sign_ = 1 if salvo % 2 else -1
	heading = Basis.looking_at((-side * sign_ + forward * .13).normalized())
	origin = target + forward * 28. + Vector3.UP * 31.
	count = 12 if g.economy else 30
	root = Node3D.new()
	g.world.add_child(root)
	g.ending.spawn_pair(root, aircraft, rotors)
	for body in aircraft:
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not g.economy:
		wake = Wake.new()
		root.add_child(wake)
	engine = g.sound("passage", -56., origin)
	if engine:
		engine.unit_size = 63.
		engine.max_distance = 330.
		voices.append(engine)
	wing_engine = g.sound("ailier", -56., origin)
	if wing_engine:
		wing_engine.unit_size = 63.
		wing_engine.max_distance = 330.
		voices.append(wing_engine)
	cloud = FX.make_batch(root, QuadMesh.new(), count * 2, FX.PLUME)
	glow = FX.make_batch(root, QuadMesh.new(), 6, FX.GLARE, true)
	streaks = FX.make_batch(root, BoxMesh.new(), count * 2, null, true)
	if not g.economy:
		lamp = OmniLight3D.new()
		lamp.light_color = Color("ffac56")
		lamp.omni_range = 65.
		lamp.shadow_enabled = false
		root.add_child(lamp)
	for j in 2:
		var lateral = (
			sign_ * ([26., 12., 3., 10., 18.][g.zone] if j == 0 else (-7. if g.zone == 2 else -15.))
		)
		var at = target + forward * (9. + j * 7.) + side * lateral
		at = g.world.floor_at(at) + Vector3.UP * (23. + j * 3. + rng.randf_range(-1., 1.))
		var bank = g.world.floor_at(target + forward * 10. - side * lateral * 4.) + Vector3.UP * 17.
		var bits = []
		# Keep the acoustic timeline identical with and without reduced particles.
		for k in 30:
			var angle = TAU * rng.randf()
			var ray = Vector3(cos(angle), sin(angle), rng.randf_range(-1., 1.)).normalized()
			bits.append(
				[
					ray * rng.randf_range(7., 35.),
					rng.randf_range(.45, 1.24),
					rng.randf_range(.58, 1.48)
				]
			)
		events.append(
			{
				"at": at,
				"bank": bank,
				"bits": bits.slice(0, count),
				"heard": -1.,
				"echo": -1.,
				"pitch": rng.randf_range(.91, 1.09)
			}
		)


func pulse(g, e, t):
	var listener = g.cam.position
	var distance = listener.distance_to(e.at)
	if e.heard < 0 and t * SPEED >= distance:
		e.heard = t
		var clear = g.clear_path(listener, e.at)
		var voice = g.sound("salve", -5., e.at)
		if voice:
			voice.unit_size = 67.
			voice.max_distance = 390.
			voice.pitch_scale = e.pitch
			voice.bus = &"Master" if clear else g.audio.MUFFLED
			voices.append(voice)
		if distance <= 132.:
			covered = maxf(covered, WINDOW if clear else WINDOW * .7)
	if e.echo < 0 and t * SPEED >= e.at.distance_to(e.bank) + listener.distance_to(e.bank):
		e.echo = t
		var voice = g.sound("revers", -9., e.bank)
		if voice:
			voice.unit_size = 71.
			voice.max_distance = 420.
			voice.pitch_scale = 1.93 - e.pitch
			voices.append(voice)


func fly(g, age):
	# Approaching from the flank, then banking upward away from the batteries.
	for i in 2:
		var t = age - .24 - .58 * i
		var lead = aircraft[i]
		var climb = smoothstep(.16, 3.9, t)
		var path = Vector3(
			-15. * i + 12. * climb, i * 4. + 3. * sin(1.4 * t) + climb * 44., -52. * t
		)
		lead.position = origin + heading * path
		var floor_y = g.world.height(lead.position.x, lead.position.z)
		lead.position.y = maxf(lead.position.y, floor_y + 14.)
		lead.basis = (
			heading
			* Basis.from_euler(
				Vector3(
					.077 * cos(1.4 * t) + .30 * sin(PI * climb),
					-.12 * climb,
					(.19 if i == 0 else -.22) + .47 * sin(PI * climb)
				)
			)
		)
		if rotors[i].visible:
			rotors[i].material_override.set_shader_parameter("spin", t * (53. + i * 3.))
	if wake:
		wake.update_tips(aircraft, age, g.zone)
	for i in 2:
		var motor = engine if i == 0 else wing_engine
		if not is_instance_valid(motor):
			continue
		motor.position = aircraft[i].global_position
		var away = -heading.z.dot((motor.position - g.cam.position).normalized())
		motor.pitch_scale = SPEED / (SPEED + away * 52.)
		var local_age = age - .58 * i
		motor.volume_db = (
			-13.
			- i * 1.5
			- 40. * (1. - smoothstep(-1.84, -1.09, local_age))
			- 48. * smoothstep(3.1, 4.9, local_age)
		)


# Equivalent projected span at 720p. Separate entry and exit thresholds
# prevent oscillation at the boundary. Called after the camera and scope move.
func detail(g):
	if aircraft.is_empty():
		return
	var focal = 360. / tan(deg_to_rad(g.cam.fov) * .5)
	for i in 2:
		var body = aircraft[i]
		var px = 12.4 * focal / maxf(1., g.cam.position.distance_to(body.position))
		var close_limit = 280. if body.mesh == g.ending.FRAME else 315.
		var far_limit = 125. if body.mesh == FAR else 108.
		if g.economy:
			close_limit *= 1.28
			far_limit *= 1.25
		var desired = g.ending.FRAME if px >= close_limit else (MID if px >= far_limit else FAR)
		if body.mesh != desired:
			body.mesh = desired
		rotors[i].visible = desired != FAR


func step(g, dt):
	covered = maxf(0., covered - dt)
	if start < 0.:
		if g.elapsed < next - 1.84:
			return
		begin(g)
	var age = g.elapsed - start
	if age >= LENGTH:
		stop()
		return
	fly(g, age)
	var clouds = 0
	var sparks = 0
	var halos = 0
	if lamp:
		lamp.visible = false
	for j in events.size():
		var e = events[j]
		var t = age - j * GAP
		if t < 0:
			continue
		pulse(g, e, t)
		var hot = exp(-t * 5.8)
		if t < .61:
			if lamp:
				lamp.visible = true
				lamp.position = e.at
				lamp.light_energy = 24. * hot
			FX.sprite(glow, halos, e.at, 41. + t * 24., Color(1., .49, .14, hot * .95))
			FX.sprite(glow, halos + 1, e.at, 12. + t * 11., Color(1., .77, .32, minf(1., hot * 4.)))
			FX.sprite(glow, halos + 2, e.at, 5. + t * 4., Color(1., .99, .81, minf(1., hot * 6.)))
			halos += 3
		var wind = Vector3(.94, .63, .27) * t
		var progress = 1. - exp(-t * 4.)
		for bit in e.bits:
			var v = bit[0]
			var puff = e.at + v * .155 * progress + wind * bit[2]
			var spread = (1.25 + progress * 4. + t * 1.29) * bit[2]
			var tint = Color("292728").lerp(Color("999996"), .28 + .24 * v.y / 28. + .05 * t)
			tint = tint.lerp(Color("ff7b2b"), minf(1., hot * 1.8))
			tint.a = .80 * smoothstep(.055, .33, t) * (1. - smoothstep(.6, 6.7, t))
			FX.sprite(cloud, clouds, puff, spread, tint)
			clouds += 1
			if t > bit[1]:
				continue
			var p = e.at + v * (1. - exp(-2.5 * t)) * .4 + Vector3.DOWN * 4.9 * t * t
			var velocity = v * exp(-2.5 * t) + Vector3.DOWN * 9.8 * t
			var y = velocity.normalized()
			var x = y.cross(Vector3.BACK).normalized()
			var basis = (
				Basis(x, y, x.cross(y))
				* Basis.from_scale(Vector3(.113, .36 + velocity.length() * .111, .113))
			)
			streaks.set_instance_transform(sparks, Transform3D(basis, p))
			streaks.set_instance_color(
				sparks, Color(1., .49 + hot * .45, .19 + hot * .6, 1. - t / bit[1])
			)
			sparks += 1
	cloud.visible_instance_count = clouds
	glow.visible_instance_count = halos
	streaks.visible_instance_count = sparks
