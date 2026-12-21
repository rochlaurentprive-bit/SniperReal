extends RefCounted
## Perception and patrol movement. Contacts are snapshots, never references
## to the player's transform. A report can start a search but cannot authorize fire.
enum { ROUTINE, CURIOUS, CONTACT, SEARCH, RETURNING }
const EYE = Vector3(0, 1.57, 0)
var grid
var status = ROUTINE
var level = 0.
var bearing = 0.
var contacts = 0
var heard = 0
var search_time = 0.


func reset(guards):
	status = ROUTINE
	level = 0.
	bearing = 0.
	contacts = 0
	heard = 0
	search_time = 0.
	for e in guards:
		e.merge(
			{
				"mode": ROUTINE,
				"memory": e.start,
				"meter": 0.,
				"timer": 0.,
				"phase": 0,
				"path": [],
				"stride": 0.,
				"next": 1.55 + .28 * e.rank,
				"facing": 0. if e.rank == 0 else (PI * .5 if e.rank == 1 else -PI * .5)
			},
			true
		)
		e.body.rotation.y = e.facing
		e.body.reset_pose(e.rank + 3 * e.site)


func investigate(e, point, seconds):
	if e.mode == CONTACT:
		return
	if e.mode != SEARCH or point.distance_to(e.memory) > 2.:
		e.path = []
		e.memory = point
		e.phase = 0
	e.mode = SEARCH
	e.timer = maxf(e.timer, seconds)


func noise(g, point, radius, seconds):
	for e in g.enemies:
		if not e.alive or e.mode == CONTACT:
			continue
		var distance = e.body.position.distance_to(point)
		if distance > radius:
			continue
		var open = g.clear_path(e.body.position + EYE, point + Vector3.UP)
		if not open and distance > radius * .55:
			continue
		heard += 1
		var error = minf(6., distance * .075)
		var offset = Vector3.RIGHT.rotated(Vector3.UP, e.rank * 2.15 + e.site) * error
		investigate(e, g.world.floor_at(point + offset), seconds)


func sees(g, e, speed):
	var delta = g.pos - e.body.position
	var length = delta.length()
	var alert = e.mode == SEARCH or e.mode == CONTACT
	var limit = 85. if alert else 37.
	if g.crouch:
		limit *= .62
	elif speed > 5.:
		limit *= 1.33
	if length > limit:
		return false
	var facing = Vector3.BACK.rotated(Vector3.UP, e.body.rotation.y)
	delta.y = 0.
	if length > 1.8 and delta.normalized().dot(facing) < (.29 if alert else .57):
		return false
	return g.clear_path(e.body.position + EYE, g.cam.position)


func turn(e, point, dt):
	var v = point - e.body.position
	if v.length_squared() > .001:
		e.body.rotation.y = rotate_toward(e.body.rotation.y, atan2(v.x, v.z), dt * 3.1)


func nearest_open(p):
	var cell = Vector2i(roundi(p.x), roundi(p.z))
	for r in 5:
		for x in range(-r, r + 1):
			for y in range(-r, r + 1):
				var tile = cell + Vector2i(x, y)
				if grid.is_in_boundsv(tile) and not grid.is_point_solid(tile):
					return tile
	return Vector2i(999, 999)


func route(g, e, goal):
	if grid == null:
		grid = g.navigation_grid()
		grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	var start = nearest_open(e.body.position)
	var dest = nearest_open(goal)
	if not grid.is_in_boundsv(start) or not grid.is_in_boundsv(dest):
		return
	var path = grid.get_id_path(start, dest)
	for i in range(path.size() - 1, 0, -1):
		var tile = path[i]
		e.path.append(g.world.floor_at(Vector3(tile.x, 0, tile.y)))


func move(g, e, dt, speed):
	if e.path.is_empty():
		return false
	var dest = e.path.back()
	var p = e.body.position
	turn(e, dest, dt)
	var step = g.world.floor_at(p.move_toward(dest, speed * dt))
	for box in g.world.blocks:
		if box.grow(.27).has_point(step + Vector3.UP * .64):
			e.path.clear()
			return false
	e.body.position = step
	e.stride += p.distance_to(step) * 4.3
	if step.distance_to(dest) < .04:
		e.path.pop_back()
	return true


func travel(g, e, dt):
	var searching = e.mode == SEARCH
	if e.path.is_empty():
		if searching:
			if e.phase == 0:
				# Spread out around the last report, even when several guards respond.
				var side = Vector3(e.rank - 1, 0, 0) * 2.1
				route(g, e, e.body.position.move_toward(e.memory + side, 16.))
				e.phase = 1
			else:
				e.body.rotation.y += dt * (1. if e.rank % 2 else -1.) * 1.35
		elif e.mode == RETURNING:
			if e.body.position.distance_to(e.start) < .9:
				e.mode = ROUTINE
				e.phase = 0
				e.timer = .6
			elif e.timer <= 0.:
				route(g, e, e.start)
				e.timer = .8
		elif e.rank == 0:
			e.body.rotation.y = rotate_toward(
				e.body.rotation.y, sin(g.elapsed * .71) * .81, dt * .72
			)
		elif e.timer <= 0.:
			var flank = 1. if e.rank == 1 else -1.
			var circuit = [Vector3(4, 0, 0), Vector3(4, 0, 5), Vector3(0, 0, 5), Vector3.ZERO]
			route(g, e, e.start + circuit[e.phase] * flank)
			e.phase = (e.phase + 1) % 4
			e.timer = 1.
	return move(g, e, dt, 2.4 if searching else 1.17)


func notice(g, e, dt, speed):
	var p = e.body.position
	var gap = p.distance_to(g.pos)
	var visible_now = sees(g, e, speed)
	e.timer = maxf(0., e.timer - dt)
	if visible_now:
		var gain = (1.55 if e.mode == SEARCH else .76) * (1.5 if speed > 5. else 1.)
		gain *= (1. if not g.crouch else .57) * clampf(26. / maxf(1., gap), .72, 2.2)
		e.meter = minf(1., e.meter + dt * gain)
		if e.mode != CONTACT and e.meter >= 1.:
			contacts += 1
			e.mode = CONTACT
			e.next = 1.55 + .28 * e.rank
			for buddy in g.enemies:
				if buddy != e and buddy.alive and buddy.body.position.distance_to(p) < 27.:
					investigate(buddy, g.pos, 6.)
		if e.mode != SEARCH and e.mode != CONTACT:
			e.mode = CURIOUS
		e.memory = g.pos
		e.path.clear()
		e.phase = 0
		e.timer = 6.
		turn(e, e.memory, dt)
		if e.mode == CONTACT:
			e.next -= dt
			if e.next <= 0.:
				e.next = 3.1 + e.rank * .4
				e.body.recoil = 1.
				g.sound("shot", -9, e.body.to_global(e.body.muzzle))
				g.hp -= 10 + g.zone * 1.2
				g.pain = .52
		return false
	if e.mode == CONTACT or e.mode == CURIOUS:
		e.mode = SEARCH if e.meter > .32 else RETURNING
		e.timer = 6. if e.mode == SEARCH else 0.
	e.meter = maxf(0., e.meter - dt * .42)
	if e.mode == SEARCH and e.timer <= 0.:
		e.mode = RETURNING
		e.path.clear()
	return travel(g, e, dt)


func step(g, dt, speed):
	status = ROUTINE
	level = 0.
	var priority = 0.
	for e in g.enemies:
		var b = e.body
		if not e.alive:
			if e.fall < 1.:
				var old = e.fall
				e.fall = minf(e.fall + dt / .94, 1.)
				b.collapse(e.fall)
				if old < .48 and e.fall >= .48 and b.position.distance_to(g.pos) < 45.:
					g.sound("kit", -12., b.position + Vector3.UP * .18)
			continue
		if b.position.distance_to(g.pos) > 115. and e.mode == ROUTINE:
			continue
		var walking = notice(g, e, dt, speed)
		var alert = 0.
		if e.mode == CONTACT:
			alert = 1.
		elif e.mode in [SEARCH, CURIOUS]:
			alert = .52
		var delta = e.memory - b.position
		var elevation = clampf(atan2(delta.y, Vector2(delta.x, delta.z).length()), -.39, .39)
		b.animate(dt, g.elapsed, e.stride, walking, alert, elevation)
		if b.gait.contact >= 0 and b.gait.last_length > .21 and b.position.distance_to(g.pos) < 38.:
			var sound_position = b.gait.feet[b.gait.contact].origin
			var step = g.sound(
				"step", -11. if e.mode == SEARCH else -16., sound_position + Vector3.UP * .09
			)
			if step:
				step.pitch_scale = [.91, 1.05, .98][e.rank]
		var weight = 0.
		if e.mode == CONTACT:
			weight = 4.
		elif e.mode == CURIOUS or (e.mode == SEARCH and e.meter > 0. and e.timer >= 6.):
			weight = 2. + e.meter
		elif e.mode == SEARCH:
			weight = 1. + e.timer / 10.
		if weight > priority:
			priority = weight
			status = CURIOUS if weight >= 2. and weight < 4. else e.mode
			level = e.timer / 8. if status == SEARCH else e.meter
			var diff = b.position - g.pos
			bearing = wrapf(atan2(diff.x, -diff.z) + g.yaw, -PI, PI)
		if g.hp <= 0:
			g.change("lost")
			return
	if status == SEARCH:
		search_time += dt
	if status != CONTACT:
		g.hp = minf(100., g.hp + dt * 4.)
