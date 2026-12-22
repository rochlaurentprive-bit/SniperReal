extends RefCounted
## Shots use live level coordinates and the same lens as the playable camera.
const Airlift = preload("res://airlift.gd")
const REVEAL = 3.25
const RETURN = 5.5
const DURATION = 8.
var opening
var set_piece
var motor
var rotors = []


func begin(g):
	clear()
	opening = preload("res://overture.gd").new()
	opening.begin(g)
	if g.zone == 0:
		set_piece = g.model.group(g.world, Vector3.ZERO)
		Airlift.build_plane(g.model, set_piece, rotors)
		motor = g.sound("transport", -3, g.spawn)
		if motor:
			motor.unit_size = 79.
	elif g.zone == 2:
		set_piece = g.model.group(g.world, Vector3.ZERO)
		var feather = g.world.mat("171c20")
		for i in 14:
			var bird = g.model.group(set_piece, Vector3.ZERO)
			bird.rotation.y = -1.04 + .25 * sin(i * 2.)
			for side in [-1., 1.]:
				var wing = g.model.group(bird, Vector3.ZERO)
				g.model.oval(wing, Vector3(.237 * side, 0, 0), Vector3(.55, .067, .216), feather)
				var tip = g.model.oval(
					wing, Vector3(.55 * side, -.065, .066), Vector3(.37, .056, .153), feather
				)
				tip.rotation.z = -.43 * side
			g.model.oval(bird, Vector3.ZERO, Vector3(.113, .135, .51), feather)


func clear():
	if opening:
		opening.clear()
		opening = null
	clear_set()


func clear_set():
	if is_instance_valid(motor):
		motor.stop()
		motor.queue_free()
	motor = null
	if is_instance_valid(set_piece):
		set_piece.free()
	set_piece = null
	rotors.clear()


func sample(g, seconds):
	var center = g.World.SITES[g.site()]
	if seconds < REVEAL:
		establish(g, center, seconds / REVEAL)
		opening.sample(g, seconds)
		return
	if opening:
		if g.zone >= 2 and seconds < DURATION:
			opening.tail(g, seconds)
			clear_set()
		else:
			clear()
	if seconds < RETURN:
		reveal(g, center, (seconds - REVEAL) / (RETURN - REVEAL))
	else:
		approach(g, center, clampf((seconds - RETURN) / (DURATION - RETURN), 0., 1.))


func establish(g, center, u):
	var flip = 1. if (g.site() + g.zone) % 2 == 0 else -1.
	var p = g.world.floor_at(center + Vector3(-flip * 32, 0, -13))
	var focus = g.world.floor_at(center)
	var lens = 40.
	var s = u * REVEAL
	match g.zone:
		0:
			g.cam.position = focus + Vector3(-18. + u * 24., 14. - u * 4., 33. - u * 8.)
			g.cam.look_at(focus + Vector3(4. + u * 4., 15. + u * 1.5, -12.))
			set_piece.position = focus + Vector3(-62. + 44. * s, 32. + s, -54. - 5. * s)
			for hub in rotors:
				hub.rotation.z = s * 44.
			if is_instance_valid(motor):
				motor.position = set_piece.position
				motor.pitch_scale = 1.08 - .19 * u
				motor.volume_db = -3. - 48. * smoothstep(.69, 1., u)
		1:
			g.cam.position = p + Vector3(flip * (11. + u * 11.), 9. + 5. * u, 24. - u * 5.)
			g.cam.look_at(p + Vector3(flip * (6. + 5. * u), 12.8, 0.))
			lens = 44.
		2:
			g.cam.position = focus + Vector3(-1.8 + 4. * u, 12. + 3. * u, 54. - 16. * u)
			g.cam.look_at(focus + Vector3(0., 13. + 3. * u, 0.))
			for i in set_piece.get_child_count():
				var bird = set_piece.get_child(i)
				var t = s - .07 * i
				bird.position = (
					focus
					+ Vector3(
						-9. + t * 6.8,
						14. + 2.2 * t + sin(i * 3.75) * 2.,
						24. - 4. * t + 4. * sin(i * 1.8)
					)
				)
				var beat = sin(t * (16. + cos(i)) + i)
				bird.get_child(0).rotation.z = -.28 - beat * .74
				bird.get_child(1).rotation.z = .28 + beat * .74
		3:
			g.cam.position = (
				g.world.floor_at(center + Vector3(3.2 - 4.6 * u, 0, 51. - 15. * u))
				+ Vector3.UP * (1.25 + 2.9 * u)
			)
			g.cam.look_at(focus + Vector3(-1., 6. - u * 2., 7.))
			lens = 48.
		4:
			g.cam.position = p + Vector3(flip * (41. - u * 23.), 17. + u * 8., 50. - u * 10.)
			g.cam.look_at(p + Vector3(6. + flip * (11. + u * 4.), 13., -11.))
			lens = 43.
	g.cam.fov = lens - u * 2.


func subject(g):
	if g.goal() == "A":
		return g.target() + Vector3.UP * 3.3
	if g.goal() == "V":
		return g.enemies[3 * g.site()].start + Vector3.UP * 1.25
	return g.target()


func reveal(g, center, u):
	if g.delivery:
		g.delivery.show()
		g.delivery.preview(lerpf(-4.75, -2.5, u))
	var aim = subject(g)
	var eye = aim + Vector3(-1.6 + u * 3., 2.25 - u * 1.24, 9. - 1.8 * u)
	match g.goal():
		"S":
			# Keep the face and the stock in the letterboxed opening shot.
			g.cam.position = aim + Vector3(-.83 + u * 1.56, .22 - u * .13, 3.45 - .45 * u)
			g.cam.look_at(aim + Vector3(.20 - .14 * u, .078, 0.))
			g.cam.fov = 25. - 2.5 * u
			return
		"D":
			eye = aim + Vector3(2.7 - u * 1.7, 1.2 - u * .55, 3.)
		"R", "H":
			var rig = g.receiver if g.goal() == "H" else g.radios[g.site()]
			var arc = Vector3(-.92 + 1.42 * u, .54 - .35 * u, 2.57 - .34 * u)
			g.cam.position = aim + rig.basis * arc
			g.cam.look_at(aim + rig.basis * Vector3(.12 * u, -.014, .24))
			g.cam.fov = 31. - u * 1.8
			return
		"A":
			eye = aim + Vector3(17. - 8. * u, 6. - 4.5 * u, 17. + u * 3.)
		"V":
			eye = (
				g.world.floor_at(center + Vector3(2. - 3. * u, 0, 26. - 4. * u))
				+ Vector3.UP * (4.1 - u)
			)
	g.cam.position = eye
	g.cam.look_at(aim + Vector3(.48 - .4 * u, 0., 0.))
	g.cam.fov = 34. - u * 3.


func approach(g, center, u):
	var eye = g.spawn + Vector3.UP * 1.65
	var inward = Vector3(center.x - eye.x, 0., center.z - eye.z).normalized()
	var side = inward.cross(Vector3.UP)
	var high = eye + inward * 5. + side * 1.55 + Vector3.UP * 4.5
	g.cam.position = high.bezier_interpolate(eye + inward * 2. + Vector3.UP * 3.7, eye, eye, u)
	var align = smoothstep(0., .97, u)
	g.cam.rotation = Vector3(
		lerpf(-.105, g.pitch, align),
		lerp_angle(atan2(-inward.x, -inward.z) - .09, g.yaw, align),
		0.
	)
	g.cam.fov = lerpf(39., 54., align)
	if g.delivery:
		g.delivery.show()
		g.delivery.preview((u - 1.) * (DURATION - RETURN))
