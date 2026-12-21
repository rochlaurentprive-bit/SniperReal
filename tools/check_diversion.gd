extends SceneTree
## Isolated perception and projectile regression. Works with --main-pack.
var g
var l
var checks = 0
var issues = []
var terrain = 0
var solid = 0
var flights = 0
var deviations = 0.
var first = {}


func _initialize():
	call_deferred("run")


func expect(ok, what):
	checks += 1
	if not ok and issues.size() < 20:
		issues.append(what)


func controller(id, down):
	var event = InputEventJoypadButton.new()
	event.device = id
	event.button_index = JOY_BUTTON_RIGHT_SHOULDER
	event.pressed = down
	g._input(event)


func inputs():
	var ctrl = preload("res://check_controls.gd").new()
	g.hud.buttons["pebble"] = Rect2(500, 200, 84, 84)
	var p = Vector2(535, 241)
	ctrl.finger(g, 3, p, true)
	expect(l.owner == 3 and g.right_id == 3, "touch")
	ctrl.finger(g, 4, p, true)
	ctrl.finger(g, 4, p, false)
	expect(l.owner == 3 and l.stock == 3, "finger isolation")
	var pitch = g.pitch
	ctrl.drag(g, 3, p)
	expect(g.pitch != pitch, "drag")
	g.action("fire")
	expect(g.mag == 5 and g.shots == 0, "no shot")
	ctrl.finger(g, 3, p, false, true)
	expect(l.owner == -1 and l.stock == 3 and g.right_id < 0, "cancel")
	controller(9, true)
	expect(l.owner == l.GAMEPAD, "RB")
	controller(10, false)
	expect(l.owner == l.GAMEPAD, "other pad")
	g.controller(9, false)
	expect(g.state == "pause" and l.owner == -1 and l.stock == 3, "disconnect")
	g.change("play")
	controller(9, true)
	controller(9, false)
	expect(l.stock == 2 and l.age == 0., "release")
	g.change("pause")
	g.tick(.1)
	expect(l.age == 0. and not l.stone.visible, "pause")
	g.change("play")
	for i in 38:
		g.tick(.1)
	expect(l.age == -1. and not l.stone.visible, "resume")
	var ev = InputEventKey.new()
	ev.keycode = KEY_G
	for count in [1, 0, 0]:
		ev.pressed = true
		g._input(ev)
		ev.pressed = false
		g._input(ev)
		expect(l.stock == count and g.shots == 0, "keyboard")
		for i in 38:
			g.tick(.1)
	g.deploy()
	g.change("play")
	expect(l.stock == 3 and l.curve.is_empty() and not l.stone.visible, "restart")
	g.scope = true
	controller(9, true)
	expect(l.owner == -1, "scope")
	g.scope = false
	g.mag = 3
	g.reload_gun()
	controller(9, true)
	expect(l.owner == -1, "reload")


func sample(hz, angle, elevation):
	g.deploy()
	g.change("play")
	g.yaw = angle
	g.pitch = elevation
	g.crouch = angle > .1
	g.tick(.01)
	l.begin(g, 2)
	var preview = l.curve[-1]
	var key = Vector3(g.zone, angle, elevation)
	if first.has(key):
		deviations = maxf(deviations, preview.distance_to(first[key]))
	else:
		first[key] = preview
	expect(l.length_s > 0. and l.length_s < 3., ["range", key])
	if l.wall:
		solid += 1
		var found = false
		for b in g.world.blocks:
			found = found or b.grow(l.RADIUS + .001).has_point(preview)
		expect(found, ["wall", key])
	else:
		terrain += 1
		expect(
			absf(preview.y - g.world.height(preview.x, preview.z) - l.RADIUS) < .004, ["floor", key]
		)
	for n in range(1, l.curve.size() - 1):
		var p = l.curve[n]
		expect(p.y > g.world.height(p.x, p.z), ["underground", key])
	l.release(g, 2)
	g.yaw += .9
	var dt = 1. / hz
	var time = 0.
	while l.age >= 0. and time < 4.:
		g.present_weapon(dt, 0.)
		l.tick(g, dt)
		time += dt
		if l.age >= l.SWING:
			expect(l.stone.position.distance_to(l.at(l.age - l.SWING)) < .0001, "drift")
			expect(g.patrol.heard == 0, "early noise")
	expect(absf(time - l.SWING - l.length_s) <= dt + .001, ["time", hz, key])
	expect(
		l.ripple > 0. and not l.stone.visible and l.stock == 2 and l.curve[-1] == preview, "arrival"
	)
	expect(g.shots == 0 and g.downs == 0 and g.mag == 5 and g.stage == 0, "no damage")
	flights += 1


func listening(hz):
	g.deploy()
	g.change("play")
	var ai = g.patrol
	var lead = g.enemies[1]
	var mate = g.enemies[0]
	var point = g.world.floor_at(Vector3(-2, 0, 18))
	var dt = 1. / hz
	expect(ai.divert(g, point, 1.) == 0, "too quiet")
	expect(ai.divert(g, point, 17.) == 2, ["listeners", hz])
	expect(lead.task == ai.CHECK and mate.task == ai.WATCH, "roles")
	expect(ai.divert(g, point, 17.) == 0, "ignore repeat")
	var here = lead.body.position
	var peak = 0.
	for i in hz * 5:
		ai.step(g, dt, 0.)
		if lead.body.glance > 0.:
			expect(lead.path.is_empty() and lead.inspect > 0., "look down on arrival")
		peak = maxf(peak, lead.body.glance)
		if i < int(hz * .4):
			expect(lead.body.position == here, "reaction")
		expect(mate.body.position == mate.start and lead.memory == point, "snapshot")
	expect(lead.body.position.distance_to(here) > 1. and peak > .9, "inspect")
	expect(ai.diverted and g.hp == 100 and ai.contacts == 0, "no shared identification")
	expect(lead.body.glance == 0., "look up again")
	for i in hz * 4:
		ai.step(g, dt, 0.)
	expect(lead.task == ai.NONE and mate.task == ai.NONE and not ai.diverted, "finished")
	expect(ai.divert(g, point, 17.) == 0, "cooldown")
	ai.reset(g.enemies)
	ai.divert(g, point, 17.)
	ai.noise(g, g.pos, 98., 8.)
	expect(lead.task == ai.NONE and mate.task == ai.NONE, "report precedence")
	ai.reset(g.enemies)
	g.pos = g.world.floor_at(Vector3(0, 0, 19))
	g.cam.position = g.pos + Vector3.UP * 1.65
	ai.divert(g, point, 17.)
	for i in hz:
		ai.notice(g, mate, dt, 0.)
	expect(mate.task == ai.NONE and mate.mode == ai.CONTACT, "visible")
	var seen = mate.memory
	ai.divert(g, point, 17.)
	g.pos = g.world.floor_at(Vector3(4.8, 0, 53))
	g.cam.position = g.pos + Vector3.UP * 1.65
	ai.notice(g, mate, dt, 0.)
	ai.noise(g, point, 24., 3.)
	expect(
		mate.mode == ai.SEARCH and mate.memory == seen and lead.memory == seen, "contact priority"
	)


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	g.testing = true
	l = g.lure
	for zone in 5:
		g.change("menu")
		g.mission = zone * 5
		g.setup()
		g.deploy()
		g.change("play")
		if zone == 0:
			inputs()
		for hz in [10, 24, 30, 60, 90]:
			if zone == 0:
				listening(hz)
			for pair in [[0., .13], [-.35, -.11], [-.32, -.32], [.49, .3], [1.5, -.42], [-1.3, .7]]:
				sample(hz, pair[0], pair[1])
	expect(solid > 0 and terrain > 0 and deviations < .001, "coverage")
	print(
		"DIVERSION ",
		checks,
		" tests ",
		flights,
		" throws ",
		terrain,
		" ground ",
		solid,
		" blocked drift ",
		deviations,
		" issues ",
		issues
	)
	await g.finish_recording(0 if issues.is_empty() else 1)
