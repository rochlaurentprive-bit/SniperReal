extends "check_courier.gd"
## Tests place the player at controlled checkpoints. The release and the win are
## performed by the real timers and extraction rules, including the escort gate.
var paths = 0
var seconds = 0.
var frames = 0
var pad_input = preload("res://check_controls.gd").new()


func arrive():
	var p = g.dispatch
	g.pos = g.world.floor_at(p.spot + p.approach * 1.47)
	g.crouch = true
	g.cam.position = g.pos + Vector3.UP * 1.07
	g.cam.look_at(p.spot + Vector3.UP * .76)
	g.pitch = g.cam.rotation.x
	g.yaw = g.cam.rotation.y


func release_bird(rate):
	var p = g.dispatch
	arrive()
	var dt = 1. / rate
	for i in int(rate * .55):
		p.tick(g, dt, 0.)
	expect(p.progress > .3 and not p.sent, "approach")
	p.tick(g, dt, 1.)
	expect(p.progress == 0., "movement")
	g.crouch = false
	p.tick(g, dt, 0.)
	expect(p.progress == 0., "standing")
	g.crouch = true
	g.scope = true
	p.tick(g, dt, 0.)
	expect(p.progress == 0., "scope")
	g.scope = false
	g.cam.rotate_y(PI)
	p.tick(g, dt, 0.)
	expect(p.progress == 0., "facing")
	arrive()
	for i in ceili(p.HOLD * rate):
		p.tick(g, dt, 0.)
		expect(p.sent == (i == ceili(p.HOLD * rate) - 1), ["timer", i, rate, p.progress])
	expect(p.sent and not p.earned, "sent")
	g.action("map")
	var at = p.age
	g._process(.1)
	expect(p.age == at and g.chart.active, "map")
	g.action("resume")
	g.change("pause")
	g._process(.1)
	expect(p.age == at, "pause")
	g.change("play")
	for n in rate * 6 + 2:
		var old = p.rig.bird.global_position
		p.tick(g, dt, 0.)
		var bird = p.rig.bird
		expect(bird.global_position.is_finite() and bird.position.y >= .66, "finite")
		if bird.visible:
			expect(bird.global_position.distance_to(old) < 36. * dt, "flight continuity")
			expect(g.clear_path(old, bird.global_position), ["airspace", n, old])
		frames += 1
	expect(not p.rig.bird.visible and p.rig.lid.rotation.x < -1.9, "departure")
	seconds += p.age


func exit_post():
	g.stage = g.route.size() - 1
	place(g.target())
	g.patrol.status = g.patrol.ROUTINE
	if g.courier.body:
		g.courier.mode = g.courier.FOLLOW
		g.objectives(4.1)
		expect(g.state == "play" and not g.dispatch.earned, "companion not ready")
		g.courier.mode = g.courier.HOLD
	g.objectives(4.1)
	expect(g.state == "win", "exit")


func path(grid, a, b, note):
	var cells = grid.get_id_path(g.cell(a), g.cell(b))
	expect(not cells.is_empty(), note)
	paths += 1
	var points = []
	for i in cells.size():
		if i > 0 and i + 1 < cells.size() and cells[i] - cells[i - 1] == cells[i + 1] - cells[i]:
			continue
		points.append([cells[i].x, cells[i].y])
	return points


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	var p = g.dispatch
	var dir = OS.get_environment("CAPTURE_DIR")
	var routes = []
	var csv
	if dir != "":
		csv = FileAccess.open(dir.path_join("postes.csv"), FileAccess.WRITE)
		csv.store_line(
			"Mission,Région,Panier X,Panier Z,Départ X,Départ Z,Passage X,Passage Z,Débloque"
		)
	var test = ConfigFile.new()
	test.set_value("campagne", "colombiers", [-1, 2, 2, 25, "4", 6.4])
	g.record.read(test)
	expect(g.record.letters == [2], "filter")
	g.record.read(ConfigFile.new())
	expect(g.record.letters.is_empty(), "legacy")
	var grid
	for i in 25:
		if i % 5 == 0:
			g.record.letters.clear()
		start(i)
		if i % 5 == 0:
			grid = g.navigation_grid(.55)
			grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		expect(p.previous(p.following(i)) == i and int(p.following(i) / 5) == g.zone, "cycle")
		expect(p.normal == g.spawn and p.normal.distance_to(p.flank) > 36., "start")
		expect(p.open(g.world, p.spot, 1.6) and p.open(g.world, p.flank, 1.6), "clearing")
		routes.append(
			[path(grid, p.normal, p.spot, "basket"), path(grid, p.flank, p.spot, "alternate")]
		)
		path(grid, p.flank, p.normal, "original route")
		if csv:
			csv.store_csv_line(
				[
					str(i + 1),
					g.Campaign.REGIONS[g.zone],
					str(p.spot.x),
					str(p.spot.z),
					str(p.normal.x),
					str(p.normal.z),
					str(p.flank.x),
					str(p.flank.z),
					str(p.following(i) + 1)
				]
			)
		release_bird([10, 24, 30, 60, 90][i % 5])
		expect(i not in g.record.letters, "premature reward")
		g.change("lost")
		g.action("accept")
		g.change("play")
		expect(
			not p.sent and p.age == 0. and i not in g.record.letters and p.rig.bird.visible, "retry"
		)
		arrive()
		for n in 30:
			g.dispatch.tick(g, 1. / 24., 0.)
		exit_post()
		expect(p.earned and p.allowed(g, p.following(i)), "unlock")
		var before = g.record.letters.duplicate()
		var profile = ConfigFile.new()
		g.store_progress(profile)
		var copy = ConfigFile.new()
		expect(copy.parse(profile.encode_to_text()) == OK, "encode")
		g.record.read(copy)
		expect(before == g.record.letters, "load")
		p.finish(g)
		expect(before == g.record.letters, "no duplicate")
		g.change("menu")
		g.mission = p.following(i)
		g.setup()
		pad_input.button(g, 3, JOY_BUTTON_RIGHT_STICK)
		expect(g.spawn == p.flank and p.selected == g.mission, "R3")
		g.deploy()
		g.change("play")
		expect(
			g.pos == p.flank and g.cam.position.distance_to(p.flank + Vector3.UP * 1.65) < .05,
			"arrival"
		)
		if g.record.has_agent(g.mission):
			expect(g.courier.body != null and g.courier.distance <= 8., "escort")
		for n in 48:
			g._process(1. / 24.)
		expect(g.patrol.contacts == 0 and g.hp == 100., ["safe", g.pos])
		g.action("restart")
		expect(g.spawn == p.flank and g.pos == p.flank, "restart")
		g.change("menu")
		g.setup()
		g.action("passage")
		expect(g.spawn == p.normal and g.pos == p.normal, "original")
		print("POST ", i + 1, " issues ", issues.size())
		await process_frame
	if csv:
		csv.close()
		var output = FileAccess.open(dir.path_join("chemins.json"), FileAccess.WRITE)
		output.store_line(JSON.stringify(routes))
		output.close()
	print("POSTAL ", checks, " checks, ", paths, " paths, ", frames, " ticks, issues ", issues)
	await g.finish_recording(0 if issues.is_empty() else 1)
