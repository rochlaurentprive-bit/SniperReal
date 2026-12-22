extends RefCounted
## Presentation only. Neither the game camera nor shot tests use this transform.
const REACH = 1.42
const REFRESH = .55
var bonnets: Array[AABB] = []
var vicinity: Array[AABB] = []
var anchor = Vector3.INF
var count = -1
var weight = Vector2.ZERO  # sprint, obstruction
var velocity = Vector2.ZERO
var side = 0.
var forward = 0.


func configure(vehicles):
	# Navigation uses a low box here. Include the visible bonnet in
	# the presentation query only, fitted to the pitch and roll of the truck.
	bonnets.clear()
	for truck in vehicles:
		bonnets.append(truck.transform * AABB(Vector3(-.66, .89, 1.37), Vector3(1.32, .90, 1.76)))
	count = -1


func reset():
	weight = Vector2.ZERO
	velocity = Vector2.ZERO
	side = 0.
	forward = 0.
	anchor = Vector3.INF
	count = -1
	vicinity.clear()


func nearby(eye, blocks):
	# World solids are static. Include the longest possible probe, its
	# offset from the eye, and the distance we can move before refreshing.
	if count != blocks.size() or eye.distance_squared_to(anchor) > REFRESH * REFRESH:
		anchor = eye
		count = blocks.size()
		vicinity.clear()
		var radius = REACH + REFRESH + .35
		var region = AABB(eye - Vector3.ONE * radius, Vector3.ONE * radius * 2.)
		for box in blocks:
			if region.intersects(box):
				vicinity.append(box.grow(.045))
		for box in bonnets:
			if region.intersects(box):
				vicinity.append(box.grow(.04))
	return vicinity


func proximity(camera, blocks):
	nearby(camera.origin, blocks)
	var near = REACH
	var start = camera * Vector3(.055, -.19, 0.)
	var end = start - camera.basis.z * REACH
	for box in vicinity:
		var point = box.intersects_segment(start, end)
		if point != null:
			near = minf(near, start.distance_to(point))
	return 1. - smoothstep(.42, REACH, near)


func advance(dt, motion, sprint, obstruction, aiming, busy):
	if dt <= 0.:
		return
	var target = Vector2.ZERO
	if not aiming and not busy:
		target.y = obstruction
		if sprint:
			target.x = smoothstep(3.85, 6.4, motion.length()) * (1. - obstruction)
	# Exact critical damping for a step in target. Keep inertia when reversing.
	var rate = 34. if aiming or busy else (23. if obstruction > .5 else 17.)
	var residual = weight - target
	var slope = velocity + residual * rate
	var decay = exp(-rate * dt)
	weight = (target + (residual + slope * dt) * decay).clamp(Vector2.ZERO, Vector2.ONE)
	velocity = (velocity - slope * (rate * dt)) * decay
	var ease = 1. - exp(-12. * dt)
	side = lerpf(side, clampf(motion.x / 6.6, -1., 1.), ease)
	forward = lerpf(forward, clampf(-motion.y / 6.6, -1., 1.), ease)


func apply(base, turn, stride, cycle, kick):
	# Rotate the whole rig, including both wrists, before optical alignment.
	var free = (1. - cycle) * (1. - smoothstep(.15, .85, kick))
	var tucked = weight.y
	var running = minf(weight.x, 1. - tucked)
	var swing = sin(stride)
	var step = -cos(2. * stride)
	var brake = clampf(-velocity.x / 6., 0., 1.)
	var travel = Vector3(-.018 * side, .0, .012 * forward)
	var cant = Vector3(.028 * brake, .025 * side, -.068 * side)
	travel += Vector3(.027 + .013 * swing, -.035 + .006 * step, .026 + .009 * step) * running
	cant += Vector3(-.21 + .043 * step, .69 + .069 * swing, .47 + .063 * swing) * running
	travel += Vector3(.052, .023, .036) * tucked
	cant += Vector3(-.245, 1.02, -.19) * tucked
	return Transform3D(Basis.from_euler(turn + cant * free), base + travel * free)
