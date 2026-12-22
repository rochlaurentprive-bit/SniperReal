extends RefCounted
## Listening point inside the scope. All sound sources are cosmetic, without
## influencing the patrol's noise radius, scope sway, shot or breath reserve.
const SPEED = 343.
var held = 0.
var focus = 0.
var pulse = 0.
var phase = 0.
var rate = 62.
var rest = 0.
var echoes = []
var voices = []


func transition(g):
	if g.state in ["pause", "play"]:
		for voice in voices:
			if is_instance_valid(voice):
				voice.stream_paused = g.state == "pause"
		return
	for voice in voices:
		if is_instance_valid(voice):
			voice.stop()
			voice.queue_free()
	voices.clear()
	echoes.clear()
	held = 0.
	phase = 0.
	pulse = 0.
	focus = 0.
	rest = 0.
	rate = 62.


func play(g, key, db, pitch, point = null):
	var voice = g.sound(key, db, point)
	if voice:
		voice.pitch_scale = pitch
		voices.append(voice)
	return voice


func reflect(g):
	# Approximate two first-order returns. Cast towards the nearest point on
	# each large facade, then keep only visible, angularly distinct surfaces.
	var eye = g.cam.position
	var candidates = []
	for block in g.world.blocks:
		if block.size.y < 2.6 or maxf(block.size.x, block.size.z) < 2.8:
			continue
		var p = eye.clamp(block.position, block.end)
		p.y = clampf(eye.y, block.position.y + 1., block.end.y - .35)
		var distance = eye.distance_to(p)
		if distance < 9. or distance > 98.:
			continue
		var dir = eye.direction_to(p)
		candidates.append([distance, p - dir * .12, dir])
	candidates.sort_custom(func(a, b): return a[0] < b[0])
	var first = Vector3.ZERO
	var tested = 0
	for info in candidates:
		if first.dot(info[2]) > .76:
			continue
		if tested >= 10:
			break
		tested += 1
		if not g.clear_path(eye, info[1]):
			continue
		echoes.append([info[1], g.elapsed, eye.distance_to(info[1])])
		if first != Vector3.ZERO:
			break
		first = info[2]


func update(g, dt):
	if g.state != "play" or g.chart.active or g.ending.active:
		return
	for i in range(voices.size() - 1, -1, -1):
		if not is_instance_valid(voices[i]):
			voices.remove_at(i)
	for i in range(echoes.size() - 1, -1, -1):
		var entry = echoes[i]
		var point = entry[0]
		var length = entry[2] + g.cam.position.distance_to(point)
		if g.elapsed - entry[1] < length / SPEED:
			continue
		var voice = play(g, "facade", -7. - length * .026, 1.09 - length * .00165, point)
		if voice:
			voice.unit_size = 38.
			voice.max_distance = 155.
			if not g.clear_path(g.cam.position, point):
				voice.bus = g.audio.MUFFLED
		echoes.remove_at(i)
	var steady = g.scope and g.steady and g.breath > 0.
	rest = maxf(0., rest - dt)
	focus = move_toward(focus, 1. if steady else 0., dt * (1.8 if steady else 1.25))
	pulse *= exp(-dt * 9.)
	if not steady:
		phase = maxf(0., phase - dt * rate / 60.)
		if held >= .42 and rest <= 0.:
			play(g, "reprise", -15. + (1. - g.breath) * 7., .99 - .11 * (1. - g.breath))
			rest = 1.8
		held = 0.
		return
	# Preserve the refractory period when the button is toggled rapidly.
	held += dt
	rate = 62. + 44. * smoothstep(.18, 1., 1. - g.breath) + 12. * (1. - g.hp / 100.)
	phase -= dt * rate / 60.
	if phase <= 0. and pulse < .04:
		phase = 1. + maxf(-.15, phase)
		pulse = 1.
		play(g, "pouls", -12. + (1. - g.breath) * 6., .96 + (rate - 62.) * .002)
