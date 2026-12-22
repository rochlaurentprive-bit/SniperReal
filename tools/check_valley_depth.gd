extends "check_courier.gd"
## Isolate the atmospheric pass, then put a matte test card 70 cm from the
## lens to detect depth errors on the actual graphics backend. No game changes.


func capture():
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func delta(a, b):
	var value = 0.
	var count = 0
	for y in range(3, 720, 6):
		for x in range(3, 1280, 6):
			var c = a.get_pixel(x, y) - b.get_pixel(x, y)
			value += absf(c.r) + absf(c.g) + absf(c.b)
			count += 1
	return 255. * value / (3. * count)


func test_card():
	var card = MeshInstance3D.new()
	# Disable the engine's own sun scatter on this calibration target.
	var material = ShaderMaterial.new()
	var shader = Shader.new()
	shader.code = "shader_type spatial; render_mode unshaded, fog_disabled; void fragment(){ ALBEDO=vec3(.29,.35,.31); }"
	material.shader = shader
	card.mesh = QuadMesh.new()
	card.mesh.size = Vector2(4., 4.)
	card.position = Vector3.FORWARD * .70
	card.material_override = material
	card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.cam.add_child(card)
	return card


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or DisplayServer.get_name() == "headless":
		quit(2)
		return
	var card = test_card()
	var table = FileAccess.open(
		OS.get_environment("CAPTURE_DIR").path_join("profondeur.csv"), FileAccess.WRITE
	)
	table.store_line("Région,Brume,Focalisation,Particules,Carte à 70 cm")
	for z in 5:
		start(z * 5)
		g.economy = false
		g.quality()
		g._process(1. / 24.)
		g.hud.hide()
		g.gun.hide()
		if g.flakes:
			g.flakes.hide()
		g.cam.look_at(g.cam.position + Vector3(0, -.02, -1))
		var layer = g.world.valley
		layer.motes.visible = false
		layer.screen.visible = false
		card.hide()
		await capture()
		var original = await capture()
		layer.screen.visible = true
		var rays = await capture()
		layer.set_focus(1.)
		var focus = await capture()
		layer.set_focus(0.)
		layer.motes.visible = true
		var particles = await capture()
		card.show()
		var near_a = await capture()
		layer.screen.visible = false
		layer.motes.visible = false
		var near_b = await capture()
		var lit = delta(original, rays)
		var dim = delta(original, focus)
		var airborne = delta(rays, particles)
		var board = delta(near_a, near_b)
		print("DEPTH ", z, " lit ", lit, " reduced ", dim, " air ", airborne, " near ", board)
		expect(
			near_b.get_pixel(400, 300).is_equal_approx(near_b.get_pixel(830, 455)), "card visible"
		)
		expect(lit > .1 and lit < 22., "light")
		expect(dim < .30 * lit, "attenuation")
		expect(airborne > 0., "motes")
		expect(board == 0. and near_a.get_data() == near_b.get_data(), "foreground")
		table.store_csv_line(
			PackedStringArray(
				[g.Campaign.REGIONS[z], str(lit), str(dim), str(airborne), str(board)]
			)
		)
	table.close()
	print("DEPTH TEST ", checks, " issues ", issues)
	await g.finish_recording(int(not issues.is_empty()))
