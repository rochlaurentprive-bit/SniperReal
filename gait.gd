extends RefCounted
## The patrol root controls navigation. Anchors are kept in terrain space,
## independent of that root, until the corresponding foot leaves the ground.
const WIDTH = .115
const LENGTH = .626
const ANKLE = Vector3(0, .095, 0)
var feet: Array[Transform3D] = [Transform3D.IDENTITY, Transform3D.IDENTITY]
var previous = Vector3.ZERO
var moving = -1
var next = 0
var progress = 0.
var distance = 0.
var departure = Transform3D.IDENTITY
var landing = Transform3D.IDENTITY
var traveling = false
var contact = -1
var last_length = 0.
var weight_shift = 0.


func ground(world, point: Vector3, forward: Vector3) -> Transform3D:
	var plane = world.contact_plane(point)
	point.y -= plane.distance_to(point) / plane.normal.y
	var across = plane.normal.cross(forward).normalized()
	return Transform3D(Basis(across, plane.normal, across.cross(plane.normal)), point)


func rest(body, i, alert):
	var side = i * 2. - 1.
	return body.transform * Vector3(side * (WIDTH + .047 * alert), 0., side * (.067 + .09 * alert))


func reset(body):
	moving = -1
	next = 0
	progress = 0.
	traveling = false
	contact = -1
	last_length = 0.
	weight_shift = 0.
	previous = body.position
	for i in 2:
		feet[i] = ground(body.get_parent(), rest(body, i, 0.), body.basis.z)


func step(body, dt, walking, raised):
	contact = -1
	var delta = body.position - previous
	previous = body.position
	delta.y = 0.
	var travel = delta.length()
	if travel > .43:
		reset(body)
		return
	if dt <= 0.:
		return
	var forward = body.basis.z
	var walk = walking and travel > .0001
	var heading = delta.normalized() if walk else forward
	if moving == -1:
		if walk:
			# At a start or reversal the trailing foot swings first.
			if not traveling:
				next = 0 if (feet[0].origin - feet[1].origin).dot(heading) < 0. else 1
			moving = next
			var lead = (feet[1 - moving].origin - body.position).dot(heading) + travel
			distance = clampf(LENGTH * .5 + lead, .23, LENGTH)
		else:
			# Turn in place in small alternating steps instead of rotating
			# both soles around the body centre.
			var largest = 1.
			for i in 2:
				var drift = feet[i].origin - rest(body, i, raised)
				drift.y = 0.
				var yaw = absf(feet[i].basis.z.signed_angle_to(forward, Vector3.UP))
				var error = maxf(drift.length() / .103, yaw / .48)
				if error > largest:
					largest = error
					moving = i
		if moving != -1:
			departure = feet[moving]
			progress = 0.
	traveling = walk
	if moving == -1:
		weight_shift = move_toward(weight_shift, 0., dt * 5.)
		return
	var side = moving * 2. - 1.
	var p = rest(body, moving, raised)
	if walk:
		progress = minf(1., progress + travel / maxf(.23, distance))
		# On a hairpin the planted leg can run out of reach before the
		# predicted landing. Shorten the swing to transfer weight in time.
		var support = feet[1 - moving].origin
		var hip = body.position - body.basis.x * side * .101
		var span = Vector2(hip.x - support.x, hip.z - support.z)
		var ahead = span + Vector2(delta.x, delta.z)
		if ahead.length_squared() > span.length_squared():
			var urgency = clampf((ahead.length() - .21) / .205, 0., 1.)
			progress = maxf(progress, urgency)
		# Intercept the next stance point, following changes in path direction.
		p = (
			body.position
			+ body.basis.x * side * WIDTH
			+ heading * (LENGTH * .5 + (1. - progress) * distance)
		)
	else:
		progress = minf(1., progress + dt * 4.8)
		distance = .32
	landing = ground(body.get_parent(), p, forward)
	var phase = smoothstep(0., 1., progress)
	var lift = sin(PI * progress)
	var pose = departure.interpolate_with(landing, phase)
	pose.origin.y += lift * (.133 if walk else .058)
	# Toe trails on lift-off, then rises before the heel settles.
	var roll = sin(TAU * progress) * (.32 if walk else .115)
	pose.basis = pose.basis * Basis(Vector3.RIGHT, roll)
	weight_shift = -side * lift
	feet[moving] = pose
	if progress >= 1.:
		feet[moving] = landing
		contact = moving
		last_length = departure.origin.distance_to(landing.origin)
		next = 1 - moving
		moving = -1


func pelvis(body):
	var offset = 0.
	for i in 2:
		var ankle = body.transform.affine_inverse() * (feet[i] * ANKLE)
		var across = ankle.x - (i * 2. - 1.) * .101 - .023 * weight_shift
		var available = sqrt(maxf(.15, .803 * .803 - across * across - ankle.z * ankle.z))
		offset = minf(offset, ankle.y + available - .834)
	return clampf(offset, -.17, 0.)
