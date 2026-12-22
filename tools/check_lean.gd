extends "check_courier.gd"
## Test real sightlines in both directions and the damped camera sweep against
## each front's geometry, including turns, abrupt changes and interrupted input.
var input = preload("res://check_controls.gd").new()
var angles = 0
var poses = 0
var walls = 0


func move_eye(eye, dt):
	g.cam.position = eye
	g.cam.rotation = Vector3(g.pitch, g.yaw, 0.)
	g.controls.lean.advance(g, dt)
	poses += 1


func cover():
	var e = g.enemies[0]
	var ref = e.body.position + g.Patrol.EYE
	for mirror in [-1, 1]:
		var lean = g.controls.lean
		place(Vector3(mirror * 24.10, 0., 17.27))
		var base = g.cam.position
		var delta = ref - base
		g.yaw = atan2(-delta.x, -delta.z)
		e.body.rotation.y = atan2(-delta.x, -delta.z)
		expect(not g.clear_path(base, ref) and not g.patrol.sees(g, e, 0.), "hidden")
		input.button(g, 4, JOY_BUTTON_DPAD_LEFT if mirror == 1 else JOY_BUTTON_DPAD_RIGHT)
		for i in 32:
			move_eye(base, 1. / 60.)
		expect(lean.side == -mirror, "d-pad")
		expect(g.clear_path(g.cam.position, ref), "exposed player")
		expect(g.patrol.sees(g, e, 0.), "guard reciprocity")
		lean.reset(g)
		expect(g.cam.position.is_equal_approx(base) and not g.patrol.sees(g, e, 0.), "hidden again")
		angles += 1


func motion(rate):
	var ctrl = g.controls
	var l = ctrl.lean
	var start_pos = g.pos
	var dt = 1. / rate
	for crouch in [false, true]:
		g.crouch = crouch
		var eye = start_pos + Vector3.UP * (1.07 if crouch else 1.65)
		g.yaw = .73
		for sign_ in [-1, 1]:
			g.action("lean_left" if sign_ < 0 else "lean_right")
			var prev = 0.
			for i in rate:
				move_eye(eye, dt)
				expect(sign_ * l.amount >= prev and absf(l.amount) <= 1., "monotonic")
				prev = sign_ * l.amount
				expect(absf(l.roll) <= l.ROLL and g.cam.position.y <= eye.y, "roll")
				expect(g.pos == start_pos and g.shots == 0, "drift")
			var right = Vector3.RIGHT.rotated(Vector3.UP, g.yaw)
			var reach = l.LOW_REACH if crouch else l.REACH
			expect(absf(l.offset.dot(right) - sign_ * reach) < .0001, ["reach", rate, l.amount])
			g.ads = 1.
			move_eye(eye, dt)
			expect(absf(l.roll) <= l.ROLL * .601, "scope stability")
			g.ads = 0.
			g.action("lean_left" if sign_ < 0 else "lean_right")
			for i in rate:
				move_eye(eye, dt)
			expect(not l.active() and l.offset == Vector3.ZERO, "center")
	g.crouch = false


func wall_sweep():
	var l = g.controls.lean
	var world_copy = g.world.blocks.duplicate()
	var full = []
	for b in world_copy:
		full.append(b.grow(.045))
	for hood in g.gun.carry.bonnets:
		full.append(hood.grow(.04))
	for b in world_copy:
		if b.size.y < 2.5 or b.size.x < 3.:
			continue
		var eye = Vector3(b.position.x - .36, b.get_center().y, b.get_center().z)
		l.side = 1
		g.yaw = PI
		for i in 10:
			move_eye(eye, .08)
		g.yaw = 0.
		move_eye(eye, .016)
		expect(l.limited and l.offset.x < .26, "turn into wall")
		for yaw in [.2, -.19, 0.]:
			g.yaw = yaw
			move_eye(eye, .08)
			var travel = Vector3.RIGHT.rotated(Vector3.UP, yaw) * l.REACH
			var reference = l.clearance(eye, travel, full)
			expect(absf(l.amount) <= reference + .0001, "cache")
			expect(not b.grow(.10).has_point(g.cam.position), "near plane")
		l.reset(g)
		walls += 1
	expect(g.world.blocks == world_copy, "geometry")


func interruption():
	var c = g.controls
	var l = c.lean
	g.change("play")
	var eye = g.pos + Vector3.UP * 1.65
	c.select_device(g, true)
	g.hud.buttons["lean_left"] = Rect2(220, 420, 80, 80)
	g.hud.buttons["fire"] = Rect2(1100, 420, 90, 90)
	input.finger(g, 1, Vector2(260, 460), true)
	move_eye(eye, .1)
	expect(l.side == -1 and l.amount < 0, "touch")
	input.finger(g, 1, Vector2(260, 460), false, true)
	expect(l.side == 0, "cancel")
	g.action("lean_right")
	move_eye(eye, .1)
	c.values[8] = 1
	g.scope = true
	input.finger(g, 5, Vector2(1140, 450), true)
	expect(c.trigger.owner == 5, "staged")
	input.button(g, 7, JOY_BUTTON_DPAD_LEFT)
	input.finger(g, 5, Vector2(1140, 450), false)
	expect(not g.touch and l.side == -1 and c.pressed.is_empty(), "transfer")
	expect(not c.trigger.pending and not c.armed and not g.scope and g.shots == 0, "safe")
	move_eye(eye, .1)
	g.controller(7, false)
	expect(g.state == "pause" and not l.active() and l.roll == 0., "disconnect")
	g.change("play")
	g.action("lean_right")
	move_eye(eye, .1)
	g.action("map")
	expect(g.chart.active and not l.active(), "map")
	g.chart.close(g)
	g.change("play")
	for event in ["run", "reload"]:
		g.mag = 3
		g.action("lean_left")
		move_eye(eye, .1)
		g.action(event)
		move_eye(eye, .1)
		expect(l.side == 0, event)
		l.reset(g)
		g.sprint = false
	c.values = c.DEFAULTS.duplicate()


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for m in 25:
		start(m)
		if m == 0:
			cover()
			place(g.spawn)
		motion([12, 24, 30, 60, 90][m % 5])
		if m % 5 == 0:
			wall_sweep()
		interruption()
		await process_frame
	print(
		"LEAN ",
		checks,
		" checks, ",
		poses,
		" poses, ",
		walls,
		" walls, ",
		angles,
		" sightlines, issues ",
		issues
	)
	await g.finish_recording(0 if issues.is_empty() else 1)
