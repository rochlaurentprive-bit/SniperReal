extends "check_courier.gd"
## Isolate optical, acoustic and ballistic rules on live terrain, including
## cases in which a visible guard has already reported the player.
var plots = 0
var trials = 0
var samples = 0


func inspect_bed(k):
	var w = g.world
	var r = w.reeds
	var p = r.beds[k]
	var group = r.groups[k]
	expect(group.position == p and w.floor_at(p) == p, "anchor")
	expect(group.multimesh.instance_count == 144, "density")
	for j in 144:
		var q = group.multimesh.get_instance_transform(j).origin + p
		expect(w.floor_at(q).distance_to(q) < .001, "root height")
		expect(p.distance_to(q) < 3., "radius")
		samples += 1
	for b in w.blocks:
		expect(not b.grow(2.85).has_point(p + Vector3.UP * .65), "wall")
	for side in [Vector3.RIGHT, Vector3.BACK, Vector3.FORWARD, Vector3.LEFT]:
		place(p + side * 1.48)
		r.advance(g, .1, 0.)
		expect(r.inside, "inner")
		place(p + side * 1.72)
		r.advance(g, .1, 0.)
		expect(not r.inside, "outer")
	place(p)
	g.crouch = true
	r.advance(g, 1., 0.)
	expect(r.concealed, "usable")
	g.pos += Vector3.RIGHT * .07
	r.advance(g, .1, .02)
	expect(not r.concealed, "creep")
	var c = g.chart
	c.ratio = 1.
	expect(not c.grass_at(g, c.flat(p)), "overview")
	c.ratio = 2.
	expect(c.grass_at(g, c.flat(p)), "detail")
	expect(not c.grass_at(g, c.flat(p) + Vector2.RIGHT * 1.7), "edge")
	place(g.spawn)
	expect(c.rebuild(g, c.flat(p)), "accessible")
	expect(c.flat(p).distance_to(Vector2(c.pins[g.mission])) < 1., "destination")
	c.pins.clear()
	c.path.clear()
	r.reset()
	plots += 1


func perception(p, rate):
	var dt = 1. / rate
	var ai = g.patrol
	var e = g.enemies[0]
	var r = g.world.reeds
	ai.reset(g.enemies)
	r.reset()
	place(p)
	g.crouch = true
	g.cam.position.y = g.pos.y + 1.07
	# Find an unblocked sightline without changing the world geometry.
	var direction
	for j in 16:
		var test_dir = Vector3.FORWARD.rotated(Vector3.UP, j * TAU / 16.)
		var source = g.world.floor_at(p + test_dir * 13.)
		if g.clear_path(source + ai.EYE, g.cam.position):
			direction = test_dir
			break
	expect(direction != null, "test sightline")
	if direction == null:
		return
	e.body.position = g.world.floor_at(p + direction * 13.)
	e.body.rotation.y = atan2(-direction.x, -direction.z)
	expect(ai.sees(g, e, 0.), "plain view")
	for i in ceili(r.STILL * rate):
		r.advance(g, dt, 0.)
		expect(r.concealed == (i + 1 >= ceili(r.STILL * rate)), ["settle", rate, i])
	expect(not ai.sees(g, e, 0.), "unaware")
	expect(g.clear_path(e.body.position + ai.EYE, g.cam.position), "no armour")
	e.mode = ai.CONTACT
	expect(ai.sees(g, e, 0.), "confirmed contact")
	e.mode = ai.SEARCH
	e.confirmed = 1.
	expect(ai.sees(g, e, 0.), "fresh report")
	e.confirmed = 0.
	expect(not ai.sees(g, e, 0.), "old report")
	e.body.position = g.world.floor_at(p + direction * 8.)
	expect(ai.sees(g, e, 0.), "searching nearby")
	e.mode = ai.ROUTINE
	expect(not ai.sees(g, e, 0.), "routine at eight")
	e.body.position = g.world.floor_at(p + direction * 5.)
	expect(ai.sees(g, e, 0.), "close")
	ai.noise(g, p, 15., 3.)
	expect(e.mode == ai.SEARCH and ai.heard > 0, "hearing")
	e.body.position = g.world.floor_at(p + direction * 13.)
	g.controls.lean.side = 1
	r.advance(g, dt, 0.)
	expect(not r.concealed and r.rest == 0., "leaning")
	g.controls.lean.reset(g)
	r.advance(g, 1., 0.)
	r.advance(g, dt, 1.6)
	expect(not r.concealed and ai.sees(g, e, 1.6), "movement")
	r.advance(g, 1., 0.)
	g.crouch = false
	r.advance(g, dt, 0.)
	expect(not r.concealed, "standing")
	g.crouch = true
	r.advance(g, 1., 0.)
	r.reveal()
	for j in rate * 3 - 1:
		r.advance(g, dt, 0.)
		expect(r.rest == 0. and not r.concealed, "shot")
	for j in rate:
		r.advance(g, dt, 0.)
	expect(r.concealed, "recovered")
	r.reset()
	e.body.position = e.start
	trials += 1


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for zone in 5:
		start(zone * 5)
		var r = g.world.reeds
		expect(r.beds.size() == 20 and r.groups.size() == 20, "four per site")
		print(
			"REGION ",
			zone,
			" beds ",
			r.beds.size(),
			" triangles ",
			r.groups[0].multimesh.mesh.get_faces().size() / 3
		)
		for k in r.beds.size():
			inspect_bed(k)
		for simple in [false, true]:
			g.economy = simple
			g.quality()
			for k in r.beds.size():
				expect(
					r.groups[k].multimesh.visible_instance_count == (72 if simple else -1),
					"quality"
				)
				perception(r.beds[k], [10, 24, 30, 60, 120][k % 5])
		g.deploy()
		g.change("play")
		place(r.beds[0])
		g.crouch = true
		for j in 20:
			g._process(1. / 24.)
		expect(r.concealed, "loop")
		g.shoot()
		expect(g.shots == 1 and not r.concealed and r.exposed == 3., "real shot")
		g.change("pause")
		for j in 10:
			g._process(.1)
		expect(r.exposed == 3., "pause")
		g.change("play")
		g.deploy()
		expect(not r.inside and not r.concealed and r.exposed == 0. and not r.seen, "deployment")
		if DisplayServer.get_name() == "headless":
			await process_frame
		else:
			# Let the compatibility renderer finish its environment passes
			# before the next region frees the current sky.
			for frame in 4:
				await RenderingServer.frame_post_draw
	print(
		"REEDS ",
		checks,
		" checks, ",
		plots,
		" beds, ",
		samples,
		" roots, ",
		trials,
		" trials, issues ",
		issues
	)
	await g.finish_recording(0 if issues.is_empty() else 1)
