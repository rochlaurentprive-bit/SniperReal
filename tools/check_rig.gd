extends SceneTree
## Collision-free test of presentation clocks, independent of campaign AI.
var checks = 0
var issues = []
var peak_gap = 0.
var grips = 0
var samples = 0
var peak_drift = 0.


func check(ok, reason):
	checks += 1
	if not ok and issues.size() < 12:
		issues.append(reason)


func _initialize():
	call_deferred("run")


func inspect_mesh(parts):
	var total = 0
	for name_ in parts:
		var mesh = parts[name_]
		check(mesh.get_surface_count() == 1, [name_, "surfaces"])
		var arrays = mesh.surface_get_arrays(0)
		var tags = arrays[Mesh.ARRAY_TEX_UV2]
		var digits = {}
		var finishes = {}
		for tag in tags:
			finishes[roundi(tag.x)] = true
			digits[roundi(tag.y)] = true
		check(tags.size() == arrays[Mesh.ARRAY_VERTEX].size(), name_)
		check(digits.size() == (6 if name_ == "grip" else 1), [name_, "rig", digits])
		check(finishes.has(10) == (name_ == "barrel"), [name_, "lens"])
		total += arrays[Mesh.ARRAY_INDEX].size() / 3
	print("GEOMETRY ", parts.size(), " meshes ", total, " triangles")
	return total


func cycle(g, rate):
	var gun = g.gun
	gun.reset()
	gun.ammo = 4
	var dt = 1. / rate
	var cases = 0
	var first = Vector3.ZERO
	var initial = Transform3D.IDENTITY
	var max_spread = 0.
	var smoke = Transform3D.IDENTITY
	for i in range(1, ceili(rate * gun.CYCLE)):
		var t = i * dt
		g.cam.rotation = Vector3(.33 * sin(7. * t), t * .95, .06 * sin(5. * t))
		g.cam.position = g.spawn + Vector3(t * .63, 1.65, .2 * sin(t * 3.))
		gun.pose(t, maxf(0., 1. - t * 3.4), 0., gun.CYCLE - t, 0., 0., 0.)
		max_spread = maxf(max_spread, gun.gesture.x)
		if i == 1:
			smoke = gun.plume.global_transform
		if gun.plume.visible:
			check(gun.plume.global_transform.is_equal_approx(smoke), "muzzle drift")
		if t > .445 and t < .64:
			check(gun.chamber.visible == (gun.action.position.z > -.033 + .094 * .31), "feed")
			check(
				gun.glove.position.distance_to(gun.action.transform * gun.LEVER) < .0001, "contact"
			)
		if gun.spent.visible:
			if cases == 0:
				initial = gun.spent.global_transform
				first = gun.spent.global_position
			var age = t - .52
			var expected = (
				gun.launch * Vector3(.028 + 1.43 * age, .02 + 1.02 * age, -.127 + .26 * age)
			)
			expected.y -= 4.905 * age * age
			check(gun.spent.global_position.distance_to(expected) < .00005, "gravity")
			# Reorient and move the camera without advancing time.
			var at = gun.spent.global_transform
			g.cam.rotate_y(.31)
			g.cam.position.x += .25
			check(at.is_equal_approx(gun.spent.global_transform), "rotation")
			peak_drift = maxf(peak_drift, at.origin.distance_to(gun.spent.global_position))
			cases += 1
			samples += 1
			if cases > 1:
				check(not gun.spent.global_basis.is_equal_approx(initial.basis), "spin")
				check(gun.spent.global_position.distance_to(first) > .001, "motion")
	check(cases > 2 and max_spread > .6, ["reach", rate, cases, max_spread])
	gun.reset()
	check(not gun.spent.visible and not gun.chamber.visible and not gun.plume.visible, "reset")


func load_rounds(g, rate, count):
	var gun = g.gun
	var length_ = gun.READY + count * gun.FEED + gun.SHUT
	var shown = 0
	var visible = false
	for i in range(1, ceili(rate * length_)):
		var t = float(i) / rate
		gun.pose(t, 0., 0., 0., t, length_ - t, length_)
		if gun.round_in.visible:
			var gap = gun.round_in.position.distance_to(gun.glove.transform * gun.PINCH)
			peak_gap = maxf(peak_gap, gap)
			check(gap < .0001, ["pinch", rate, t, gap])
			check(gun.gesture.y > .5, "pinch weight")
			grips += 1
			if not visible:
				shown += 1
		visible = gun.round_in.visible
	check(shown == count, ["rounds", rate, shown, count])
	gun.reset()


func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for z in 5:
		g.change("menu")
		g.mission = z * 5
		g.setup()
		g.deploy()
		g.change("play")
		if z == 0:
			var full = inspect_mesh(g.gun.PARTS)
			var lite = inspect_mesh(g.gun.LIGHT)
			check(lite < full * .4, "budget")
		check(
			g.gun.paint.get_shader_parameter("sky_map") == g.world.sky.sky_material.panorama, "sky"
		)
		for simple in [true, false]:
			g.gun.pose(.5, 0., 0., g.gun.CYCLE - .5, 0., 0., 0.)
			g.economy = simple
			var prior = g.gun.glove.transform
			g.quality()
			check(g.gun.glove.transform == prior, "quality continuity")
			for n in g.gun.get_children():
				if n.has_meta("part"):
					var key = n.get_meta("part")
					check(n.mesh == (g.gun.LIGHT[key] if simple else g.gun.PARTS[key]), key)
			check(
				(
					g.gun.paint.get_shader_parameter("simple") == simple
					and g.gun.vapour.get_shader_parameter("simple") == simple
				),
				"quality"
			)
		for rate in [10, 24, 30, 60, 90]:
			cycle(g, rate)
			for count in range(1, 6):
				load_rounds(g, rate, count)
	print(
		"RIG ",
		checks,
		" grips ",
		grips,
		" max gap ",
		peak_gap,
		" ejection ",
		samples,
		" drift ",
		peak_drift,
		" issues ",
		issues
	)
	if issues.is_empty():
		await g.finish_recording()
	else:
		quit(1)
