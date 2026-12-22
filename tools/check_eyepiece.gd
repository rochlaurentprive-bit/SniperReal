extends SceneTree
## Read the actual HUD pixels over a white card, with 3D disabled to
## decouple the test from the weather, shadows and camera location.
var g
var errors = []
var frames = 0
var centre = Color("ba4524")
var axis = Vector2(.84, -.54).normalized()


func _initialize():
	call_deferred("run")


func sample(image, offset):
	var size = image.get_size()
	return image.get_pixelv(Vector2i(Vector2(size) * .5 + offset * size.y))


func draw_at(ads, offset):
	g.ads = ads
	g.gun.offset = offset
	g.hud.queue_redraw()
	await RenderingServer.frame_post_draw
	var image = root.get_texture().get_image()
	frames += 1
	return image


func check(ok, reason):
	if not ok:
		errors.append([root.size, g.economy, reason])


func inspect(image, radius):
	var point = sample(image, Vector2.ZERO)
	check(absf(point.r - centre.r) < .03 and absf(point.g - centre.g) < .03, ["axis", point])
	# At first contact the pupil is deliberately off-centre. Test the
	# shadow separately from the clear part and the outer metal rim.
	var clearance = .042
	if radius < .4:
		clearance = .115
		var shadow = sample(image, axis * (radius - .042)).r
		var lit = sample(image, -axis * (radius - .042)).r
		check(lit - shadow > .3, ["approach", shadow, lit])
	for side in [1., -1.]:
		var ray = Vector2(axis.x * side, axis.y)
		var inner = sample(image, ray * (radius - clearance)).r
		var outer = sample(image, ray * (radius + .018)).r
		check(inner > .25 and outer < .2, ["opening", inner, outer])


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	g.deploy()
	g.change("play")
	root.disable_3d = true
	g.touch = false
	g.tips = false
	g.scope = true
	g.steady = true
	var card = ColorRect.new()
	card.z_index = -2
	card.size = Vector2(1800, 1100)
	g.hud.add_child(card)
	for size in [Vector2i(1280, 720), Vector2i(1600, 720), Vector2i(1280, 960)]:
		root.size = size
		await process_frame
		for eco in [true, false]:
			g.economy = eco
			g.zoom = 6 if eco else 10
			inspect(await draw_at(.74, Vector2.ZERO), .315)
			inspect(await draw_at(1., Vector2.ZERO), .46)
			var a = await draw_at(1., axis * .018)
			var b = await draw_at(1., axis * -.018)
			var delta = sample(a, axis * .412).r - sample(b, axis * .412).r
			check(delta > .3, ["pupil", delta])
			check(sample(a, Vector2.ZERO) == sample(b, Vector2.ZERO), "reticle drift")
			check(sample(await draw_at(0., Vector2.ZERO), axis * .57).r > .5, "lower")
	g.change("pause")
	await draw_at(1., Vector2.ZERO)
	check(g.hud.grain.material.get_shader_parameter("aperture") == 0., "pause")
	print("EYEPIECE ", frames, " frames errors ", errors)
	await g.finish_recording(0 if errors.is_empty() else 1)
