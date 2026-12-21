extends RefCounted
var w
var steel
var walnut
var rubber
var actors = preload("res://assemblies.gd").new()
var dial
const Sentry = preload("res://sentry.gd")


func _init(world):
	w = world
	steel = w.mat("4b5155", "metal_plate", .16, .65)
	walnut = w.mat("915137", "wood_table_worn", .29)
	rubber = w.mat("171b1c")


func group(parent, p):
	var n = Node3D.new()
	parent.add_child(n)
	n.position = p
	return n


func oval(parent, p, scale_, m):
	var n = MeshInstance3D.new()
	var me = SphereMesh.new()
	me.radial_segments = 16
	me.rings = 8
	n.mesh = me
	n.material_override = m
	parent.add_child(n)
	n.position = p
	n.scale = scale_
	return n


func tube(n, z, y, r, length_, m, r2 = -1.):
	return w.round_part(n, Vector3(0, y, z), r, length_, m, Vector3(-PI / 2, 0, 0), r2, 32)


func soldier(p, officer):
	var body = Sentry.new()
	w.add_child(body)
	body.position = p
	return actors.soldier(body, officer)


# Shared backlit tuning scale. The needle, glass and dial markings remain
# visible in the winter dusk without adding a point light per set.
func tuning_scale():
	if dial:
		return dial
	var img = Image.create(256, 112, false, Image.FORMAT_RGB8)
	for y in 112:
		for x in 256:
			var edge = Vector2((x - 128) / 128., (y - 56) / 56.).length()
			img.set_pixel(x, y, Color("ffe2a1").lerp(Color("a55e21"), smoothstep(.2, 1.4, edge)))
	for y in [17, 67]:
		img.fill_rect(Rect2i(10, y, 236, 3), Color("542d1c"))
		for x in 39:
			img.fill_rect(Rect2i(13 + x * 6, y, 2, 23 if x % 5 == 0 else 11), Color("4c2410"))
	img.fill_rect(Rect2i(152, 0, 5, 112), Color("bd2d0f"))
	img.generate_mipmaps()
	dial = StandardMaterial3D.new()
	dial.albedo_texture = ImageTexture.create_from_image(img)
	dial.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return dial


func radio(p):
	return actors.build(group(w, p), "radio", radio_parts)


func radio_parts():
	var n = Node3D.new()
	w.box(n, Vector3.UP * .45, Vector3(1.34, .9, .64), walnut)
	w.box(n, Vector3.UP * 1.205, Vector3(.96, .62, .55), w.iron)
	w.box(n, Vector3(0, 1.22, .28), Vector3(.85, .51, .04), steel)
	for i in 6:
		w.box(n, Vector3(-.2, .996 + i * .075, .311), Vector3(.35, .03, .05), rubber)
	for i in 2:
		w.round_part(
			n, Vector3(.11 + i * .19, 1.1, .327), .074, .087, rubber, Vector3(PI / 2, 0, 0)
		)
	var trim = w.mat("cca874", "metal_plate", .23, .14)
	for j in 2:
		var x = .11 + j * .19
		w.round_part(n, Vector3(x, 1.1, .371), .051, .008, trim, Vector3(PI / 2, 0, 0))
		w.box(n, Vector3(x, 1.1, .378), Vector3(.013, .08, .005), rubber, Vector3(0, 0, .49 - j))
		w.box(n, Vector3((j - .5) * 1.07, .45, .327), Vector3(.062, .9, .048), w.iron)
		w.box(n, Vector3((j - .5) * .902, 1.22, .279), Vector3(.023, .57, .02), trim)
	w.box(n, Vector3(.215, 1.354, .318), Vector3(.37, .18, .04), trim)
	w.box(n, Vector3(.215, 1.354, .338), Vector3(.33, .145, .01), tuning_scale())
	w.box(n, Vector3(-.197, 1.219, .304), Vector3(.359, .455, .007), w.mat("9b967e"))
	w.round_part(n, Vector3(-.4, 1.61, 0), .053, .19, trim)
	w.round_part(n, Vector3(-.4, 2.4, 0), .017, 2, steel)
	return n
