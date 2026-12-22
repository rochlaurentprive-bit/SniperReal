extends "check_partial.gd"
## Reuse X, R with keyboard repeat and emulated touch from the partial reload test.


func check_card(dial):
	var xyz = dial.finish.get_shader_parameter("angles")
	expect(absf(angle_difference(xyz.x, -g.yaw)) < .00001, "heading")
	expect(is_equal_approx(xyz.z, 1.), "raised")
	var wanted = g.chart.flat(g.target()) - g.chart.flat(g.pos)
	expect(not dial.personal and absf(wanted.length() - dial.distance) < .001, "objective")
	expect(
		absf(angle_difference(xyz.y, Vector2.UP.angle_to(wanted) + g.yaw)) < .00001,
		"objective bearing"
	)
	var here = Vector2i(g.chart.flat(g.pos).round())
	for axis in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
		g.chart.pins[g.mission] = here + 28 * axis
		advance(.01)
		xyz = dial.finish.get_shader_parameter("angles")
		var to = Vector2(here + 28 * axis) - g.chart.flat(g.pos)
		expect(dial.personal and absf(dial.distance - to.length()) < .001, "pin")
		expect(
			absf(angle_difference(xyz.y, Vector2.UP.angle_to(to) + g.yaw)) < .00001, "pin bearing"
		)
		# Case centre and vertical index in eye space. This also catches a
		# swapped local axis when adjusting sleeve orientation.
		var frame = g.gun.transform * dial.grip.transform * dial.transform
		var center = frame * dial.CENTRE
		var up = frame.basis * Vector3(-cos(dial.CANT), 0, -sin(dial.CANT))
		expect(center.z < -.16 and center.z > -.21 and absf(center.x) < .035, "eye")
		expect(up.y > .90 and absf(up.x) < .05 and frame.basis.y.z > .93, "orientation")
	g.chart.pins.erase(g.mission)
	advance(.01)


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for zone in 5:
		start(zone * 5)
		g.elapsed = 1.
		var dial = g.gun.compass
		expect(dial.mesh.get_surface_count() == 1, "single draw")
		expect(
			dial.finish.get_shader_parameter("sky_map") == g.world.weather.panorama, "environment"
		)
		for device in 3:
			for fps in [10, 24, 60, 120]:
				var dt = 1. / fps
				g.yaw = [-TAU - .02, 0., PI * .5, 3. * TAU + .01][[10, 24, 60, 120].find(fps)]
				press(device)
				expect(g.hud.feed_prompt() == "RANGER", "open")
				for i in ceili(fps * .6):
					advance(dt)
					expect(
						dial.grip.transform.is_finite() and g.gun.transform.is_finite(), "finite"
					)
				check_card(dial)
				var before = dial.grip.transform
				g.economy = not g.economy
				g.quality()
				expect(
					(
						dial.grip.transform == before
						and dial.finish.get_shader_parameter("simple") == g.economy
					),
					"quality"
				)
				press(device)
				for i in ceili(fps * .4):
					advance(dt)
				expect(
					dial.progress == 0. and dial.grip.transform == Transform3D.IDENTITY, "return"
				)
				expect(
					(
						g.hud.feed_prompt() == "BOUSSOLE"
						and g.mag == 5
						and g.reserve == 30
						and g.shots == 0
					),
					"inventory"
				)
		press(0)
		advance(.6)
		var left = dial.timer
		g.chart.open(g)
		g.tick(.1)
		expect(left == dial.timer and dial.progress == 1., "suspended")
		g.change("play")
		for i in 56:
			advance(.1)
		expect(dial.progress == 0. and dial.timer == 0., "timeout")
		press(0)
		advance(.6)
		g.scope = true
		advance(.16)
		expect(
			dial.progress == 0. and g.scope and dial.grip.transform == Transform3D.IDENTITY, "aim"
		)
		press(0)
		expect(dial.timer == 0., "optical guard")
		g.scope = false
		advance(.3)
		press(0)
		advance(.6)
		g.present_weapon(.4, 6.6)
		expect(dial.progress == 0., "sprint")
		press(0)
		advance(.6)
		g.shoot()
		advance(.16)
		expect(g.shots == 1 and g.mag == 4 and dial.progress == 0., "shot")
		press(0)
		expect(g.reload_pending, "queue")
		for i in 35:
			advance(.1)
		expect(
			g.mag == 5 and g.reserve == 29 and not g.reload_pending and dial.timer == 0., "reload"
		)
		press(0)
		advance(.4)
		g.gun.reset()
		expect(dial.timer == 0. and dial.grip.transform == Transform3D.IDENTITY, "reset")
		await process_frame
	print("WRIST TEST ", checks, " issues ", issues)
	await g.finish_recording(int(not issues.is_empty()))
