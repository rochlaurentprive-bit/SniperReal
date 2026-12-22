extends SceneTree
## Isolate visual discovery, sound relay, pose and priority using the real five
## maps and guards. Barriers added by this fixture never enter the route grid.
var g
var ai
var lead
var partner
var fallen
var checks = 0
var issues = []
var signals = 0
var stops = 0
var scans = 0
var max_gap = 0.
var max_drop = 0.


func _initialize():
	call_deferred("run")


func check(ok, label):
	checks += 1
	if not ok and issues.size() < 15:
		issues.append([g.zone, label])


func reset():
	g.deploy()
	g.change("play")
	lead = g.enemies[0]
	fallen = g.enemies[1]
	partner = g.enemies[2]
	ai = g.patrol
	check(ai.reports == 0 and not ai.discovery and not fallen.reported, "reset")
	check(lead.body.squat == 0. and lead.body.signal_arm == 0., "pose reset")
	fallen.alive = false
	fallen.fall = 1.
	g.downs = 1
	partner.body.rotation.y = PI
	g.cam.position = g.pos + Vector3.UP * 1.65


func occlusion():
	reset()
	fallen.fall = .96
	ai.discover(g, .1)
	check(ai.reports == 0, "fall not over")
	fallen.fall = 1.
	lead.body.rotation.y = PI
	ai.discover(g, .1)
	check(ai.reports == 0, "behind")
	lead.body.rotation.y = 0.
	var original = fallen.body.position
	fallen.body.position = lead.body.position + Vector3.BACK * 19.
	ai.discover(g, .1)
	check(ai.reports == 0, "range")
	fallen.body.position = original
	g.world.blocks.append(AABB(Vector3(-4, -5, 10), Vector3(8, 12, .5)))
	ai.discover(g, .1)
	check(ai.reports == 0, "behind a wall")
	g.world.blocks.pop_back()
	g.world.blocks.append(AABB(Vector3(-4, -5, 1), Vector3(8, 12, .5)))
	ai.discover(g, .1)
	check(ai.reports == 1 and lead.task == ai.EXAMINE, "uncovered")
	check(partner.task == ai.NONE, "muffled")
	g.world.blocks.pop_back()
	check(ai.divert(g, lead.body.position, 4.) == 0, "ignore decoy")
	ai.noise(g, lead.body.position, 4., 6.)
	check(lead.task == ai.NONE and lead.mode == ai.SEARCH, "sound priority")
	reset()
	ai.discover(g, .1)
	g.pos = g.world.floor_at(Vector3(0, 0, 12))
	g.cam.position = g.pos + Vector3.UP * 1.65
	for i in 12:
		ai.notice(g, lead, .1, 0.)
	check(lead.mode == ai.CONTACT and lead.task == ai.NONE, "contact priority")
	check(partner.memory == g.pos and partner.task == ai.NONE, "new report")
	reset()
	lead.confirmed = 2.
	ai.discover(g, .1)
	check(ai.reports == 0, "confirmed contact")
	lead.confirmed = 0.
	partner.body.position = original - Vector3.BACK * 3.
	partner.body.rotation.y = 0.
	ai.discover(g, .1)
	check(partner.task == ai.EXAMINE and lead.task == ai.COVER, "nearest witness")


func play(hz):
	reset()
	var dt = 1. / hz
	var wave = false
	var bent = false
	var sweep = false
	var old = lead.body.position
	for i in hz * 9:
		ai.step(g, dt, 0.)
		var b = lead.body
		if i == 0:
			check(ai.discovery and not ai.diverted and ai.status == ai.SEARCH, "status")
			check(
				partner.task == ai.COVER and partner.memory == old,
				["relay", partner.task, partner.memory, old]
			)
			check(g.enemies[3].mode == ai.ROUTINE, "distant post")
		check(ai.reports == 1 and ai.contacts == 0 and g.hp == 100., "no fire")
		check(b.position.distance_to(old) < 2.7 * dt, "speed")
		old = b.position
		if lead.task == ai.EXAMINE:
			check(lead.memory == fallen.body.position and lead.memory != g.pos, "memory")
			var right = b.get_bone_pose(7) * Vector3(0, -.281, 0)
			var gap = right.distance_to(b.get_bone_pose(10) * b.HANDS[0])
			max_gap = maxf(max_gap, gap)
			check(gap < .001, "grip")
			if b.signal_arm > .99:
				wave = true
				var hand = b.get_bone_pose(9) * Vector3(0, -.281, 0)
				check(hand.y > b.get_bone_pose(1).origin.y + .24, "signal height")
			if b.squat > .99:
				bent = true
				check(b.position.distance_to(lead.memory) < 2., "near body")
				max_drop = maxf(max_drop, b.drop_height())
			if lead.inspect > 2. and absf(b.rotation.y) > 1.1:
				sweep = true
		if i == hz * 2:
			g.change("pause")
			var t = lead.timer
			g.tick(.1)
			check(t == lead.timer and old == b.position, "pause")
			g.change("play")
	if wave:
		signals += 1
	if bent:
		stops += 1
	if sweep:
		scans += 1
	check(wave and bent and sweep, ["sequence", hz, wave, bent, sweep])
	check(lead.task == ai.NONE and not ai.discovery and lead.mode == ai.RETURNING, "return")
	for j in hz * 11:
		ai.notice(g, lead, dt, 0.)
	check(lead.mode == ai.ROUTINE and lead.body.position.distance_to(lead.start) < .91, "home")
	ai.discover(g, .1)
	check(ai.reports == 1 and lead.task == ai.NONE, "single report")


func contrast():
	# Actual deployment, shot, cover clock and sight lines. Only the firing time changes.
	for frame in [30, 76]:
		g.deploy()
		g.change("play")
		g.crouch = true
		for i in frame:
			g.tick(1. / 24.)
		g.cam.look_at(g.enemies[1].body.position + Vector3.UP * 1.13)
		g.shoot()
		check(g.downs == 1 and not g.enemies[1].alive, "shot")
		for i in 55:
			g.tick(1. / 24.)
		if frame == 30:
			check(g.barrage.masked_shots == 0 and ai.heard > 0 and ai.reports == 0, "audible")
		else:
			check(g.barrage.masked_shots == 1 and ai.heard == 0 and ai.reports == 1, "masked")
			check(ai.contacts == 0 and g.hp == 100., "unseen")
		print(
			"CONTRAST frame ",
			frame,
			" heard ",
			ai.heard,
			" reports ",
			ai.reports,
			" contacts ",
			ai.contacts
		)


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	g.testing = true
	for zone in 5:
		g.change("menu")
		g.mission = zone * 5
		g.setup()
		g.change("play")
		occlusion()
		if zone == 0:
			contrast()
		for hz in [10, 24, 30, 60]:
			play(hz)
		await process_frame
	print(
		"WITNESS ",
		checks,
		" checks, signals ",
		signals,
		" stops ",
		stops,
		" scans ",
		scans,
		" grip ",
		max_gap,
		" drop ",
		max_drop,
		" errors ",
		issues
	)
	await g.finish_recording(0 if issues.is_empty() else 1)
