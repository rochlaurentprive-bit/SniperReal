extends "check_courier.gd"
## Stop from either side of every seating event. The inventory, clock and
## glove must match the unabridged gesture up to the selected closing point.
var input = preload("res://check_controls.gd").new()
var cases = 0
var max_gap = 0.


func press(device):
	match device:
		0:
			input.button(g, 3, JOY_BUTTON_X)
		1:
			var e = InputEventKey.new()
			e.keycode = KEY_R
			e.pressed = true
			g._input(e)
			e.echo = true
			g._input(e)
		2:
			# Headless rasterization is disabled. Supply only the hit rectangle.
			g.hud.buttons["reload"] = Rect2(300, 160, 80, 80)
			input.finger(g, 5, Vector2(340, 200), true)
			input.finger(g, 5, Vector2(340, 200), false)


func advance(dt):
	g.elapsed += dt  # Match the gameplay clock, including the initial rifle raise.
	g.advance_weapon(dt)
	g.present_weapon(dt, 0.)


func interrupt(dt, initial, stock, last, offset):
	g.mag = initial
	g.reserve = stock
	var device = cases % 3
	press(device)
	var count = mini(5 - initial, stock)
	expect(g.feed_count == count and g.reload_time > 0., "begin")
	var duration = g.Rifle.READY + g.Rifle.FEED * last + g.Rifle.SHUT
	var until = g.Rifle.READY + g.Rifle.FEED * (last - 1) + offset
	var at = 0.
	while at < until:
		var tick = minf(dt, until - at)
		advance(tick)
		at += tick
	var glove = g.gun.glove.transform
	var held = g.gun.round_in.visible
	var ammo = g.mag
	press((device + 1) % 3)
	expect(is_equal_approx(g.reload_total, duration) and g.feed_count == last, "last")
	expect(is_equal_approx(g.reload_time, duration - at), "clock")
	expect(g.mag == ammo, "no credit")
	advance(0.)
	var gap = glove.origin.distance_to(g.gun.glove.position)
	max_gap = maxf(max_gap, gap)
	expect(gap < .00001 and held == g.gun.round_in.visible, "continuous")
	g.economy = not g.economy
	g.quality()
	expect(g.gun.glove.transform.is_equal_approx(glove), "swap")
	g.change("pause")
	var time = g.reload_time
	g._process(.1)
	expect(time == g.reload_time and g.mag == ammo, "pause")
	g.change("play")
	var shots = g.shots
	var guard = 0
	while g.reload_time > 0. and guard < 300:
		guard += 1
		press(device)
		g.action("fire")
		g.action("scope")
		expect(g.shots == shots and not g.scope and g.feed_count == last, "lock")
		advance(dt)
		expect(g.mag + g.reserve == initial + stock and g.mag <= initial + last, "budget")
	expect(g.mag == initial + last and g.reserve == stock - last, "final")
	expect(
		g.reload_time == 0. and not g.gun.round_in.visible and not g.gun.extracted.visible, "ready"
	)
	cases += 1


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for zone in 5:
		start(zone * 5)
		var dt = 1. / [10., 24., 30., 60., 120.][zone]
		for pair in [[0, 30], [1, 2], [2, 3], [3, 30], [4, 1]]:
			for last in range(1, mini(5 - pair[0], pair[1]) + 1):
				for offset in [.001, .18, .429, .431, .679]:
					interrupt(dt, pair[0], pair[1], last, offset)
		g.mag = 0
		g.reserve = 5
		press(0)
		press(0)
		expect(g.feed_count == 1, "opening")
		advance(2.)
		expect(g.mag == 1 and g.reserve == 4, "coarse tick")
		g.cool = g.Rifle.CYCLE
		press(0)
		expect(g.reload_pending, "queued")
		press(2)
		expect(not g.reload_pending, "cancel pending")
		advance(.45)
		expect(g.gun.extracted.visible and not g.gun.spent.visible, "extract")
		advance(.069999)
		var before = g.gun.extracted.global_position
		advance(.000002)
		expect(not g.gun.extracted.visible and g.gun.spent.visible, "release")
		expect(before.distance_to(g.gun.spent.global_position) < .0001, "handoff")
		advance(1.)
		expect(g.mag == 1 and g.reload_time == 0. and not g.gun.spent.visible, "unloaded")
		press(0)
		advance(.95)
		press(0)
		g.deploy()
		expect(
			g.feed_count == 0 and g.inserted == 0 and g.mag == 5 and not g.gun.extracted.visible,
			"restart"
		)
		await process_frame
	print("PARTIAL ", checks, " checks ", cases, " runs gap ", max_gap, " issues ", issues)
	await g.finish_recording(0 if issues.is_empty() else 1)
