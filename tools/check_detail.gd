extends SceneTree
## Run on both source and the compiled APK resources with -- exercise 0 touch.
var errors = []
var checks = 0


func _initialize():
	call_deferred("run")


func expect(ok, label):
	checks += 1
	if not ok:
		errors.append(label)


func inspect(g):
	var models = g.model.actors
	var guard = g.enemies[1].body
	var radio = g.radios[0]
	var near_leg = guard.get_child(0).mesh
	var near_torso = guard.get_child(2).mesh
	var near_radio = radio.get_child(0).mesh
	expect(guard.get_child_count() == 3, "two pivots and torso")
	expect(g.enemies[2].body.get_child(2).mesh == near_torso, "shared patrol")
	expect(g.enemies[0].body.get_child(2).mesh != near_torso, "different officer")
	expect(g.radios[3].get_child(0).mesh == near_radio, "shared radio")
	expect(models.library.size() == 3, "three templates")
	for parts in models.library.values():
		for part in parts:
			var full = part[1][0]
			var far_mesh = part[1][1]
			expect(full.get_surface_count() > 1 and far_mesh.get_surface_count() == 1, "surfaces")
			var a = full.get_aabb()
			var b = far_mesh.get_aabb()
			expect(
				a.position.distance_to(b.position) < .04 and a.end.distance_to(b.end) < .04,
				"extent"
			)
			var count = 0
			for i in full.get_surface_count():
				count += full.surface_get_array_index_len(i)
			expect(far_mesh.surface_get_array_index_len(0) < count, "simplified")
	var start = guard.position
	var original = guard.get_child(0).transform
	guard.get_child(0).rotation.x = .45
	g.cam.rotation = Vector3.ZERO
	g.cam.fov = 54.
	g.cam.position = start + Vector3(0, 1, 52)
	models.detail(g.cam)
	expect(
		guard.get_child(0).mesh != near_leg and guard.get_child(2).mesh != near_torso, "distance"
	)
	expect(radio.get_child(0).mesh != near_radio, "radio distance")
	for zoom in [6, 10]:
		g.cam.fov = 54. / zoom
		models.detail(g.cam)
		expect(guard.get_child(2).mesh == near_torso, "lens")
		expect(radio.get_child(0).mesh == near_radio, "dial")
		g.cam.fov = 54.
		models.detail(g.cam)
	for pair in [[29, false], [23, true], [29, true], [35, false]]:
		g.cam.position.z = start.z + pair[0]
		models.detail(g.cam)
		expect((guard.get_child(2).mesh == near_torso) == pair[1], "hysteresis")
	expect(is_equal_approx(guard.get_child(0).rotation.x, .45), "stride")
	guard.get_child(0).transform = original
	expect(guard.position == start, "unchanged position")
	for eco in [true, false]:
		g.economy = eco
		g.quality()
		var all = 0
		var visible = 0
		for patch in g.world.foliage:
			all += patch.multimesh.instance_count
			visible += (
				patch.multimesh.visible_instance_count if eco else patch.multimesh.instance_count
			)
		expect(all > 10000 and absf(float(visible) / all - (.58 if eco else 1.)) < .005, "foliage")


func run():
	if not "exercise" in OS.get_cmdline_user_args():
		quit(2)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	for zone in 5:
		g.mission = zone * 5
		g.setup()
		inspect(g)
		for i in 5:
			g.mission = zone * 5 + i
			g.setup()
			g.model.actors.detail(g.cam)
			var expected = 21 if is_instance_valid(g.receiver) else 20
			expect(g.model.actors.actors.size() == expected, ["receiver", g.mission])
	print("DETAIL ", checks, " failures ", errors)
	if errors.is_empty():
		g.finish_recording()
	else:
		quit(1)
