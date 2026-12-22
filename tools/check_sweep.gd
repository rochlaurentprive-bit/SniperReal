extends SceneTree
## Confirm visibility first, then replay two different silent escapes.
## Every guard transform must agree even when the unseen player changes sides.
const Sweep = preload("res://sweep.gd")
var g
var issues = []
var checks = 0
var frames = 0


func _initialize():
	call_deferred("run")


func expect(ok, reason):
	checks += 1
	if not ok and issues.size() < 12:
		issues.append([g.mission, reason])


func place(point):
	g.pos = g.world.floor_at(point)
	g.cam.position = g.pos + Vector3.UP * 1.65


func start(hz, side):
	g.change("menu")
	g.setup()
	g.deploy()
	g.change("play")
	var ai = g.patrol
	var lead = g.enemies[0]
	expect(not ai.sweeping and not ai.sweeps and not lead.tracked and not lead.sweep, "reset")
	for n in hz:
		place(Vector3(side * 1.25 * n / hz, 0, 19))
		ai.notice(g, lead, 1. / hz, 1.25)
	expect(lead.mode == ai.CONTACT and lead.trend.x * side > 1.1, "track")
	return lead


func escape(hz, side, hide):
	var a = start(hz, side)
	var ai = g.patrol
	var last = a.memory
	var dt = 1. / hz
	place(Vector3(hide * 184., 0, 180))
	ai.step(g, dt, 0.)
	var b = g.enemies[1]
	var c = g.enemies[2]
	if c.sweep == Sweep.FLANK:
		b = g.enemies[2]
		c = g.enemies[1]
	expect(ai.sweeps == 1 and ai.sweeping and ai.status == ai.SEARCH, "order")
	expect(a.sweep == Sweep.LEAD and b.sweep == Sweep.FLANK and c.sweep == Sweep.HOLD, "formation")
	expect((b.probe.x - last.x) * side > 4. and b.scan_side == side, "direction")
	expect(a.body.signalling and g.enemies[3].sweep == Sweep.OFF, "signal")
	var lookout = c.body.position
	var trace = []
	for n in hz * 6 - 2:
		g.elapsed += dt
		ai.step(g, dt, 0.)
		frames += 1
		for e in [a, b, c]:
			expect(e.memory == last and not e.tracked and e.mode == ai.SEARCH, "hidden")
			trace.append(e.body.transform)
		expect(c.body.position == lookout and g.hp == 100 and ai.contacts == 1, "cover")
		if n == hz * 2:
			expect(c.body.squat > .8 and a.body.signal_arm < .1, "pose")
			expect(ai.level > .5 and ai.level < .8, "remaining")
	expect(
		a.body.position.distance_to(a.start) > 6 and b.body.position.distance_to(b.start) > 4,
		["advance", a.body.position, b.body.position]
	)
	for n in hz * 13:
		for e in [a, b, c]:
			ai.notice(g, e, dt, 0.)
	for e in [a, b, c]:
		expect(e.mode == ai.ROUTINE and e.sweep == Sweep.OFF, "return")
	return trace


func interrupt():
	var a = start(24, 1.)
	var ai = g.patrol
	var b = g.enemies[1]
	var c = g.enemies[2]
	place(Vector3(180, 0, 180))
	b.alive = false
	c.body.position = a.body.position + Vector3(29, 0, 0)
	ai.notice(g, a, .04, 0.)
	expect(a.sweep == Sweep.LEAD and b.sweep == Sweep.OFF and c.sweep == Sweep.OFF, "isolated")
	place(Vector3(0, 0, 18))
	ai.notice(g, a, .1, 0.)
	expect(
		a.mode == ai.CONTACT and not a.sweep and a.tracked and a.trend.is_zero_approx(), "reacquire"
	)
	place(Vector3(180, 0, 180))
	ai.notice(g, a, .1, 0.)
	for i in 24:
		ai.notice(g, a, .1, 0.)
	var sound = a.body.position + Vector3(1, 0, 0)
	ai.noise(g, sound, 8., 3.)
	expect(not a.sweep and a.memory.distance_to(sound) < .3 and a.timer >= 3., "sound")
	a = start(24, -1.)
	b = g.enemies[1]
	b.mode = ai.CONTACT
	b.meter = 1.
	b.memory = a.memory
	place(Vector3(180, 0, 180))
	ai.notice(g, a, .1, 0.)
	expect(not ai.sweeps and not a.sweep, "wait for second contact")
	ai.notice(g, b, .1, 0.)
	expect(ai.sweeps == 1 and b.sweep == Sweep.LEAD, "last witness")


func barricades():
	var ai = g.patrol
	var guard = g.enemies[1]
	guard.body.position = g.world.floor_at(Vector3(4, 0, 14))
	var goal = g.world.floor_at(Vector3(4, 0, 31))
	ai.route(g, guard, goal)
	for n in 300:
		if not ai.move(g, guard, 1. / 24., 2.66):
			break
		var point = guard.body.position
		if point.z >= 17 and point.z <= 28:
			expect(absf(point.x - 4.) > 1., "steel detour")
	expect(guard.body.position.distance_to(goal) < .2, "steel arrival")
	place(Vector3(4, 0, 16))
	for i in 16:
		g.move_player(Vector3.BACK, .16)
	expect(g.pos.z < 17, "player collision")
	expect(
		not g.clear_path(Vector3(4, g.pos.y + .64, 16), Vector3(4, g.pos.y + .64, 19)),
		"low barrier"
	)


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for i in 25:
		g.mission = i
		var hz = [10, 24, 30, 60, 90][i % 5]
		var side = 1. if i % 2 == 0 else -1.
		var left = escape(hz, side, -1.)
		var right = escape(hz, side, 1.)
		expect(left == right, "unseen path affected search")
		if i == 0:
			start(24, 1.)
			barricades()
		if i % 5 == 0:
			interrupt()
		await process_frame
	print("SWEEP ", checks, " checks, ", frames, " steps, 25 missions, 5 rates, issues ", issues)
	await g.finish_recording(0 if issues.is_empty() else 1)
