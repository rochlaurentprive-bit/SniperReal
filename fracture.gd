extends RefCounted
## A single transparent texture is shared by all cracks. Project it onto
## the exact struck pane so that no line bleeds onto a seal or a door.
const SIZE = 512
var chips
var paint
var rng = RandomNumberGenerator.new()


func line(img, a, b, alpha):
	var samples = 1 + ceili(a.distance_to(b) * 1.6)
	for i in samples:
		var p = a.lerp(b, float(i) / samples)
		var x = roundi(p.x)
		var y = roundi(p.y)
		if x < 1 or y < 1 or x >= SIZE - 1 or y >= SIZE - 1:
			continue
		img.set_pixel(x + 1, y, Color(.11, .18, .22, .59 * alpha))
		img.set_pixel(x, y, Color(.87, .95, 1., alpha))
		img.set_pixel(x, y + 1, Color(.67, .85, .9, .49 * alpha))


func prepare():
	var img = Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(.74, .86, .9, 0.))
	rng.seed = 43291
	var center = Vector2.ONE * (SIZE / 2.)
	var previous = []
	for i in 22:
		var angle = TAU * i / 21. + rng.randf_range(-.08, .08)
		var radius = rng.randf_range(83., 247.)
		var last = center
		var points = []
		for k in 17:
			var r = [
				4.,
				9.,
				14.,
				19.,
				24.,
				30.,
				38.,
				48.,
				61.,
				75.,
				90.,
				110.,
				134.,
				157.,
				180.,
				210.,
				249.
			][k]
			var a = angle + rng.randf_range(-.054, .054)
			var p = center + Vector2.from_angle(a) * r * rng.randf_range(.91, 1.05)
			points.append(p)
			if r < radius:
				line(img, last, p, 1. - .65 * r / radius)
				if i > 0 and ((k < 5 and rng.randf() < .82) or rng.randf() < .24):
					line(img, previous[k], p, rng.randf_range(.41, .89))
				if k > 5 and rng.randf() < .29:
					line(img, p, p + Vector2.from_angle(a + .55) * rng.randf_range(8., 37.), .51)
			last = p
		previous = points
	for y in range(-21, 22):
		for x in range(-21, 22):
			var d = Vector2(x, y).length() + rng.randf_range(-2., 2.)
			if d < 7.:
				img.set_pixel(256 + x, 256 + y, Color(.035, .045, .05, .99))
			elif d < 18.:
				img.set_pixel(256 + x, 256 + y, Color(.78, .89, .94, rng.randf_range(.37, 1.)))
	img.generate_mipmaps()
	paint = StandardMaterial3D.new()
	paint.albedo_texture = ImageTexture.create_from_image(img)
	paint.texture_repeat = false
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED


func create(hit):
	if not paint:
		prepare()
	var n = hit.normal
	var u = Vector3.UP.cross(n).normalized().rotated(n, rng.randf_range(0., TAU))
	var v = n.cross(u)
	var shape = SurfaceTool.new()
	shape.begin(Mesh.PRIMITIVE_TRIANGLES)
	for point in hit.pane:
		var delta = point - hit.point
		shape.set_uv(Vector2(delta.dot(u), delta.dot(v)) / .94 + Vector2(.5, .5))
		shape.add_vertex(delta)
	var node = MeshInstance3D.new()
	node.mesh = shape.commit()
	node.material_override = paint
	node.position = hit.point + n * .003
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


func sliver():
	if chips:
		return chips
	var shape = SurfaceTool.new()
	shape.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a = Vector3(-.38, -.41, .13)
	var b = Vector3(.23, -.62, -.1)
	var c = Vector3(.24, .46, .14)
	var d = Vector3(-.46, .93, -.19)
	for v in [a, b, c, c, d, a]:
		shape.add_vertex(v)
	shape.generate_normals()
	chips = shape.commit()
	var m = StandardMaterial3D.new()
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(.64, .78, .89, .64)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = .15
	m.emission_enabled = true
	m.emission = Color(.27, .39, .48)
	chips.surface_set_material(0, m)
	return chips
