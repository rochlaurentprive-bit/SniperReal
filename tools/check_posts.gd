extends "check_sweep.gd"
## Go beyond the insertion point. Run each direction at every regional post.

var routes = 0
var covered = 0
var detours = 0


func site_trial(index, side):
	g.change("menu")
	g.setup()
	g.deploy()
	g.change("play")
	var ai = g.patrol
	var center = g.world.SITES[index]
	var a = g.enemies[index * 3]
	var b = g.enemies[index * 3 + 1]
	var c = g.enemies[index * 3 + 2]
	var dt = 1. / 24.
	for n in 42:
		place(center + Vector3(side * (n - 18) / 16., 0, 34))
		ai.notice(g, a, dt, 1.5)
	expect(a.mode == ai.CONTACT, ["direct view", index])
	var last = a.memory
	place(Vector3(-184, 0, 180))
	ai.step(g, dt, 0.)
	expect(a.sweep == Sweep.LEAD and ai.sweeping, ["signal", index])
	expect(b.sweep == Sweep.FLANK and b.scan_side == side, ["flank", index])
	if c.sweep == Sweep.HOLD:
		covered += 1
	else:
		expect(not g.clear_path(a.start + ai.EYE, c.start + ai.EYE), ["missing lookout", index])
	for other in g.enemies:
		if other.site != index:
			expect(not other.sweep and other.mode == ai.ROUTINE, ["spread", index])
	var lateral = 0.
	for n in 142:
		g.elapsed += dt
		ai.step(g, dt, 0.)
		for e in [a, b]:
			expect(e.memory == last and e.sweep and g.hp == 100, ["tracking", index])
			var p = e.body.position
			if e == b:
				lateral = maxf(lateral, side * (p.x - b.start.x))
			for box in g.world.blocks:
				if box.grow(.27).has_point(p + Vector3.UP * .64):
					expect(false, ["overlap", index, p])
					break
	if lateral > 1.:
		detours += 1
	expect(a.body.position.distance_to(a.start) > 6., ["advance", index])
	expect(b.body.position.distance_to(b.start) > 4., ["support", index])
	for n in 24 * 14:
		for e in [a, b, c]:
			ai.notice(g, e, dt, 0.)
	for e in [a, b, c]:
		expect(e.mode == ai.ROUTINE and not e.sweep, ["back", index])
	routes += 1


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for region in 5:
		g.mission = region * 5
		for i in 5:
			for sign_ in [-1., 1.]:
				site_trial(i, sign_)
			await process_frame
	print(
		"POSTS ",
		checks,
		" checks, ",
		routes,
		" searches, ",
		covered,
		" lookouts, ",
		detours,
		" lateral moves, issues ",
		issues
	)
	await g.finish_recording(0 if issues.is_empty() else 1)
