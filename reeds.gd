extends RefCounted
## The same fixed beds drive the renderer and patrol perception. No collision
## boxes or vision blockers are inserted between the guard and the camera.
const RADIUS = 1.65
const STILL = .65
const OFFSETS = [Vector3(-5, 0, 30), Vector3(11, 0, 19), Vector3(-17, 0, 9), Vector3(5, 0, -24)]
const GRASS = ["8c963e", "b99952", "ab803e", "907048", "847043"]
const SEED = ["e6c887", "fbd486", "e5be88", "d6cdbe", "c4a079"]
var beds: Array[Vector3] = []
var groups: Array[MultiMeshInstance3D] = []
var inside = false
var rest = 0.
var anchor = Vector3.ZERO
var exposed = 0.
var concealed = false
var seen = false


func reset():
	inside = false
	seen = false
	rest = 0.
	exposed = 0.
	concealed = false


func reveal():
	exposed = 3.
	rest = 0.
	concealed = false


func advance(g, dt, speed):
	exposed = maxf(0., exposed - dt)
	seen = false
	inside = false
	for p in beds:
		if p.distance_squared_to(g.pos) <= RADIUS * RADIUS:
			inside = true
			break
	if inside and g.crouch and speed < .05 and exposed <= 0. and not g.controls.lean.active():
		if rest == 0. or anchor.distance_to(g.pos) > .04:
			anchor = g.pos
			rest = 0.
		rest = minf(STILL, rest + dt)
	else:
		rest = 0.
	concealed = rest >= STILL - .000001


func masks(e, gap, alert):
	# A guard who saw the player enter, or received a fresh report, keeps
	# checking the spot. A nearby investigator can still see between stems.
	return concealed and e.confirmed <= 0. and gap > (10. if alert else 6.)


func choose(w, site, offset):
	for i in 49:
		var p = w.floor_at(site + offset + Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * (.19 * i))
		var clear = true
		for box in w.blocks:
			if box.grow(2.85).has_point(p + Vector3.UP * .65):
				clear = false
				break
		if clear:
			return p
	return null


func build(w):
	var rng = RandomNumberGenerator.new()
	rng.seed = 99163
	var m = ShaderMaterial.new()
	m.shader = preload("res://reeds.gdshader")
	m.set_shader_parameter("blade", Color(GRASS[w.zone]))
	m.set_shader_parameter("grain", Color(SEED[w.zone]))
	m.set_shader_parameter("snow", w.zone == 3)
	var tuft = tuft_mesh(rng)
	tuft.surface_set_material(0, m)
	for site in w.SITES:
		for offset in OFFSETS:
			var p = choose(w, site, offset)
			if p == null:
				continue
			beds.append(p)
			w.shade_patch(p, 1.75, 1.75, 2.2, .46)
			var group = MultiMeshInstance3D.new()
			var mm = MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = tuft
			mm.instance_count = 144
			for j in mm.instance_count:
				# Interleave concentric samples so both densities fill the footprint.
				var r = sqrt((float(j % 72) + .5) / 72.) * 2.55
				var angle = (j % 72) * 2.4 + (1.2 if j >= 72 else 0.)
				var root = w.floor_at(p + Vector3.RIGHT.rotated(Vector3.UP, angle) * r)
				var h = rng.randf_range(.94, 1.15) * (1. - .46 * smoothstep(1.92, 2.62, r))
				var basis = Basis(Vector3.UP, rng.randf_range(-PI, PI)).scaled(Vector3(1, h, 1))
				mm.set_instance_transform(j, Transform3D(basis, root - p))
			group.position = p
			group.multimesh = mm
			group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			group.extra_cull_margin = .5
			group.visibility_range_end = 96.
			w.add_child(group)
			groups.append(group)


func quality(simple):
	for group in groups:
		group.multimesh.visible_instance_count = 72 if simple else -1


# Bent ribbons use real depth and turn independently about each root.
func tuft_mesh(rng):
	var s = SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 14:
		var dir = Vector3.RIGHT.rotated(Vector3.UP, j * 2.4)
		var side = dir.cross(Vector3.UP)
		var stalk = j < 2
		var h = rng.randf_range(1.04, 1.21) if stalk else rng.randf_range(.54, .97)
		var spread = .16 if stalk else rng.randf_range(.19, .55)
		var width = .006 if stalk else rng.randf_range(.017, .034)
		var p = dir * rng.randf_range(.025, .19) - Vector3.UP * .105
		var last = p
		var old_width = width
		var shade = rng.randf_range(.54, 1.)
		for k in 5 if stalk else 3:
			var t = [.42, .78, 1., 1.09, 1.22][k]
			var q = p + dir * spread * t * t + Vector3.UP * h * t
			var next = width * ([.92, .75, .72, 1.6, .08] if stalk else [.85, .46, .01])[k]
			var seed = 1. if k >= 3 else 0.
			for i in [0, 1, 2, 1, 3, 2]:
				var top = i >= 2
				var point = q if top else last
				var across = 1. if i % 2 else -1.
				s.set_uv(Vector2(across, seed))
				s.set_color(Color(shade, clampf((point.y - p.y - h) / (.22 * h), 0., 1.), 0.))
				s.set_normal((dir + Vector3.UP * .65).normalized())
				s.add_vertex(point + side * across * (next if top else old_width))
			last = q
			old_width = next
		if stalk:
			# Opposed spikelets, each angled away from the central rachis.
			for i in 10:
				var t = 1. + .017 * i
				var a = p + dir * spread * t * t + Vector3.UP * h * t
				var across = side if i % 2 == 0 else -side
				var tip = a + across * (.022 - .0011 * i) + Vector3.UP * .070 + dir * .019
				for v in [a, a + across * .012 + Vector3.UP * .028, tip]:
					s.set_normal((dir + Vector3.UP * .65).normalized())
					s.set_uv(Vector2(0., 1.))
					s.set_color(Color(shade, float(i) / 10., 0.))
					s.add_vertex(v)
	s.index()
	return s.commit()
