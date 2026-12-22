extends RefCounted
## A local reflex to a missed round. The guard gets a passing segment,
## never a reference to a moving target or the shooter's position.
const RADIUS = 2.75
const DUCK = .68
const DURATION = 5.8
const RUN = 3.38
const MAX_TRAVEL = 9.


static func passing(ai, g, a, end):
	var ray = end - a
	var length_ = ray.length()
	if length_ < .5:
		return
	var direction = ray / length_
	var axis = Vector3(direction.x, 0., direction.z).normalized()
	for e in g.enemies:
		if not e.alive or e.resolve > 0.:
			continue
		var chest = e.body.position + Vector3.UP * (1.16 - e.body.drop_height())
		var along = (chest - a).dot(direction)
		if along < .15 or along > length_:
			continue
		var near = a + direction * along
		if near.distance_squared_to(chest) > RADIUS * RADIUS:
			continue
		# Both the bullet and the short path to the listener must be open.
		if not g.clear_path(a, near) or not g.clear_path(near, chest):
			continue
		ai.startles += 1
		e.resolve = DURATION + 1.4
		e.shield = DUCK
		e.away = 1. if (chest - near).dot(e.body.basis.x) >= 0. else -1.
		if (
			e.mode == ai.CONTACT
			or e.confirmed > 0.
			or e.sweep != ai.Sweep.OFF
			or e.task in [ai.EXAMINE, ai.COVER]
		):
			continue
		# Preserve a noise report if one was actually heard. Otherwise the
		# only clue is a point next to this guard on the passing trajectory.
		e.follow_up = e.mode in [ai.SEARCH, ai.CURIOUS] and e.task == ai.NONE
		if not e.follow_up:
			e.memory = near
		e.task = ai.EVADE
		e.mode = ai.SEARCH
		e.tracked = false
		e.timer = DURATION
		e.inspect = 0.
		e.phase = 0
		e.react = 0.
		e.path.clear()
		e.incoming = axis
		e.shelter = e.body.position
		e.protected = false
		e.wary = maxf(e.wary, DURATION)
		choose(ai, g, e, near)


static func reserved(ai, g, e, p):
	for other in g.enemies:
		if other == e or not other.alive:
			continue
		if other.body.position.distance_squared_to(p) < .81:
			return true
		if other.task == ai.EVADE and other.shelter.distance_squared_to(p) < 2.25:
			return true
	return false


static func choose(ai, g, e, near):
	var origin = e.body.position
	var axis = e.incoming
	var side = Vector3(axis.z, 0., -axis.x)
	if side.length_squared() < .5:
		return
	ai.ensure_grid(g)
	var options = []
	var tested = {}
	# Sample only nearby solids, on their far side. Verify cover on the
	# actual walkable cell after rounding, rather than at the ideal spot.
	for box in g.world.blocks:
		var center = box.get_center()
		if center.distance_squared_to(origin) > 144.:
			continue
		var span = axis.abs().dot(box.size) * .5
		var edge = side.abs().dot(box.size) * .5
		for lateral in [0., -.7, .7]:
			var point = center + axis * (span + 1.02) + side * edge * lateral
			var tile = ai.nearest_open(point)
			if not ai.grid.is_in_boundsv(tile) or tested.has(tile):
				continue
			var floor_ = g.world.floor_at(Vector3(tile.x, 0., tile.y))
			var gap = floor_.distance_to(origin)
			if gap > MAX_TRAVEL or gap < 1. or reserved(ai, g, e, floor_):
				continue
			var low = floor_ + Vector3.UP * .68
			if box.intersects_segment(low, low - axis * 4.5) == null:
				continue
			tested[tile] = true
			var high = floor_ + Vector3.UP * 1.29
			var full = box.intersects_segment(high, high - axis * 4.5) != null
			options.append([gap - (1.25 if full else 0.), floor_])
	options.sort_custom(func(l, r): return l[0] < r[0])
	for i in mini(4, options.size()):
		if escape(ai, g, e, options[i][1], MAX_TRAVEL):
			e.protected = true
			return
	# An open field still allows a short lateral break away from the line.
	if (origin - near).dot(side) < 0.:
		side = -side
	for sign_ in [1., -1.]:
		var goal = origin + side * sign_ * 2.8 + axis * .7
		if escape(ai, g, e, goal, 4.4):
			return


static func escape(ai, g, e, goal, limit):
	ai.route(g, e, goal)
	if e.path.is_empty():
		return false
	var before = e.body.position
	var distance = 0.
	for i in range(e.path.size() - 1, -1, -1):
		distance += before.distance_to(e.path[i])
		before = e.path[i]
	if distance > limit or goal.distance_to(before) > 1.6 or reserved(ai, g, e, before):
		e.path.clear()
		return false
	e.shelter = before
	return true


static func travel(ai, g, e, dt):
	if not e.path.is_empty():
		if e.phase == 0 and not g.testing:
			var voice = g.audio.ear.play(
				g, "sangle", -6., 1.06 - .08 * e.rank, e.body.position + Vector3.UP
			)
			if voice:
				voice.max_distance = 58.
				voice.unit_size = 12.
				if not g.clear_path(g.cam.position, voice.position):
					voice.bus = g.audio.MUFFLED
		e.phase = 1
		if ai.move(g, e, dt, RUN):
			return true
		e.protected = false
	e.phase = 2
	e.inspect += dt
	var focus = -e.incoming
	var angle = .72 * sin(e.inspect * 2.18 + e.rank) * smoothstep(.42, 1.9, e.inspect)
	ai.turn(e, e.body.position + focus.rotated(Vector3.UP, angle), dt)
	return false
