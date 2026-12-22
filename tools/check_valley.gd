extends "check_courier.gd"
## Verify the actual 3D texture upload when running with an OpenGL context.


func inspect(z):
	var w = g.world
	var layer = w.valley
	var img = load("res://art/relief/light_%d.res" % z)
	expect(img.get_size() == Vector2i(384, 9216) and img.get_format() == Image.FORMAT_R8, "layout")
	var lit = 0
	var dark = 0
	for y in range(0, img.get_height(), 13):
		for x in range(0, img.get_width(), 17):
			var s = img.get_pixel(x, y).r
			lit += int(s > .65)
			dark += int(s < .35)
	expect(lit > 500 and dark > 500, "dynamic range")
	var gpu = DisplayServer.get_name() != "headless"
	for cycle in [false, true, false]:
		g.economy = cycle
		g.quality()
		if gpu:
			expect(layer.screen.visible != cycle and layer.motes.visible != cycle, "quality")
			expect((layer.volume == null) == cycle, "volume lifetime")
			for material in [layer.paint, layer.flecks]:
				expect(material.get_shader_parameter("irradiance") == layer.volume, "binding")
			if not cycle:
				expect(
					layer.volume.get_width() == 384 and layer.volume.get_depth() == 24, "dimensions"
				)
				var frames = layer.volume.get_data()
				expect(frames.size() == 24, "volume read")
				for level in frames.size():
					expect(
						(
							frames[level].get_data()
							== img.get_region(Rect2i(0, level * 384, 384, 384)).get_data()
						),
						"slice"
					)
		# focus(0) is initially a no-op. A uniform without a material override
		# reads as null through Godot while its GLSL default is zero.
		if gpu:
			for material in [layer.paint, layer.flecks]:
				var current = material.get_shader_parameter("focus")
				expect(current == null or current == 0., ["initial focus", current])
		for f in [.1, .51, .93, 1., .42, 0.]:
			w.focus(f)
			expect(layer.focus == f, "focus")
			if gpu:
				expect(
					(
						layer.paint.get_shader_parameter("focus") == f
						and layer.flecks.get_shader_parameter("focus") == f
					),
					"fade"
				)
		w.weather.reset()
		w.weather.update(.75, g.cam.position)
		expect(w.weather.seconds == (0. if cycle else .75), "transport")
		if gpu:
			for draw in 2:
				await RenderingServer.frame_post_draw
	for hz in [24, 30, 60, 90, 120]:
		w.weather.seconds = 255.75
		for j in hz:
			w.weather.update(1. / hz, g.cam.position)
		expect(abs(w.weather.seconds - .75) < .00001, "wrap")
	g.deploy()
	expect(w.weather.seconds == 0., "reset")
	g.change("play")
	g._process(.05)
	expect(w.weather.seconds > 0, "play")
	g.change("pause")
	var before = w.weather.seconds
	g._process(.125)
	expect(before == w.weather.seconds, "pause")
	g.change("play")
	g.chart.open(g)
	g._process(.125)
	expect(before == w.weather.seconds, "chart")
	print("REGION ", z, " sky ", lit, " shade ", dark, " issues ", issues)


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for z in 5:
		start(z * 5)
		await inspect(z)
		await process_frame
	print("VALLEY ", checks, " ", DisplayServer.get_name(), " issues ", issues)
	await g.finish_recording(int(not issues.is_empty()))
