extends SceneTree
## Replay identical root paths on both skeletons. Minimum planar displacement
## of either sole per tick is a proxy, not a force or pressure measurement.
var failures = []
var checks = 0


func _initialize():
	call_deferred("run")


func expect(ok, label):
	checks += 1
	if not ok and failures.size() < 10:
		failures.append(label)


func track(g, hz, speed):
	var b = g.enemies[1].body
	var modern = b.get_bone_count() == 13
	var start = Vector3(-79.7, 0., -99.78)
	var dt = 1. / hz
	b.position = g.world.floor_at(start)
	b.rotation.y = PI / 2.
	b.reset_pose(1.)
	var last = []
	var slip = 0.
	var gap = 0.
	var height = 0.
	var twist = 0.
	var contact = -1
	var contacts = 0
	for n in 4 * hz + 1:
		var t = n * dt
		b.position = g.world.floor_at(start + Vector3.RIGHT * t * speed)
		b.animate(dt, t, t * speed * 4.3, n > 0, 0.)
		var positions = []
		var movement = INF
		for i in 2:
			var calf = b.transform * b.get_bone_pose(3 + 2 * i)
			var p = calf * Vector3(0., -.422, .056)
			if modern:
				var sole = b.transform * b.get_bone_pose(11 + i)
				p = sole.origin
				gap = maxf(gap, (calf * Vector3(0., -.333, 0.)).distance_to(sole * b.gait.ANKLE))
				if i != b.gait.moving:
					var hit = g.world.impacts.ground(g.world, p + Vector3.UP, Vector3.DOWN, 2.)
					expect(not hit.is_empty(), "terrain")
					if hit:
						height = maxf(height, absf(p.y - hit.point.y))
						twist = maxf(twist, sole.basis.y.angle_to(hit.normal))
			var xy = Vector2(p.x, p.z)
			if n > 0:
				movement = minf(movement, xy.distance_to(last[i]))
			positions.append(xy)
		last = positions
		if n > 0:
			slip += movement
		if modern and b.gait.contact != -1:
			expect(contact != b.gait.contact, "alternate")
			contacts += 1
			contact = b.gait.contact
	print(
		(
			"TRACK,%d,%d,%.2f,%.6f,%d,%.6f,%.6f,%.6f"
			% [g.zone, hz, speed, slip, contacts, height, gap, twist]
		)
	)
	if not modern:
		return
	expect(gap < .001 and height < .001 and twist < .001, "fit")
	expect(slip < .004 and contacts >= int(4. * speed / .75), "steps")
	for n in 2 * hz:
		b.rotation.y = PI / 2. + PI * minf(n * dt, 1.)
		b.animate(dt, 4. + n * dt, 0., false, 1.)
	expect(b.gait.moving == -1 and b.raised == 1., "turn")
	for i in 2:
		expect(b.gait.feet[i].basis.z.dot(b.basis.z) > .85, "heading")
	var shadows = g.model.actors.contacts
	shadows.add_figure(b, 2.)
	shadows.flush()
	expect(shadows.multimesh.visible_instance_count == 3, "standing shadow")
	var pose = b.get_bone_pose(1)
	b.collapse(0.)
	expect(pose.origin.distance_to(b.get_bone_pose(1).origin) < .001, "continuity")
	for n in hz:
		b.collapse((n + 1) * dt)
		for j in b.get_bone_count():
			expect(b.get_bone_pose(j).is_finite(), "fall")
	shadows.add_figure(b, 2.)
	shadows.flush()
	expect(shadows.multimesh.visible_instance_count == 4, "ground shadow")
	shadows.add_figure(b, 17.)
	shadows.flush()
	expect(shadows.multimesh.visible_instance_count == 0, "distant shadow")
	expect(b.get_bone_pose(1).origin.y < .5 and not b.flash.visible, "settled")
	b.reset_pose(1.)
	expect(b.onset.is_empty() and b.get_bone_pose(1).origin.y > 1.3, "reset")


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
		for hz in [24, 30, 60]:
			for speed in [1.17, 2.4]:
				track(g, hz, speed)
	print("GAIT ", checks, " failures ", failures)
	if failures.is_empty():
		await g.finish_recording()
	else:
		quit(1)
