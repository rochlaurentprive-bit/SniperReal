extends SceneTree
## Exercise the optional escort with live mission geometry and actual saving
## rules. Only the test player is repositioned to isolate the route cases.
var g
var checks = 0
var issues = []
var steps = 0
var arrivals = 0
var longest = 0.
var rates = [10, 24, 60]


func _initialize():
	call_deferred("run")


func expect(ok, reason):
	checks += 1
	if not ok and issues.size() < 16:
		issues.append([g.mission, reason])


func place(p):
	g.pos = g.world.floor_at(p)
	g.cam.position = g.pos + Vector3.UP * 1.65


func start(index):
	g.change("menu")
	g.mission = index
	g.setup()
	g.deploy()
	g.change("play")
	place(g.spawn)
	return g.courier


func pad():
	var e = InputEventJoypadButton.new()
	e.device = 3
	e.pressed = true
	e.button_index = JOY_BUTTON_DPAD_DOWN
	g._input(e)
	e.pressed = false
	g._input(e)


func test_order(index):
	var c = start(index)
	expect(c.body and c.mode == c.WAITING and c.distance <= 8. and c.body.unarmed, "spawn")
	var start_pos = c.body.position
	place(g.spawn - Vector3.RIGHT * 20)
	pad()
	expect(c.mode == c.WAITING, "too far")
	place(g.spawn)
	g.cam.look_at(c.body.position + Vector3.UP * .86)
	g.yaw = g.cam.rotation.y
	g.pitch = g.cam.rotation.x
	g.shoot()
	expect(g.shots == 0 and g.mag == 5 and g.cool == 0., "friendly")
	pad()
	expect(c.mode == c.FOLLOW, "join")
	for n in 45:
		g._process(1. / 24.)
	expect(
		c.body.position.distance_to(start_pos) > 1. and g.gun.carry.weight.y > .95,
		"lower and follow"
	)
	pad()
	var before = c.body.transform
	for n in 25:
		g._process(1. / 24.)
	expect(c.mode == c.HOLD and c.body.squat == 1. and c.body.position == before.origin, "stop")
	pad()
	g.change("pause")
	before = c.body.transform
	var cue = c.greeting
	for n in 12:
		g._process(.1)
	expect(c.greeting == cue and before == c.body.transform, "pause")
	g.action("accept")
	g.action("map")
	g._process(.1)
	expect(g.chart.active and c.greeting == cue and c.body.transform == before, "map")
	g.chart.close(g)
	var old = c.body
	g.action("restart")
	expect(not is_instance_valid(old) and c.mode == c.WAITING and not c.solved, "restart")
	g.change("play")
	place(g.spawn)
	g.action("escort")
	g.stage = g.route.size() - 1
	place(g.target() + Vector3.BACK)
	for n in 45:
		g.objectives(.1)
	expect(c.at_exit and g.state == "play" and index not in g.record.escorted, "delayed")
	g.action("escort")
	g.objectives(.1)
	expect(g.state == "win" and not c.solved and index not in g.record.escorted, "leave solo")


func escort(index, rate):
	var c = start(index)
	g.action("escort")
	g.stage = g.route.size() - 1
	place(g.target() + Vector3.BACK)
	var dt = 1. / rate
	var max_step = 0.
	for n in rate * 110:
		g.elapsed += dt
		var prior = c.body.position
		c.step(g, dt)
		steps += 1
		max_step = maxf(max_step, prior.distance_to(c.body.position) / dt)
		expect(c.body.transform.is_finite() and max_step < 4.6, "pace")
		if c.walking:
			for block in g.world.blocks:
				if block.grow(.265).has_point(c.body.position + Vector3.UP * .64):
					expect(false, ["inside", c.body.position])
					break
		g.objectives(dt)
		if g.state == "win":
			arrivals += 1
			longest = maxf(longest, c.traveled)
			break
	expect(
		g.state == "win" and c.solved and g.record.support(g.zone),
		["exit", rate, c.body.position, g.pos, c.traveled]
	)
	print("ARRIVAL ", index, " ", rate, " Hz ", c.traveled, " m ", g.elapsed, " s")


func record():
	var cfg = ConfigFile.new()
	g.record.write(cfg)
	var copy = ConfigFile.new()
	expect(copy.parse(cfg.encode_to_text()) == OK, "syntax")
	var book = preload("res://service_record.gd").new()
	book.read(copy)
	expect(book.escorted == [1, 6, 11, 16, 21] and book.count() == g.record.count(), "save")
	copy.set_value("campagne", "liaisons", [1, 1, 0, 2, 16, 21, -4, 99, "11"])
	book.read(copy)
	expect(book.escorted == [1, 16, 21], "filter")
	book.read(ConfigFile.new())
	expect(book.escorted.is_empty(), "legacy")


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	g.record.escorted.clear()
	for region in 5:
		var index = region * 5 + 1
		start(index - 1)
		expect(g.lure.stock == 3 and not g.courier.body, "no support")
		test_order(index)
		for rate in rates:
			escort(index, rate)
		for n in 5:
			var c = start(region * 5 + n)
			expect(g.lure.stock == 4 and (is_instance_valid(c.body) == (n == 1)), "support")
			expect(not c.solved and c.mode == c.WAITING, "clear attempt")
		await process_frame
	record()
	expect(arrivals == 15, "arrivals")
	print(
		"COURIER ",
		checks,
		" checks, ",
		steps,
		" steps, ",
		arrivals,
		" arrivals, max ",
		longest,
		" m, issues ",
		issues
	)
	await g.finish_recording(0 if issues.is_empty() else 1)
