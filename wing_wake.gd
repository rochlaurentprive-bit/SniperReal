extends MeshInstance3D
## Four short ribbons in one draw. Keep sample times in seconds so that
## slow frames and fast scope pans do not change the length of the wake.
const SEGMENTS = 16
const STEP = .05
const STRIDE = SEGMENTS + 1
const HUMIDITY = [.50, .24, .65, .78, .54]
var knots = PackedVector3Array()
var samples = PackedVector3Array()
var last = PackedVector3Array()
var previous = -INF
var sampled = 0.
var strength = 0.


func _init():
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var coords = PackedVector3Array()
	var uv = PackedVector2Array()
	var indices = PackedInt32Array()
	for strip in 4:
		for j in STRIDE:
			var i = coords.size()
			for side in [-1., 1.]:
				# Vertex.x selects a knot. UV carries the cross section and age.
				coords.append(Vector3(strip * STRIDE + j, side, 0.))
				uv.append(Vector2(side, float(j) / SEGMENTS))
			if j:
				indices.append_array(PackedInt32Array([i - 2, i - 1, i, i, i - 1, i + 1]))
	var data = []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = coords
	data[Mesh.ARRAY_TEX_UV] = uv
	data[Mesh.ARRAY_INDEX] = indices
	mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	material_override = ShaderMaterial.new()
	material_override.shader = preload("res://wing_wake.gdshader")
	knots.resize(4 * STRIDE)
	samples.resize(4 * STRIDE)
	last.resize(4)
	visible = false


func update_tips(planes, age, zone):
	var fade = smoothstep(-1.52, -.68, age) * (1. - smoothstep(2.38, 3.6, age))
	if fade <= 0.:
		visible = false
		previous = -INF
		return
	var fresh = not is_finite(previous) or age < previous or age - previous > .22
	if fresh:
		sampled = age
	var bounds = AABB(planes[0].position, Vector3.ZERO)
	var count = floori((age - sampled) / STEP)
	var fraction = (age - sampled) / STEP - count
	for strip in 4:
		var side = 1. if strip % 2 else -1.
		var wing = planes[strip >> 1].transform * Vector3(side * 6.13, .08, -.69)
		var first = strip * STRIDE
		if fresh:
			for j in STRIDE:
				samples[first + j] = wing
		else:
			for tick in count:
				for j in range(SEGMENTS, 0, -1):
					samples[first + j] = samples[first + j - 1]
				var u = (sampled + (tick + 1) * STEP - previous) / maxf(age - previous, .00001)
				samples[first] = last[strip].lerp(wing, clampf(u, 0., 1.))
		last[strip] = wing
		knots[first] = wing
		bounds = bounds.expand(wing)
		for j in range(1, STRIDE):
			var p = samples[first + j].lerp(samples[first + j - 1], fraction)
			var dt = j * STEP
			var curl = dt * 7.5 + strip * 2.1 + age * 1.45
			# The vortex pair sinks and drifts with the wind after leaving the wing.
			p += Vector3(.43 + side * .17 * cos(curl), -dt * .81 + .16 * sin(curl), .27) * dt
			knots[first + j] = p
			bounds = bounds.expand(p)
	sampled += count * STEP
	previous = age
	custom_aabb = bounds.grow(1.5)
	strength = fade * HUMIDITY[zone]
	material_override.set_shader_parameter("knots", knots)
	material_override.set_shader_parameter("clock_s", age)
	material_override.set_shader_parameter("density", strength)
	visible = true
