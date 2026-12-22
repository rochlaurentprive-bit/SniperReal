extends RefCounted
## A miniature set below the terrain. One unit is ten centimetres.
## No extra viewport, no change to the live patrol or the mission clock.
const LAYER = 1 << 15
const HIT = 2.125
const PIN = Vector2(-1.73, -.455)
const PAPER = Vector3(.49, .063, 0)
const DESK = Vector3(0, -84, 0)
const STOCK = preload("res://postroom.gdshader")
var index
var zone
var next
var set_piece
var stamp
var dial
var key
var camera
var before
var mask
var lens
var compass
var landing
var chart
var note
var ink = false
var voice
var angle
var m
var w


func paper(parent, tex, size, form):
	var plane = PlaneMesh.new()
	plane.size = size
	if form:
		plane.subdivide_width = 48
		plane.subdivide_depth = 12
	var skin = ShaderMaterial.new()
	skin.shader = STOCK
	skin.set_shader_parameter("surface_tex", tex)
	skin.set_shader_parameter("stamp", preload("res://art/post/stamp.png"))
	skin.set_shader_parameter("form", form)
	skin.set_shader_parameter("pin", PIN)
	skin.set_shader_parameter("angle", angle)
	skin.set_shader_parameter("warmth", [.65, 1., .28, 0., .49][zone])
	var page = MeshInstance3D.new()
	parent.add_child(page)
	page.mesh = plane
	page.material_override = skin
	return skin


func brass(parent, y, r, h, material, upper = -1.):
	return w.round_part(parent, Vector3(0, y, 0), r, h, material, Vector3.ZERO, upper, 48)


func make_compass(src, metal, bright, black):
	compass = m.group(src, Vector3(-1.985, .01, .68))
	brass(compass, .075, .554, .15, metal)
	brass(compass, .153, .567, .046, bright)
	brass(compass, .183, .539, .043, black)
	brass(compass, .207, .505, .022, metal)
	var card = ShaderMaterial.new()
	card.shader = preload("res://postdial.gdshader")
	card.set_shader_parameter("rose", preload("res://art/post/dial.jpg"))
	brass(compass, .224, .472, .013, card).set_meta("detail_only", true)
	for i in 52:
		var a = i * TAU / 52.
		w.box(
			compass,
			Vector3(sin(a) * .554, .09, cos(a) * .554),
			Vector3(.022, .079, .022),
			bright,
			Vector3(0, a, 0)
		)
	for i in 4:
		var a = i * PI * .5 + .61
		w.round_part(compass, Vector3(.519 * sin(a), .206, .519 * cos(a)), .014, .017, bright)
	var loop = MeshInstance3D.new()
	loop.mesh = TorusMesh.new()
	loop.mesh.inner_radius = .12
	loop.mesh.outer_radius = .165
	loop.mesh.rings = 24
	loop.mesh.ring_segments = 8
	loop.material_override = metal
	compass.add_child(loop)
	loop.position = Vector3(-.65, .07, .22)
	brass(compass, .257, .046, .07, bright)
	compass.rotation.y = -.36


func make_stamp(s, black, metal, bright, wood):
	w.box(s, Vector3(0, .026, 0), Vector3(.96, .052, .36), w.mat("4c1d17"))
	w.box(s, Vector3(0, .062, 0), Vector3(1.01, .041, .394), black)
	w.box(s, Vector3(0, .135, 0), Vector3(1.04, .114, .413), wood)
	w.box(s, Vector3(0, .20, 0), Vector3(1., .022, .38), metal)
	brass(s, .248, .191, .082, bright, .155)
	brass(s, .38, .13, .26, wood, .078)
	brass(s, .532, .085, .05, metal)
	brass(s, .61, .089, .14, wood, .15)
	m.oval(s, Vector3(0, .81, 0), Vector3(.48, .5, .47), wood)
	brass(s, .67, .181, .027, bright)
	for i in [-1., 1.]:
		w.round_part(s, Vector3(i * .41, .224, 0), .025, .023, bright)


func props(src, metal, bright, black, wood):
	w.box(src, Vector3(0, -.17, 0), Vector3(18, .305, 16), w.mat("995331", "wood_table_worn", 1.3))
	var folio = m.group(src, Vector3(.536, .022, -.03))
	folio.rotation.y = angle - .042
	w.box(folio, Vector3.ZERO, Vector3(3.35, .024, 2.17), w.mat("603920", "wood_table_worn", .28))
	w.box(folio, Vector3.UP * .019, Vector3(3.28, .013, 2.09), w.mat("ba9769"))
	var pin = m.group(src, Vector3(PIN.x, 0, PIN.y))
	pin.rotation.z = .21
	brass(pin, .146, .013, .292, bright)
	m.oval(pin, Vector3.UP * .28, Vector3.ONE * .15, w.mat("ae1910", "", .22, .13))
	# Pencil, sharpened core and metal ferrule.
	var pencil = m.group(src, Vector3(2.46, .106, .34))
	pencil.rotation = Vector3(1.57, -.26, 0)
	w.round_part(pencil, Vector3.ZERO, .064, 2.14, w.mat("bd4e22"), Vector3.ZERO, -1., 6)
	brass(pencil, 1.182, .063, .225, w.mat("e3b681"), .009)
	brass(pencil, 1.303, .014, .064, black, .002)
	brass(pencil, -1.125, .065, .145, metal)
	for k in 4:
		brass(pencil, -1.15 + k * .024, .069, .009, bright)
	brass(pencil, -1.23, .058, .077, w.mat("a5523e"))
	# Open leg capsule, cap and a rolled strip of paper.
	var tube = m.group(src, Vector3(-.66, .11, 1.37))
	tube.rotation = Vector3(0, .27, PI * .5)
	brass(tube, 0, .094, .65, metal)
	brass(tube, .33, .088, .024, black)
	brass(tube, .46, .059, .274, w.mat("dfc286"))
	for j in [-.32, -.28, .26, .30]:
		brass(tube, j, .102, .022, bright)
	var cap = m.group(src, Vector3(-1.37, .11, 1.27))
	cap.rotation = Vector3(0, -.16, PI * .5)
	brass(cap, 0, .105, .195, bright)
	brass(cap, -.098, .088, .009, black)
	make_compass(src, metal, bright, black)


func bake(parent, src):
	var n = MeshInstance3D.new()
	n.mesh = m.actors.bake(src)[0]
	parent.add_child(n)
	src.free()
	return n


func layer_for(node):
	if node is VisualInstance3D:
		node.layers = LAYER
	for child in node.get_children():
		layer_for(child)


func build(g, source):
	m = g.model
	w = g.world
	camera = g.cam
	index = source
	zone = int(index / 5)
	next = g.dispatch.following(index)
	landing = preload("res://post_points.gd").TARGETS[next]
	angle = [-.042, .068, -.077, .09, -.027][index % 5]
	set_piece = m.group(w, DESK)
	set_piece.hide()
	var black = w.mat("252427", "metal_plate", .26, .48)
	var metal = w.mat("986232", "metal_plate", .16, .58)
	var bright = w.mat("e7b261", "", .25, .52)
	var wood = w.mat("a3603f", "wood_table_worn", .38, .19)
	var structure = Node3D.new()
	props(structure, metal, bright, black, wood)
	# Bake each rigid assembly, including the knurled rim, to avoid per-tooth draws.
	var ct = compass.transform
	var rim = bake(set_piece, compass)
	rim.transform = ct
	compass = rim
	dial = m.group(set_piece, ct.origin + Vector3.UP * .245)
	for side in [-1., 1.]:
		w.round_part(
			dial,
			Vector3(0, 0, .17 * side),
			.043,
			.337,
			w.mat("b53318") if side < 0 else black,
			Vector3(side * PI * .5, 0, 0),
			.003,
			5
		)
	brass(dial, .041, .043, .024, bright)
	for group in structure.get_children():
		if not group is MeshInstance3D:
			var t = group.transform
			bake(set_piece, group).transform = t
	bake(set_piece, structure)
	var desk = m.group(set_piece, Vector3(0, -.004, 0))
	var grain = paper(desk, preload("res://art/wood_table_worn.jpg"), Vector2(13, 11), false)
	grain.set_shader_parameter("wood", true)
	grain.set_shader_parameter("lamp", .85)
	var sheet = m.group(
		set_piece, Vector3(PIN.x, 0, PIN.y) - Vector3(landing.x, 0, landing.y) * .017
	)
	chart = paper(sheet, load("res://art/charts/%d.jpg" % zone), Vector2.ONE * 6.63, false)
	var page = m.group(set_piece, PAPER)
	page.rotation.y = angle
	note = paper(page, load("res://art/post/%02d.jpg" % (index + 1)), Vector2(3.2, 2.), true)
	var handle = Node3D.new()
	make_stamp(handle, black, metal, bright, wood)
	stamp = bake(page, handle)
	key = SpotLight3D.new()
	set_piece.add_child(key)
	key.position = Vector3(2.2, 4.7, -1.2)
	key.look_at(DESK)
	key.light_cull_mask = LAYER
	key.spot_range = 10.
	key.spot_angle = 51.
	key.spot_attenuation = .74
	key.light_color = Color("ffdeaf")
	key.shadow_enabled = not g.economy
	layer_for(set_piece)


func sample(g, t):
	if not set_piece.visible:
		lens = camera.fov
		mask = camera.cull_mask
		before = camera.transform
		set_piece.show()
		camera.cull_mask = LAYER
	var u = smoothstep(0., 2.09, t)
	var v = smoothstep(1.58, 4., t)
	var a = t - HIT
	var press = smoothstep(-.41, 0., a) * (1. - smoothstep(.12, .61, a))
	var lift = 1. - press
	stamp.visible = press > .001
	stamp.position = Vector3(.91 + lift * .93, .005 + lift * 1.98, .62 - lift * 2.15)
	stamp.rotation = Vector3(-.22 * lift, -.115 - .25 * lift, -.19 * lift)
	dial.rotation.y = -.36 + .21 * cos(13. * t) * exp(-1.8 * t)
	var flicker = 1. + .019 * sin(21. * t) + .011 * sin(34. * t)
	key.light_energy = 5.2 * flicker
	for mat in [note, chart]:
		mat.set_shader_parameter("lamp", flicker)
	note.set_shader_parameter("stroke", press)
	if a >= 0. and not ink:
		ink = true
		note.set_shader_parameter("marked", true)
		voice = g.sound("cachet", -5., stamp.global_position)
		if voice:
			voice.unit_size = 6.
	var shock = .034 * exp(-maxf(a, 0.) * 14.) * sin(62. * maxf(a, 0.))
	var focus = Vector3(-1.68 + 2.04 * u - .24 * v, .10, -.20 + .24 * u)
	var eye = (
		focus
		+ Vector3(
			-.5 + .64 * u - .31 * v, 2.19 + 2.31 * u + .36 * v, 1.53 + .36 * u - .46 * v + shock
		)
	)
	camera.position = DESK + eye
	camera.look_at(DESK + focus)
	camera.rotate_object_local(Vector3.BACK, lerpf(.138, -angle * .45, u) + shock * .23)
	# A portrait-shaped headless viewport and narrow tablets need extra room.
	var size = camera.get_viewport().get_visible_rect().size
	var ratio = size.x / maxf(1., size.y)
	var fit = maxf(1., 1.29 / ratio)
	camera.fov = rad_to_deg(2. * atan(tan(deg_to_rad(38. + 3. * v) * .5) * fit))


func clear():
	if is_instance_valid(set_piece):
		if set_piece.visible:
			camera.cull_mask = mask
			camera.transform = before
			camera.fov = lens
		set_piece.free()
	if is_instance_valid(voice):
		voice.stop()
		voice.queue_free()
