extends RefCounted
## Coordinated search after confirmed visual contact. No player reference
## enters the planner. Its only inputs are a frozen report and the terrain.
enum { OFF, LEAD, FLANK, HOLD }
const DURATION = 6.


static func observe(e, point, dt):
	# A report from a companion is not a visual sample.
	if e.tracked and dt > 0.:
		var step = point - e.memory
		step.y = 0.
		e.trend = e.trend.lerp((step / dt).limit_length(6.6), 1. - exp(-dt * 7.))
	else:
		e.trend = Vector3.ZERO
	e.tracked = true
	e.sweep = OFF


static func begin(ai, g, leader, team):
	var group = [leader]
	var origin = leader.body.position
	for other in team:
		if not other.alive or other == leader or other.site != leader.site:
			continue
		var dist = other.body.position.distance_to(origin)
		if (
			dist > 27.
			or (dist > 14. and not g.clear_path(origin + ai.EYE, other.body.position + ai.EYE))
		):
			continue
		if other.mode == ai.CONTACT:
			return false
		if group.size() < 3:
			group.append(other)
	var last = leader.memory
	var ahead = last - origin
	ahead.y = 0.
	ahead = ahead.normalized() if ahead.length_squared() > .01 else Vector3.BACK
	var lateral = Vector3(ahead.z, 0, -ahead.x)
	var across = leader.trend.dot(lateral)
	var side = signf(across) if absf(across) > .45 else (1. if leader.rank % 2 else -1.)
	var wing = last + lateral * side * 5. + leader.trend.limit_length(4.) * .7
	# The closest available partner takes the flank. A third guard keeps
	# watch from the post instead of joining the same queue.
	if (
		group.size() == 3
		and (
			group[2].body.position.distance_squared_to(wing)
			< group[1].body.position.distance_squared_to(wing)
		)
	):
		var swap = group[1]
		group[1] = group[2]
		group[2] = swap
	for i in group.size():
		var e = group[i]
		e.mode = ai.SEARCH
		e.sweep = i + 1
		e.task = ai.NONE
		e.phase = 0
		e.timer = DURATION
		e.confirmed = 2.
		e.tracked = false
		e.memory = last
		e.inspect = 0.
		e.react = [.56, .83, .25][i]
		e.path.clear()
		e.probe = [last, wing, origin][i]
		e.scan_side = side if i == 1 else -side
	return true


static func travel(ai, g, e, dt):
	if e.react > 0.:
		e.react = maxf(0., e.react - dt)
		ai.turn(e, e.memory, dt)
		return false
	if e.phase == 0:
		e.phase = 1
		if e.sweep != HOLD:
			var start = e.body.position
			var goal = e.probe
			if e.sweep == FLANK:
				# Separate routes even if contact broke far from the post.
				var axis = goal - start
				axis.y = 0.
				goal += (
					Vector3(axis.z, 0, -axis.x).normalized()
					* e.scan_side
					* minf(8., axis.length() * .22)
				)
			var distance = clampf(start.distance_to(goal) - 1.25, 0., 10.5)
			if distance > .45:
				ai.route(g, e, start.move_toward(goal, distance))
	if not e.path.is_empty() and ai.move(g, e, dt, 2.66 if e.sweep == FLANK else 2.37):
		return true
	# Ease into alternating scans around the last known bearing.
	e.inspect += dt
	var offset = e.memory - e.body.position
	offset.y = 0.
	if offset.length_squared() < .01:
		offset = Vector3.BACK
	var arc = 1.12 if e.sweep == HOLD else .86
	var wave = sin(e.inspect * 1.67) * smoothstep(0., .68, e.inspect)
	ai.turn(e, e.body.position + offset.rotated(Vector3.UP, e.scan_side * arc * wave), dt)
	return false
