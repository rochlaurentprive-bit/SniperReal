extends RefCounted


static func place(g, point):
	g.pos = g.world.floor_at(point)
	g.cam.position = g.pos + Vector3.UP * (1.07 if g.crouch else 1.65)


static func run(g):
	var errors = []
	g.change("play")
	var ai = g.patrol
	var guard = g.enemies[0]
	var mate = g.enemies[1]
	var far = g.enemies[3]
	for hz in [10, 24, 30, 60]:
		g.deploy()
		g.change("play")
		var dt = 1. / hz
		place(g, Vector3(0, 0, 1))
		if ai.sees(g, guard, 0.):
			errors.append(["rear", hz])
		place(g, Vector3(0, 0, 35))
		if not ai.sees(g, guard, 0.):
			errors.append(["front", hz])
		g.crouch = true
		place(g, g.pos)
		if ai.sees(g, guard, 0.):
			errors.append(["profile", hz])
		g.crouch = false
		place(g, Vector3(0, 0, 19))
		ai.noise(g, g.pos, 2., 3.)
		if guard.mode != ai.ROUTINE:
			errors.append(["quiet", hz])
		ai.noise(g, g.pos, 21., 3.)
		if guard.mode != ai.SEARCH or far.mode != ai.ROUTINE:
			errors.append(["steps", hz])
		ai.reset(g.enemies)
		ai.noise(g, g.pos, 98., 8.)
		if far.mode != ai.ROUTINE or guard.mode != ai.SEARCH:
			errors.append(["hearing", hz])
		ai.reset(g.enemies)
		ai.notice(g, guard, dt, 0.)
		if guard.mode != ai.CURIOUS or g.hp != 100.:
			errors.append(["suspicion", hz])
		for i in hz:
			ai.notice(g, guard, dt, 0.)
		if guard.mode != ai.CONTACT or mate.mode != ai.SEARCH or far.mode != ai.ROUTINE:
			errors.append(["report", hz])
		for i in hz * 2:
			ai.notice(g, guard, dt, 0.)
		if g.hp >= 100.:
			errors.append(["return fire", hz])
		var hp = g.hp
		var memory = guard.memory
		place(g, Vector3(4.8, 0, 53))
		guard.next = 0.
		ai.notice(g, guard, dt, 0.)
		if guard.mode != ai.SEARCH or g.hp != hp:
			errors.append(["truck", hz])
		var origin = guard.body.position
		for i in hz * 3:
			ai.notice(g, guard, dt, 0.)
		if guard.memory != memory or guard.body.position.distance_to(origin) < 2. or g.hp != hp:
			errors.append(["last known", hz])
		place(g, Vector3(-160, 0, 180))
		for i in hz * 15:
			ai.notice(g, guard, dt, 0.)
		if guard.mode != ai.ROUTINE or guard.body.position.distance_to(guard.start) > .9:
			errors.append(["return", hz, guard.body.position])
		g.deploy()
		if ai.contacts or guard.meter or guard.mode != ai.ROUTINE or not guard.path.is_empty():
			errors.append(["reset", hz])
	# Force a route around the real supply truck, then inspect every step.
	var dest = Vector3(4, 0, 39)
	guard.body.position = g.world.floor_at(Vector3(4, 0, 51))
	ai.route(g, guard, dest)
	var walked = 0.
	for i in 550:
		var old = guard.body.position
		if not ai.move(g, guard, 1. / 30., 1.4):
			break
		walked += guard.body.position.distance_to(old)
	if walked < 12. or guard.body.position.distance_to(g.world.floor_at(dest)) > .2:
		errors.append(["detour", walked])
	g.deploy()
	print("PATROL rates 4, detour ", snappedf(walked, .01), " m errors ", errors)
	return errors
