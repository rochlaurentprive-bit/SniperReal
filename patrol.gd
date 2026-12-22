extends RefCounted
## Perception and patrol movement. Contacts are snapshots, never references
## to the player's transform. A report can start a search but cannot authorize fire.
enum { ROUTINE, CURIOUS, CONTACT, SEARCH, RETURNING }
const EYE = Vector3(0, 1.57, 0)
enum { NONE, CHECK, WATCH, EXAMINE, COVER, EVADE }
const Disperse = preload("res://disperse.gd")
var startles = 0
var scattering = false
const Sweep = preload("res://sweep.gd")
var sweeping = false
var sweeps = 0
var discovery = false
var reports = 0
var next_check = 0.
var diverted = false
var grid
var status = ROUTINE
var level = 0.
var bearing = 0.
var contacts = 0
var heard = 0
var search_time = 0.


func reset(guards):
	status = ROUTINE
	startles = 0
	scattering = false
	sweeping = false
	sweeps = 0
	discovery = false
	reports = 0
	next_check = 0.
	diverted = false
	level = 0.
	bearing = 0.
	contacts = 0
	heard = 0
	search_time = 0.
	for e in guards:
		e.merge(
			{
				"mode": ROUTINE,
				"resolve": 0.,
				"follow_up": false,
				"shield": 0.,
				"away": 1.,
				"shelter": e.start,
				"protected": false,
				"incoming": Vector3.ZERO,
				"sweep": Sweep.OFF,
				"probe": e.start,
				"tracked": false,
				"trend": Vector3.ZERO,
				"scan_side": 1.,
				"task": NONE,
				"reported": false,
				"react": 0.,
				"inspect": 0.,
				"wary": 0.,
				"confirmed": 0.,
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


# A low-priority decoy gets one investigator. One nearby sentry from the
# same post holds position. Neither learns the thrower's coordinates.
func divert(g, point, radius):
	var listeners = []
	for e in g.enemies:
		if not e.alive or e.mode not in [ROUTINE, RETURNING] or e.wary > 0. or e.meter > 0.:
			continue
		var eye = e.body.position + EYE
		var distance = eye.distance_to(point)
		if distance > radius:
			continue
		var ear = point + Vector3.UP * .18
		var direct = g.clear_path(eye, ear)
		if not direct and distance > radius * .46:
			continue
		var cost = distance + (0. if direct else 7.)
		listeners.append([cost, e])
	if listeners.is_empty():
		return 0
	listeners.sort_custom(func(a, b): return a[0] < b[0])
	var lead = listeners[0][1]
	var count = 0
	for pair in listeners:
		var e = pair[1]
		if e.site != lead.site:
			continue
		investigate(e, g.world.floor_at(point), 8. if count == 0 else 5.)
		e.task = CHECK if count == 0 else WATCH
		e.react = .52 + .18 * count
		e.inspect = 0.
		e.wary = 12.
		heard += 1
		count += 1
		if count == 2:
			break
	return count


func investigate(e, point, seconds):
	if e.mode == CONTACT:
		return
	e.tracked = false
	if (
		e.sweep != Sweep.OFF
		or e.task != NONE
		or e.mode != SEARCH
		or point.distance_to(e.memory) > 2.
	):
		e.sweep = Sweep.OFF
		e.task = NONE
		e.path = []
		e.memory = point
		e.phase = 0
	e.mode = SEARCH
	e.timer = maxf(e.timer, seconds)


func noise(g, point, radius, seconds):
	for e in g.enemies:
		if not e.alive or e.mode == CONTACT or e.confirmed > 0.:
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


# A settled casualty can be discovered only once. Poll at most ten
# times a second, only while some casualty has not yet been reported.
func available(e):
	return (
		e.alive
		and e.confirmed <= 0.
		and e.meter <= 0.
		and (e.mode in [ROUTINE, RETURNING] or e.task in [CHECK, WATCH])
	)


func discover(g, dt):
	if reports >= g.downs:
		return
	next_check -= dt
	if next_check > 0.:
		return
	next_check = .1
	for fallen in g.enemies:
		if fallen.alive or fallen.reported or fallen.fall < 1.:
			continue
		var witness = null
		var best = 18.
		var point = fallen.body.position
		for e in g.enemies:
			if e.site != fallen.site or not available(e):
				continue
			var direction = point - e.body.position
			var distance = direction.length()
			if distance > best:
				continue
			if distance > 1.8 and direction.normalized().dot(e.body.basis.z) < .54:
				continue
			if not g.clear_path(e.body.position + EYE, point + Vector3.UP * .27):
				continue
			best = distance
			witness = e
		if witness == null:
			continue
		fallen.reported = true
		reports += 1
		assign(witness, point, EXAMINE)
		var source = witness.body.position + EYE
		g.sound("whistle", -8., source)
		# The whistle tells a companion where to look, never where the
		# player is. A wall reduces the audible radius of the warning.
		for buddy in g.enemies:
			if buddy.site != fallen.site or not available(buddy):
				continue
			var ear = buddy.body.position + EYE
			var radius = 27. if g.clear_path(source, ear) else 14.
			if source.distance_to(ear) <= radius:
				assign(buddy, witness.body.position, COVER)


func assign(e, point, role):
	investigate(e, point, 8.)
	e.task = role
	e.timer = 8.
	e.inspect = 0.
	e.react = 1.04 if role == EXAMINE else .34
	e.wary = 13.


func respond(g, e, dt):
	if e.react > 0.:
		e.react = maxf(0., e.react - dt)
		turn(e, e.memory, dt)
		return false
	if e.phase == 0:
		e.phase = 1
		var base = e.body.position
		var gap = base.distance_to(e.memory)
		var distance = maxf(0., gap - 1.05) if e.task == EXAMINE else clampf(gap - 5., 0., 6.)
		if distance > .45:
			route(g, e, base.move_toward(e.memory, distance))
	if not e.path.is_empty() and move(g, e, dt, 2.64):
		return true
	e.inspect += dt
	var direction = e.memory - e.body.position
	if e.phase == 1:
		# Do not crouch behind an obstruction or beside an unreachable body.
		if (
			e.task == EXAMINE
			and direction.length() < 2.
			and g.clear_path(e.body.position + EYE, e.memory + Vector3.UP * .27)
		):
			e.phase = 2
		else:
			e.phase = 3
	if e.phase == 2 and e.inspect < 1.85:
		turn(e, e.memory, dt)
		return false
	if direction.length_squared() < .01:
		direction = Vector3.BACK
	var scan = e.inspect - (1.85 if e.phase == 2 else 0.)
	var sign_ = 1. if e.task == COVER else -1.
	turn(e, e.body.position + direction.rotated(Vector3.UP, sign_ * 1.61 * sin(scan * 1.64)), dt)
	return false


func sees(g, e, speed):
	var delta = g.pos - e.body.position
	var length = delta.length()
	var alert = (e.mode == SEARCH and e.task == NONE) or e.mode == CONTACT
	var limit = 85. if alert else 37.
	if g.crouch:
		limit *= .62
	elif speed > 5.:
		limit *= 1.33
	if length > limit or (e.mode != CONTACT and g.world.reeds.masks(e, length, alert)):
		return false
	var facing = Vector3.BACK.rotated(Vector3.UP, e.body.rotation.y)
	delta.y = 0.
	if length > 1.8 and delta.normalized().dot(facing) < (.29 if alert else .57):
		return false
	return g.clear_path(e.body.position + EYE - Vector3.UP * e.body.drop_height(), g.cam.position)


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


func ensure_grid(g):
	if grid == null:
		grid = g.navigation_grid()
		grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES


func route(g, e, goal):
	ensure_grid(g)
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


func follow_sound(g, e, dt):
	if e.react > 0.:
		e.react -= dt
		turn(e, e.memory, dt)
		return false
	if e.task == CHECK and e.phase == 0:
		# Stop short of the sound, including on the near side of a wall.
		var distance = e.body.position.distance_to(e.memory)
		var end = e.body.position.move_toward(e.memory, maxf(0., distance - 1.2))
		route(g, e, end)
		e.phase = 1
	if not e.path.is_empty():
		return move(g, e, dt, 2.16)
	e.inspect += dt
	var offset = e.memory - e.body.position
	var angle = .85 * sin(e.inspect * 2.1) * smoothstep(.4, 1.7, e.inspect)
	turn(e, e.body.position + offset.rotated(Vector3.UP, angle), dt)
	return false


func travel(g, e, dt):
	var searching = e.mode == SEARCH
	if searching and e.task == EVADE:
		return Disperse.travel(self, g, e, dt)
	if searching and e.sweep != Sweep.OFF:
		return Sweep.travel(self, g, e, dt)
	if searching and e.task in [EXAMINE, COVER]:
		return respond(g, e, dt)
	if searching and e.task != NONE:
		return follow_sound(g, e, dt)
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
	e.wary = maxf(0., e.wary - dt)
	e.confirmed = maxf(0., e.confirmed - dt)
	e.timer = maxf(0., e.timer - dt)
	e.resolve = maxf(0., e.resolve - dt)
	if e.shield > 0.:
		e.shield = maxf(0., e.shield - dt)
		return false
	var visible_now = sees(g, e, speed)
	if visible_now:
		g.world.reeds.seen = true
		Sweep.observe(e, g.pos, dt)
		if e.task != NONE:
			e.task = NONE
			e.mode = CURIOUS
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
					buddy.confirmed = 3.
		if e.mode != SEARCH and e.mode != CONTACT:
			e.mode = CURIOUS
		e.memory = g.pos
		e.path.clear()
		e.phase = 0
		e.timer = 6.
		turn(e, e.memory, dt)
		if e.mode == CONTACT:
			e.confirmed = 3.
			e.next -= dt
			if e.next <= 0.:
				e.next = 3.1 + e.rank * .4
				e.body.recoil = 1.
				g.sound("shot", -9, e.body.to_global(e.body.muzzle))
				g.hp -= 10 + g.zone * 1.2
				g.pain = .52
		return false
	e.tracked = false
	var lost = e.mode == CONTACT
	if lost or e.mode == CURIOUS:
		e.mode = SEARCH if e.meter > .32 else RETURNING
		e.timer = 6. if e.mode == SEARCH else 0.
	if lost and Sweep.begin(self, g, e, g.enemies):
		sweeps += 1
	e.meter = maxf(0., e.meter - dt * .42)
	if e.mode == SEARCH and e.task == EVADE and e.timer <= 0. and e.follow_up:
		# Resume the earlier report only. The guard cannot update its
		# coordinates without hearing or seeing the player again.
		e.task = NONE
		e.timer = 3.
		e.phase = 0
		e.follow_up = false
		e.path.clear()
	if e.mode == SEARCH and e.timer <= 0.:
		e.sweep = Sweep.OFF
		e.task = NONE
		e.mode = RETURNING
		e.path.clear()
	return travel(g, e, dt)


func step(g, dt, speed):
	discover(g, dt)
	scattering = false
	discovery = false
	sweeping = false
	diverted = false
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
		if b.position.distance_to(g.pos) > 115. and e.mode == ROUTINE and e.shield <= 0.:
			e.resolve = maxf(0., e.resolve - dt)
			continue
		var walking = notice(g, e, dt, speed)
		var alert = 0.
		if e.mode == CONTACT:
			alert = 1.
		elif e.mode in [SEARCH, CURIOUS]:
			alert = .52
		var delta = e.memory - b.position
		var elevation = clampf(atan2(delta.y, Vector2(delta.x, delta.z).length()), -.39, .39)
		b.inspecting = e.task == CHECK and e.inspect > 0. and e.inspect < 1.42 and e.mode == SEARCH
		b.signalling = (
			(e.task == EXAMINE and e.react > .29) or (e.sweep == Sweep.LEAD and e.react > .1)
		)
		b.crouching = (
			(e.task == EXAMINE and e.phase == 2 and e.inspect < 1.52)
			or (e.sweep == Sweep.HOLD and e.inspect > .4 and e.timer > 1.)
		)
		var evading = e.task == EVADE
		b.scrambling = evading
		if evading:
			b.crouching = e.shield > 0. or (e.phase == 2 and e.timer > 1.12)
			alert = .72
			elevation = 0.
		b.brace = (
			e.away * smoothstep(.04, .31, e.shield) * smoothstep(0., .134, Disperse.DUCK - e.shield)
		)
		b.animate(dt, g.elapsed, e.stride, walking, alert, elevation)
		if b.gait.contact >= 0 and b.gait.last_length > .21 and b.position.distance_to(g.pos) < 38.:
			var side = b.gait.contact
			g.audio.boots.contact(
				g,
				b.gait.feet[side],
				side,
				-11. if e.mode == SEARCH else -16.,
				[.91, 1.05, .98][e.rank],
				true
			)
		var weight = 0.
		if e.mode == CONTACT:
			weight = 4.
		elif (
			e.mode == CURIOUS
			or (e.mode == SEARCH and e.meter > 0. and e.timer >= 6. and e.sweep == Sweep.OFF)
		):
			weight = 2. + e.meter
		elif e.mode == SEARCH:
			weight = (
				1.94
				if evading
				else (
					1.85
					if e.sweep != Sweep.OFF
					else (.15 if e.task in [CHECK, WATCH] else 1.) + e.timer / 10.
				)
			)
		if weight > priority:
			priority = weight
			scattering = evading
			sweeping = e.sweep != Sweep.OFF
			diverted = e.task in [CHECK, WATCH]
			discovery = e.task in [EXAMINE, COVER]
			status = CURIOUS if weight >= 2. and weight < 4. else e.mode
			var duration = Disperse.DURATION if evading else (Sweep.DURATION if sweeping else 8.)
			level = e.timer / duration if status == SEARCH else e.meter
			var diff = b.position - g.pos
			bearing = wrapf(atan2(diff.x, -diff.z) + g.yaw, -PI, PI)
		if g.hp <= 0:
			g.change("lost")
			return
	if status == SEARCH:
		search_time += dt
	if status != CONTACT:
		g.hp = minf(100., g.hp + dt * 4.)
