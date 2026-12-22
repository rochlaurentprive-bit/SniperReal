extends SceneTree
## Exercise real flybys at both zoom levels over each campaign route.
var g
var checks = 0
var issues = []
var passes = 0
var double = 0


func _initialize():
	call_deferred("run")


func check(ok, label):
	checks += 1
	if not ok and issues.size() < 20:
		issues.append([g.mission + 1, label])


func track(hz, index, seconds):
	for i in roundi(seconds * hz):
		g.elapsed += 1. / hz
		g.barrage.step(g, 1. / hz)
		g.cam.look_at(g.barrage.aircraft[index].position)
		g.recon.step(g, 1. / hz)


func flight(hz, index):
	var r = g.recon
	var b = g.barrage
	g.cam.position = (
		(g.spawn if g.stage == 0 else g.world.floor_at(g.World.SITES[g.site()] + Vector3(0, 0, 53)))
		+ Vector3.UP * 1.65
	)
	g.elapsed = b.next - .25
	g.scope = true
	g.ads = 1.
	g.cam.fov = 9. if index == 0 else 5.4
	b.step(g, .01)
	# The first half-second may be screened by a roof at deployment.
	var first = g.elapsed
	for i in hz * 2:
		track(hz, index, 1. / hz)
		if r.pass_id == b.salvo:
			break
	check(g.elapsed - first >= .4999, "minimum time")
	check(r.sector == g.site() and r.pass_id == b.salvo, "acquisition")
	check(r.tracking == 0. and r.fresh(g), "reset focus")
	check(r.contacts.size() == 3, "guards")
	var snapshot = r.contacts.duplicate(true)
	var guard = g.enemies[g.site() * 3]
	guard.body.position.x += 3.
	guard.alive = false
	track(hz, index, .6)
	check(r.contacts == snapshot, "no live tracking")
	guard.body.position.x -= 3.
	guard.alive = true
	g.action("map")
	check(g.chart.active and g.chart.ratio == 2., "map")
	var t = g.elapsed
	g.tick(.08)
	check(t == g.elapsed and r.fresh(g), "hold")
	g.action("resume")
	check(g.state == "play" and not g.chart.active, "resume")
	b.stop()
	passes += 1


func interrupt():
	g.elapsed = .1
	var r = g.recon
	g.cam.position = g.spawn + Vector3.UP * 1.65
	g.scope = false
	g.cam.fov = 9.
	g.ads = 1.
	track(30, 0, .6)
	check(r.tracking == 0. and not r.fresh(g), "no scope")
	g.scope = true
	track(30, 0, .2)
	check(r.tracking > 0., "partial")
	track(30, 1, .2)
	check(r.tracking < .21 and r.focus == 1, "switch")
	var p = g.cam.position
	g.world.blocks.append(AABB(p - Vector3.ONE * 2., Vector3.ONE * 4.))
	track(30, 1, .7)
	g.world.blocks.pop_back()
	check(not r.fresh(g) and r.tracking == 0., "wall")
	track(30, 1, .2)
	g.action("map")
	check(r.tracking == 0. and g.chart.ratio == 1., "release on pause")
	g.action("resume")
	g.barrage.stop()


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	g.testing = true
	var r = g.recon
	var data = ConfigFile.new()
	data.set_value("campagne", "distinctions", {0: 3})
	data.set_value("campagne", "temps", {0: 9.})
	g.record.read(data)
	check(
		g.record.surveys.is_empty() and g.record.count() == 2 and g.record.best[0] == 9., "legacy"
	)
	for n in 25:
		g.change("menu")
		g.mission = n
		g.setup()
		g.deploy()
		g.change("play")
		check(not r.fresh(g) and r.contacts.is_empty() and not r.complete(), "retry")
		if n == 0:
			interrupt()
		var hz = [10, 24, 30, 60][n % 4]
		flight(hz, n % 2)
		var first = g.site()
		if g.route[-1][1] != str(first):
			double += 1
			check(not r.complete(), "one sector missing")
			g.record.complete(n, 99., 0, 0, r.complete())
			check(n not in g.record.surveys, "partial credit")
			g.stage = g.route.size() - 1
			flight(hz, 1 - n % 2)
		check(r.complete(), "covered")
		g.elapsed += r.LIFETIME
		check(not r.fresh(g) and r.complete(), "expired")
		g.stage = g.route.size() - 1
		g.cam.position = g.target()
		g.objectives(4.1)
		check(g.state == "win" and n in g.record.surveys, "extract")
		g.record.complete(n, 125., 0, 0, true)
		g.record.complete(n, 123., 0, 0, false)
		check(g.record.surveys.size() == n + 1, "unique")
		await process_frame
	g.store_progress(data)
	var copied = ConfigFile.new()
	var dest = OS.get_environment("CAPTURE_DIR")
	if dest.is_absolute_path():
		var file = dest.path_join("exercise.cfg")
		check(data.save(file) == OK and copied.load(file) == OK, "save")
		g.record.read(copied)
		check(g.record.surveys == range(25), "disk")
		copied.clear()
	check(copied.parse(data.encode_to_text()) == OK, "config")
	g.record.read(copied)
	check(g.record.surveys == range(25) and g.record.best[0] == 9., "persistence")
	copied.set_value("campagne", "releves", [-1, 0, 0, 1, 25, 31])
	g.record.read(copied)
	check(g.record.surveys == [0, 1], "sanitise")
	print("RECON ", checks, " checks, ", passes, " passes, ", double, " double, errors ", issues)
	await g.finish_recording(0 if issues.is_empty() else 1)
