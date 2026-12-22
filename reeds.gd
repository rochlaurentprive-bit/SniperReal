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
# Three shared silhouettes, calibrated in full-field metres. Ranges
# have overlap, so camera sway cannot keep switching meshes at an edge.
var shapes = []
var trail = PackedVector4Array()
var elapsed = 0.
var previous = Vector3.INF
var bending = false
var linger = 0
var inside = false
var rest = 0.
var anchor = Vector3.ZERO
var exposed = 0.
var concealed = false
var seen = false


func reset():
	clear_trail()
	inside = false
	seen = false
	rest = 0.
	exposed = 0.
	concealed = false


func reveal():
	exposed = 3.
	rest = 0.
	concealed = false


func clear_trail():
	trail.resize(6)
	trail.fill(Vector4.ZERO)
	elapsed = 0.
	previous = Vector3.INF
	linger = 0
	if bending:
		shapes[0].surface_get_material(0).set_shader_parameter("bending", false)
	bending = false


func disturb(p: Vector3, dt: float, near: bool):
	# Never draw a line through a respawn, a cut or a fast travel.
	if not near:
		if previous.is_finite():
			clear_trail()
		return
	if previous.is_finite() and p.distance_squared_to(previous) > 4.:
		clear_trail()
	if not previous.is_finite():
		previous = p
	elapsed += dt
	if elapsed >= .18:
		elapsed -= .18
		var v = p - previous
		previous = p
		linger = 6 if v.length_squared() > .0001 else maxi(0, linger - 1)
		if linger == 0:
			if bending:
				clear_trail()
			return
		for i in range(5, 0, -1):
			trail[i] = trail[i - 1]
		var forward = Vector2(v.x, v.z).limit_length(.25) * 4.
		trail[0] = Vector4(p.x, p.z, forward.x, forward.y)
		var m = shapes[0].surface_get_material(0)
		m.set_shader_parameter("trail", trail)
		if not bending:
			m.set_shader_parameter("bending", true)
			bending = true
	if bending:
		shapes[0].surface_get_material(0).set_shader_parameter("fraction", elapsed / .18)


func advance(g, dt, speed):
	exposed = maxf(0., exposed - dt)
	seen = false
	inside = false
	var nearby = false
	for p in beds:
		var gap = p.distance_squared_to(g.pos)
		if gap < 64.:
			nearby = true
		if gap <= RADIUS * RADIUS:
			inside = true
			break
	disturb(g.pos, dt, nearby)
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
	m.set_shader_parameter("sun", w.sun.transform.basis.z)
	m.set_shader_parameter("glow", w.sun.light_color)
	# Rewind the private generator for every tier. Each uses the same
	# stalk angles, roots, height and colour and leaves the same RNG state.
	var seed_state = rng.state
	for tier in 3:
		rng.state = seed_state
		var tuft = tuft_mesh(rng, tier)
		tuft.surface_set_material(0, m if tier == 0 else m.duplicate())
		shapes.append(tuft)
	clear_trail()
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
			mm.mesh = shapes[0]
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


func detail(eye: Vector3, scale_: float):
	var gain = minf(1., scale_ / tan(deg_to_rad(27.)))
	for i in groups.size():
		var mm = groups[i].multimesh
		var meters = eye.distance_to(beds[i])
		# Wind affects all plants. The larger swept volume is needed only
		# where a passing player can also push the tops down and sideways.
		var margin = 1.5 if meters < 8. else .5
		if groups[i].extra_cull_margin != margin:
			groups[i].extra_cull_margin = margin
		var dist = meters * gain
		var shape = mm.mesh
		var level = 0
		if dist > (28. if shape != shapes[2] else 24.):
			level = 2
		elif dist > (13. if shape == shapes[0] else 11.):
			level = 1
		if shape != shapes[level]:
			mm.mesh = shapes[level]


func quality(simple):
	for group in groups:
		group.multimesh.visible_instance_count = 72 if simple else -1


# Bent ribbons use real depth and turn independently about each root.
func tuft_mesh(rng, tier = 0):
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
		var steps = [[0, 1, 2, 3, 4], [1, 2, 3, 4], [2, 4]] if stalk else [[0, 1, 2], [0, 2], [2]]
		for k in steps[tier]:
			var t = [.42, .78, 1., 1.09, 1.22][k]
			var q = p + dir * spread * t * t + Vector3.UP * h * t
			var next = width * ([.92, .75, .72, 1.6, .08] if stalk else [.85, .46, .01])[k]
			var seed = 1. if k >= 3 else 0.
			if tier > 0 and stalk and k == 3:
				next *= 1.42
			if tier == 2 and stalk and k == 2:
				next *= 2.4
			for i in [0, 1, 2] if tier == 2 and not stalk else [0, 1, 2, 1, 3, 2]:
				var top = i >= 2
				var point = q if top else last
				var across = 1. if i % 2 else -1.
				s.set_uv(Vector2(across, seed))
				s.set_color(Color(shade, clampf((point.y - p.y - h) / (.22 * h), 0., 1.), 0.))
				s.set_normal((dir + Vector3.UP * .65).normalized())
				s.add_vertex(point + side * across * (next if top else old_width))
			last = q
			old_width = next
		if stalk and tier == 0:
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
