extends "check_courier.gd"
## Controlled trajectories near every post. The player stays outside
## perception to isolate the evidence supplied to each guard.
const Reflex = preload("res://disperse.gd")
var guarded = 0
var runs = 0
var dist_max = 0.
var arm_gap = 0.
var ai


func isolated(site):
	var e = g.enemies[site * 3]
	for b in g.enemies:
		b.alive = b == e
		b.fall = 1.
		b.body.position = b.start
	ai.reset(g.enemies)
	return e


func launch(e, shift = .87):
	var q = e.body.position + Vector3(shift, 1.21, 0)
	Reflex.passing(ai, g, q + Vector3.BACK * 7., q + Vector3.FORWARD * 3.)


func exclusions():
	var e = isolated(0)
	var q = e.start + Vector3(.76, 1.22, 0.)
	var a = q + Vector3.BACK * 7.
	Reflex.passing(ai, g, a, q + Vector3.BACK * .2)
	launch(e, 3.)
	var wall = AABB(q + Vector3(-.25, -1., 1.3), Vector3(.5, 2., .4))
	g.world.blocks.append(wall)
	launch(e)
	g.world.blocks.pop_back()
	g.world.blocks.append(AABB(q + Vector3(-.46, -1., -.33), Vector3(.09, 2., .7)))
	launch(e)
	g.world.blocks.pop_back()
	e.alive = false
	launch(e)
	expect(ai.startles == 0, "end, distance, barriers and dead")
	e.alive = true
	launch(e)
	var route = e.path.duplicate()
	launch(e, -1.)
	expect(ai.startles == 1 and route == e.path and e.shield == Reflex.DUCK, "repeat")
	e = isolated(0)
	e.mode = ai.CONTACT
	e.next = .02
	launch(e)
	expect(e.mode == ai.CONTACT and e.shield > 0. and e.task == ai.NONE, "preserve contact")
	ai.notice(g, e, .1, 0.)
	expect(e.next == .02 and e.mode == ai.CONTACT and e.body.recoil == 0., "interrupt shot")
	e = isolated(0)
	e.confirmed = 2.
	launch(e)
	expect(e.task == ai.NONE and e.shield > 0., "confirmation priority")
	e = isolated(0)
	ai.investigate(e, e.start + Vector3(12, 0, 1), 8.)
	var report = e.memory
	launch(e)
	expect(e.follow_up and e.memory == report, "prior report")
	for i in 59:
		ai.notice(g, e, .1, 0.)
	expect(e.task == ai.NONE and e.mode == ai.SEARCH and e.memory == report, "revisit")
	e = isolated(0)
	launch(e)
	place(e.start + Vector3.BACK * 8.)
	for i in 11:
		ai.notice(g, e, .1, 0.)
	expect(e.mode == ai.CURIOUS and e.meter > 0. and e.task == ai.NONE, "visual override")
	e = isolated(0)
	e.body.position = g.world.floor_at(Vector3(83., 0., 68.))
	launch(e)
	expect(
		not e.protected and e.shelter.distance_to(e.body.position) > 1. and not e.path.is_empty(),
		"open ground"
	)
	e = isolated(0)
	expect(
		e.task == ai.NONE and e.resolve == 0. and e.body.brace == 0. and ai.startles == 0, "reset"
	)


func replay_path(site, hz, side):
	var e = isolated(site)
	place(Vector3(176. * side, 0., 171.))
	g.elapsed = 0.
	var dt = 1. / hz
	launch(e)
	var path = []
	var maximum = 0.
	var peak = 0.
	var reached = false
	var memory = e.memory
	var target = e.shelter
	expect(e.task == ai.EVADE and not e.follow_up and memory.distance_to(e.start) < 2., "localised")
	for i in ceili(hz * 6.):
		g.elapsed += dt
		var before = e.body.position
		ai.step(g, dt, 0.)
		var b = e.body
		var step_ = before.distance_to(b.position)
		peak = maxf(peak, absf(b.brace))
		maximum = maxf(maximum, b.drop_height())
		path.append(b.transform)
		expect(step_ <= dt * 3.65 + .002, "bounded speed")
		expect(e.memory == memory and ai.contacts == 0 and g.hp == 100., "no tracking")
		if b.brace != 0.:
			var wrist = b.get_bone_pose(7) * Vector3(0, -.281, 0)
			var stock = b.get_bone_pose(10) * b.HANDS[0]
			arm_gap = maxf(arm_gap, wrist.distance_to(stock))
		if e.phase == 2 and e.task == ai.EVADE and e.protected:
			reached = true
			expect(target.distance_to(b.position) < .055, "arrival")
	if reached:
		guarded += 1
		var low = target + Vector3.UP * .68
		expect(not g.clear_path(low, low - e.incoming * 4.5), "solid")
	runs += 1
	dist_max = maxf(dist_max, e.start.distance_to(target))
	expect(peak > .97 and maximum > .4 and maximum <= .496, "pose")
	expect(
		not ai.scattering and e.task == ai.NONE and e.mode in [ai.RETURNING, ai.ROUTINE], "release"
	)
	return path


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	g.testing = true
	for z in 5:
		start(z * 5)
		ai = g.patrol
		place(Vector3(176., 0., 171.))
		exclusions()
		for site in 5:
			for hz in [10, 24, 30, 60, 90]:
				var a = replay_path(site, hz, 1.)
				var b = replay_path(site, hz, -1.)
				expect(a == b, "hidden player moved")
		print(
			"REGION ",
			z,
			" shelters ",
			guarded,
			" runs ",
			runs,
			" arm ",
			arm_gap,
			" issues ",
			issues
		)
		await process_frame
	expect(guarded == runs and dist_max <= Reflex.MAX_TRAVEL, "coverage")
	expect(arm_gap < .00001, "hand contact")
	print(
		"DISPERSE ",
		checks,
		" trials ",
		runs,
		" shelters ",
		guarded,
		" limit ",
		dist_max,
		" arm ",
		arm_gap,
		" issues ",
		issues
	)
	await g.finish_recording(int(not issues.is_empty()))
