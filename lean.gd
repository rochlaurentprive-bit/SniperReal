extends RefCounted
## Lateral upper body movement. The player's feet never follow the camera.
const REACH = .43
const LOW_REACH = .32
const DROP = .076
const ROLL = .145
const RATE = 15.
var side = 0
var amount = 0.
var velocity = 0.
var limited = false
var offset = Vector3.ZERO
var roll = 0.


func reset(g):
	# A new device can send a shot before the next simulation tick.
	if offset != Vector3.ZERO:
		g.cam.position -= offset
		g.cam.rotation.z = 0.
	side = 0
	amount = 0.
	velocity = 0.
	offset = Vector3.ZERO
	roll = 0.
	limited = false


func toggle(g, direction):
	if g.state != "play" or g.chart.active or g.reload_time > 0. or g.reload_pending:
		return
	side = 0 if side == direction else direction
	g.sprint = false


func active():
	return side != 0 or amount != 0.


func clearance(eye, travel, vicinity):
	# The cache already pads solids by 4 cm. Reserve another 7 cm for
	# the near plane and sweep the full height of the curved head path.
	var scale_ = 1.
	for box in vicinity:
		var safe = box.grow(.07)
		safe.size.y += DROP
		var point = safe.intersects_segment(eye, eye + travel)
		if point != null:
			scale_ = minf(scale_, maxf(0., eye.distance_to(point) - .002) / travel.length())
	return scale_


func advance(g, dt):
	if not active():
		return
	if g.reload_time > 0. or g.reload_pending or (g.sprint and not g.scope and not g.crouch):
		side = 0
	var reach = LOW_REACH if g.crouch else REACH
	var eye = g.cam.position
	var right = Vector3.RIGHT.rotated(Vector3.UP, g.yaw)
	var solids = g.gun.carry.nearby(eye, g.world.blocks)
	var limit = clearance(eye, right * reach * side, solids) if side != 0 else 1.
	limited = limit < .98
	var goal = side * limit
	# Closed-form critical damping. Restrict the current pose too, in case
	# the player turns toward a wall while returning from the opposite side.
	var error = amount - goal
	var b = velocity + RATE * error
	var decay = exp(-RATE * dt)
	amount = goal + (error + b * dt) * decay
	velocity = (velocity - RATE * b * dt) * decay
	var ceiling = limit
	if amount * side <= 0. and amount != 0.:
		ceiling = clearance(eye, right * reach * signf(amount), solids)
	if absf(amount) > ceiling:
		amount = signf(amount) * ceiling
		velocity = 0.
	if side == 0 and absf(amount) < .0001 and absf(velocity) < .002:
		amount = 0.
		velocity = 0.
	offset = right * reach * amount - Vector3.UP * DROP * amount * amount
	roll = -ROLL * amount * lerpf(1., .6, g.ads)
	g.cam.position += offset
	g.cam.rotation.z = roll
