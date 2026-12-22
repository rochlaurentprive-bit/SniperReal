extends SceneTree
## Exercise actual viewmodel poses through the campaign, and check that
## neither the proximity query nor animation can steer the game camera.
var g
var checks = 0
var issues = []
var largest = 0.
var at_speed = 0.


func _initialize():
	call_deferred("run")


func expect(ok, reason):
	checks += 1
	if not ok and issues.size() < 12:
		issues.append([g.mission, reason])


func rates(rate):
	var gun = g.gun
	var c = gun.carry
	var dt = 1. / rate
	var camera = g.cam.transform
	var run = Vector2(0, -6.6)
	gun.reset()
	for i in rate:
		var prev = gun.basis
		c.advance(dt, run, true, 0., false, false)
		gun.follow(dt, Vector2.ZERO, 6.6)
		gun.pose(i * dt, 0., 0., 0., 0., 0., 0.)
		var angle = prev.get_rotation_quaternion().angle_to(gun.basis.get_rotation_quaternion())
		largest = maxf(largest, angle)
		expect(angle < .34 and gun.transform.is_finite(), "run continuity")
		expect(absf(gun.basis.determinant() - 1.) < .0001, "rigid")
		if i == rate / 2 - 1:
			var ref = 1. - (1. + 8.5) * exp(-8.5)
			expect(absf(c.weight.x - ref) < .00001, "clock")
	expect(c.weight.x > .99 and gun.rotation.y > .59 and gun.rotation.x < -.06, "low")
	at_speed = maxf(at_speed, absf(gun.stride - fmod(6.6 * PI / 1.64, TAU)))
	for i in rate:
		c.advance(dt, Vector2.ZERO, true, 1., false, false)
		gun.follow(dt, Vector2.ZERO, 0.)
		gun.pose(1. + i * dt, 0., 0., 0., 0., 0., 0.)
		expect(c.weight.x + c.weight.y < 1.001, "blend")
	expect(c.weight.y > .99 and gun.rotation.y > .97, "tuck")
	g.ads = 0.
	g.scope = true
	for i in ceili(.25 * rate):
		c.advance(dt, run, true, 1., true, false)
		g.present_weapon(dt, 1.6)
		if g.ads >= .74:
			expect(
				(
					gun.position.is_equal_approx(Vector3(0, -.082, -.149))
					and gun.basis.is_equal_approx(Basis.IDENTITY)
				),
				"glass"
			)
	expect(not gun.visible and c.weight.length() < .01, "priority")
	g.scope = false
	g.ads = 0.
	for i in rate:
		c.advance(dt, Vector2.ZERO, true, 0., false, false)
	expect(c.weight.length() < .0001, "stopped")
	expect(g.cam.transform == camera, "camera")
	for side in [-1., 1.]:
		c.reset()
		for i in rate:
			c.advance(dt, Vector2(3.65 * side, 0.), true, 0., false, false)
		expect(c.weight.x == 0. and signf(c.side) == side, "lateral")
	c.reset()
	var wall = AABB(Vector3(-1., -2., -.6), Vector3(2., 3., .2))
	var blocks = [wall]
	var eye = Transform3D.IDENTITY
	for i in range(35, -1, -1):
		eye.origin.z = i * .1
		var value = c.proximity(eye, blocks)
		var desired = 1. - smoothstep(.42, c.REACH, eye.origin.z + .355)
		expect(absf(value - desired) < .0001, "near cache")
	eye.basis = Basis(Vector3.UP, PI)
	expect(c.proximity(eye, blocks) == 0., "behind")
	expect(blocks[0] == wall, "solids")
	c.reset()


func play_mission():
	g.change("play")
	var gun = g.gun
	var c = gun.carry
	g.elapsed = 1.
	g.controls.select_device(g, false, 7)
	for i in 8:
		g.walk = g.controls.poll(g, 1. / 24., Vector2.UP, Vector2.ZERO, 0., 0., false, true)
		g._process(1. / 24.)
	expect(g.sprint and c.weight.x > .93, "L3")
	var stored = c.weight
	g.change("pause")
	g._process(.1)
	expect(stored == c.weight, "pause")
	g.change("play")
	g.walk = Vector2.ZERO
	g.crouch = true
	g.sprint = true
	for i in 12:
		g._process(1. / 24.)
	expect(c.weight.x < .01, "crouch")
	g.crouch = false
	for i in 12:
		c.advance(1. / 24., Vector2.UP * 6.6, true, 0., false, false)
	g.shoot()
	expect(g.shots == 1 and g.mag == 4 and g.kick == 1, "instant shot")
	g.present_weapon(0., 0.)
	expect(absf(gun.rotation.y - .081) < .001, "recoil priority")
	g.reload_gun()
	for i in 105:
		g._process(1. / 24.)
	expect(g.mag == 5 and g.reserve == 29 and not g.reload_pending, "reload")
	g.deploy()
	expect(
		c.weight == Vector2.ZERO and c.velocity == Vector2.ZERO and c.vicinity.is_empty(), "reset"
	)


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for i in 25:
		g.change("menu")
		g.mission = i
		g.setup()
		g.economy = i % 2 == 1
		g.quality()
		g.deploy()
		g.change("play")
		g.elapsed = 1.
		if i % 5 == 0:
			for rate in [24, 30, 60, 90, 120]:
				rates(rate)
		play_mission()
		await process_frame
	expect(at_speed < .0001, "stride")
	print(
		"CARRY ",
		checks,
		" checks, 25 missions, max step ",
		rad_to_deg(largest),
		" deg, stride error ",
		at_speed,
		", issues ",
		issues
	)
	await g.finish_recording(0 if issues.is_empty() else 1)
