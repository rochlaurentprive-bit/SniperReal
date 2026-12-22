extends SceneTree
## Fixed listener for propagation checks, then a matched audible/covered
## shot on the same radio and an isolated near guard who must still hear it.
var g
var errors = []
var clocks = 0
var sampled = 0
var min_clearance = 999.
var max_lag = 0.


func _initialize():
	call_deferred("run")


func expect(ok, case):
	if not ok and errors.size() < 20:
		errors.append([g.mission, case])


func deploy(m):
	g.change("menu")
	g.mission = m
	g.setup()
	g.deploy()
	g.change("play")
	g.cam.position = g.spawn + Vector3.UP * 1.65


func sample(hz, eco):
	var b = g.barrage
	g.economy = eco
	g.elapsed = 0.
	b.stop()
	b.transition({"state": "intro"})
	var dt = 1. / hz
	var points = []
	for n in range(1, 4 * hz + 1):
		g.elapsed = n * dt
		b.step(g, dt)
		if not b.root:
			continue
		sampled += 1
		for plane in b.aircraft:
			var p = plane.position
			var above = p.y - g.world.height(p.x, p.z)
			min_clearance = minf(min_clearance, above)
			expect(above >= 13.99 and p.is_finite(), "ground")
		expect(b.aircraft[0].position.distance_to(b.aircraft[1].position) > 16., "spacing")
		expect((b.lamp == null) == eco and b.count == (12 if eco else 30), "quality")
		if b.events[0].heard < 0.:
			expect(b.covered == 0., "before sound")
		if n == 3 * hz:
			expect(b.covered > 0., "audible")
			var prev = [b.covered, b.aircraft[0].position, b.events[0].heard]
			g.change("pause")
			g._process(.53)
			expect(prev == [b.covered, b.aircraft[0].position, b.events[0].heard], "pause")
			g.change("play")
	for e in b.events:
		var direct = g.cam.position.distance_to(e.at) / b.SPEED
		var reflected = (e.at.distance_to(e.bank) + e.bank.distance_to(g.cam.position)) / b.SPEED
		for lag in [e.heard - direct, e.echo - reflected]:
			expect(lag >= -.00001 and lag < dt + .00001, ["delay", lag, hz])
			max_lag = maxf(max_lag, lag)
			clocks += 1
		points.append([e.at, e.bank, e.pitch, e.heard, e.echo])
		expect(e.echo > e.heard, "order")
	expect(b.covered == 0., "expired")
	g.elapsed = 10.
	b.step(g, dt)
	expect(b.voices.is_empty() and b.root == null and b.events.is_empty(), "cleanup")
	g.elapsed = b.next + .03
	b.step(g, dt)
	expect(b.salvo == 2 and b.aircraft.size() == 2, "next")
	return points


func shot(at, nearby = false):
	deploy(15)
	var b = g.barrage
	if nearby:
		var e = g.enemies[0]
		e.body.position = g.pos + Vector3(3., 0., 0.)
	# Run every intermediate tick. Skipping directly to the last tick
	# would deliver all queued sound fronts at that instant.
	for n in range(1, int(at * 30) + 1):
		g.elapsed = n / 30.
		b.step(g, 1. / 30.)
	g.cam.look_at(g.target())
	g.shoot()
	expect(g.radios[0].visible == false and g.shots == 1, "same radio")
	expect(b.masked_shots == int(at == 3.), "masked count")
	return g.patrol.heard


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for m in 25:
		deploy(m)
		for hz in [24, 30, 60, 90]:
			var normal = sample(hz, false)
			var reduced = sample(hz, true)
			expect(normal == reduced, "different event in eco")
			await process_frame
		if m % 5 == 0:
			g.action("music")
			expect(g.audio.music.stream_paused and not g.audio.voices[0].stream_paused, "mute")
			g.action("music")
			expect(not g.audio.music.stream_paused, "resume")
	var loud = shot(1.)
	var quiet = shot(3.)
	var close = shot(3., true)
	var tail = shot(4.)
	expect(loud > quiet and close > quiet and tail == loud, "patrol hearing")
	deploy(15)
	g.cam.position += Vector3(170, 0, 0)
	g.elapsed = 3.4
	g.barrage.step(g, .01)
	expect(g.barrage.covered == 0. and g.barrage.events[0].heard > 0., "outside cover")
	g.change("menu")
	expect(g.barrage.root == null and g.barrage.voices.is_empty(), "cancel")
	print("HEARING ", loud, " / ", quiet, " / ", close, " / ", tail)
	print(
		"BARRAGE ",
		sampled,
		" frames ",
		clocks,
		" delays max lag ",
		max_lag,
		" min height ",
		min_clearance,
		" errors ",
		errors
	)
	g.finish_recording(0 if errors.is_empty() else 1)
