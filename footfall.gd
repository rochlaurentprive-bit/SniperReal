extends RefCounted
## Contact layers use their own stride clock. AI hearing remains in main.gd.
const SURFACES = ["neige", "boue", "feuilles", "cailloux", "herbe"]
const Gait = preload("res://gait.gd")
var ground = Gait.new()
var batch
var ink
var count = 0
var index = 0
var left = 0
var distance = 0.
var approach = 0.
var voices = []


func start(g):
	for surface in SURFACES:
		for side in 2:
			var key = "pas_%s_%d" % [surface, side]
			g.clips[key] = load("res://sound/" + key + ".ogg")


func clear():
	if is_instance_valid(batch):
		batch.free()
	batch = null
	ink = null
	count = 0
	index = 0
	left = 0
	distance = 0.
	approach = 0.
	for voice in voices:
		if is_instance_valid(voice):
			voice.stop()
			voice.queue_free()
	voices.clear()


func transition(g):
	if g.state not in ["play", "pause"]:
		clear()
		return
	for voice in voices:
		if is_instance_valid(voice):
			voice.stream_paused = g.state == "pause"


func update(g, dt):
	if g.state != "play" or g.chart.active:
		return
	if ink:
		ink.set_shader_parameter("clock", g.elapsed)
	approach = move_toward(approach, 0., dt * .61)
	for i in range(voices.size() - 1, -1, -1):
		if not is_instance_valid(voices[i]):
			voices.remove_at(i)


func material(w, p):
	# Same curved road centreline as terrain.gdshader, without texture jitter.
	var x = absf(fposmod(p.x + 60., 120.) - 60. + w.bend(p.z))
	var z = absf(fposmod(p.z + 60., 120.) - 60. + w.bend(p.x))
	if minf(x, z) < 2.15:
		return 1 if w.zone in [0, 3] else 3
	return [4, 4, 2, 0, 1][w.zone]


func build(g):
	var plane = PlaneMesh.new()
	plane.size = Vector2(.184, .382)
	ink = ShaderMaterial.new()
	ink.shader = preload("res://sole.gdshader")
	plane.material = ink
	var buffer = MultiMesh.new()
	buffer.transform_format = MultiMesh.TRANSFORM_3D
	buffer.use_custom_data = true
	buffer.mesh = plane
	buffer.instance_count = 48 if g.economy else 112
	buffer.visible_instance_count = 0
	batch = MultiMeshInstance3D.new()
	batch.multimesh = buffer
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.world.add_child(batch)


func mark(g, pose, side, surface):
	if not batch:
		build(g)
	var buffer = batch.multimesh
	var stain = [1., .83, .49, .48, .44][surface]
	var center = pose.origin + pose.basis.z * .041 + pose.basis.y * (.007 + index * .000013)
	buffer.set_instance_transform(index, Transform3D(pose.basis, center))
	buffer.set_instance_custom_data(
		index, Color(g.elapsed, 1. if side else -1., 1. if surface == 0 else 0., stain)
	)
	index = (index + 1) % buffer.instance_count
	count = mini(buffer.instance_count, count + 1)
	buffer.visible_instance_count = count


func contact(g, pose, side, db, pitch, enemy, local = false):
	if g.testing or g.state != "play":
		return
	var surface = material(g.world, pose.origin)
	mark(g, pose, side, surface)
	var at = pose.origin + Vector3.UP * .09
	var base = g.sound("step", db - 3., null if local else at)
	if not base:
		return
	base.pitch_scale = pitch
	voices.append(base)
	var layer = g.sound("pas_%s_%d" % [SURFACES[surface], side], db + 1., at)
	layer.pitch_scale = pitch
	layer.max_distance = 38.
	layer.unit_size = 7.
	layer.bus = base.bus
	if local:
		# Limit level and pan beneath the camera, especially when crouching.
		layer.panning_strength = .58
		layer.unit_size = 1.2
	elif enemy and base.bus != g.audio.MUFFLED:
		var range_gain = 1. - smoothstep(5., 18., at.distance_to(g.cam.position))
		approach = maxf(approach, range_gain)
	voices.append(layer)


func player(g, travel, speed):
	if speed <= .1 or g.testing:
		return
	distance -= travel
	if distance > 0.:
		return
	distance += clampf(.337 + speed * .118, .50, 1.42)
	var front = Vector3.FORWARD.rotated(Vector3.UP, g.yaw)
	var center = g.pos + front.cross(Vector3.UP) * (.118 if left else -.118)
	var pose = ground.ground(g.world, center, front)
	contact(
		g,
		pose,
		left,
		-20. if g.crouch else (-12. if speed > 5. else -15.),
		.965 if left else 1.025,
		false,
		true
	)
	left = 1 - left
