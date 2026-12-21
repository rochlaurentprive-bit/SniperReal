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
	var near_torso = guard.get_child(0).mesh
	var near_radio = radio.get_child(0).mesh
	expect(guard.get_bone_count() == 13 and guard.get_child(0).skin.get_bind_count() == 13, "rig")
	expect(g.enemies[2].body.get_child(0).mesh == near_torso, "shared patrol")
	expect(g.enemies[0].body.get_child(0).mesh != near_torso, "different officer")
	expect(g.radios[3].get_child(0).mesh == near_radio, "shared radio")
	expect(models.library.size() == 4, "four templates")
	expect(g.bags[0].get_child(0).mesh == g.bags[4].get_child(0).mesh, "shared satchel")
	for kind in models.library:
		var parts = models.library[kind]
		for part in parts:
			var full = part[1][0]
			var far_mesh = part[1][1]
			var expected = (
				full.get_surface_count() > 1
				if kind in ["radio", "satchel"]
				else full.get_surface_count() == 1
			)
			expect(expected and far_mesh.get_surface_count() == 1, "surfaces")
			if kind not in ["radio", "satchel"]:
				for mesh in [full, far_mesh]:
					var data = mesh.surface_get_arrays(0)
					var joints = {}
					var valid = true
					for i in data[Mesh.ARRAY_VERTEX].size():
						var joint = data[Mesh.ARRAY_BONES][i * 4]
						joints[joint] = true
						valid = (
							valid
							and joint >= 0
							and joint < 13
							and data[Mesh.ARRAY_WEIGHTS][i * 4] > .999
						)
					expect(valid and joints.size() == 13, "skin")
				expect(
					(
						full.surface_get_array_index_len(0) <= 30000
						and far_mesh.surface_get_array_index_len(0) <= 3600
					),
					"budget"
				)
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
	guard.animate(.5, .7, 1.2, true, .4)
	var original = guard.get_bone_pose(2)
	g.cam.rotation = Vector3.ZERO
	g.cam.fov = 54.
	g.cam.position = start + Vector3(0, 1, 52)
	models.detail(g.cam)
	expect(guard.get_child(0).mesh != near_torso, "distance")
	expect(radio.get_child(0).mesh != near_radio, "radio distance")
	for zoom in [6, 10]:
		g.cam.fov = 54. / zoom
		models.detail(g.cam)
		expect(guard.get_child(0).mesh == near_torso, "lens")
		expect(radio.get_child(0).mesh == near_radio, "dial")
		g.cam.fov = 54.
		models.detail(g.cam)
	for pair in [[29, false], [23, true], [29, true], [35, false]]:
		g.cam.position.z = start.z + pair[0]
		models.detail(g.cam)
		expect((guard.get_child(0).mesh == near_torso) == pair[1], "hysteresis")
	expect(guard.get_bone_pose(2).is_equal_approx(original), "stride")
	for actor in [guard, g.enemies[0].body]:
		motion(actor)
	expect(guard.position == start, "unchanged position")
	g.cam.fov = 54. / 10
	g.cam.position = start + Vector3(0, 1, 49)
	models.detail(g.cam)
	expect(guard.get_child(0).mesh == near_torso, "in sight")
	g.cam.rotation.y = PI
	models.detail(g.cam)
	expect(guard.get_child(0).mesh != near_torso, "out of view")
	g.cam.rotation.y = 0.
	models.detail(g.cam)
	expect(guard.get_child(0).mesh == near_torso, "return to sight")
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


func motion(body):
	var start = body.position
	for hz in [24, 30, 60]:
		body.position = start
		body.reset_pose(1.)
		var dt = 1. / hz
		var max_gap = 0.
		var valid = true
		var fired = false
		var peak = 0.
		var min_height = 10.
		var max_height = -10.
		for n in hz * 3:
			var t = n * dt
			if n == 2 * hz:
				body.recoil = 1.
			body.position = body.get_parent().floor_at(start + body.basis.z * minf(t, 1.) * 1.17)
			body.animate(dt, t, t * 5., t < 1., 1. if t >= 1. and t < 2.5 else 0., .1)
			peak = maxf(peak, body.raised)
			fired = fired or body.flash.visible
			for j in 13:
				var pose = body.get_bone_pose(j)
				valid = valid and pose.is_finite() and pose.basis.determinant() > .1
			for j in 2:
				var wrist = body.get_bone_pose(7 + j * 2) * Vector3(0, -.281, 0)
				var grip = body.get_bone_pose(10) * body.HANDS[j]
				max_gap = maxf(max_gap, wrist.distance_to(grip))
			var heel = body.get_bone_pose(11).origin
			min_height = minf(min_height, heel.y)
			max_height = maxf(max_height, heel.y)
		expect(valid, ["frame", hz])
		expect(max_gap < .001, ["grip", hz, max_gap])
		expect(max_height - min_height > .09, ["stride", hz])
		expect(fired and not body.flash.visible and body.recoil == 0., ["flash", hz])
		expect(peak == 1. and body.raised == 0., ["pose", hz])
		body.position = start
		body.reset_pose(1.)
		expect(body.pace == 0. and not body.flash.visible, ["reset", hz])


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
			var expected = 26 if is_instance_valid(g.receiver) else 25
			expect(g.model.actors.actors.size() == expected, ["receiver", g.mission])
	print("DETAIL ", checks, " failures ", errors)
	if errors.is_empty():
		g.finish_recording()
	else:
		quit(1)
