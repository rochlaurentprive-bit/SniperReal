extends "check_courier.gd"
## Compare the local cache with an independent scan of every stem, including
## both sides of a cell boundary, a teleport and a quality change.
var traversals = 0


func survey(wood, eye, eco):
	wood.detail(eye, eco)
	var revisions = wood.updates
	wood.detail(eye + Vector3.UP, eco)
	expect(wood.updates == revisions, "cache")
	expect(wood.simple == eco, "quality")
	var live = {}
	for t in wood.live:
		live[t.origin] = t
	expect(live.size() == wood.live.size(), "no duplicates")
	expect(wood.pool.instance_count >= live.size(), "capacity")
	if wood.pool.instance_count > 0:
		expect(wood.pool.visible_instance_count == live.size(), "retire unused instances")
	var inside = 0
	for items in wood.bins.values():
		for item in items:
			var t = item[0]
			var p = t.origin
			var d = Vector2(eye.x - p.x, eye.z - p.z).length()
			if eco and not item[1]:
				expect(not live.has(p), "absent crown")
			elif d < wood.RADIUS:
				expect(live.has(p) and live[p] == t, "inner ring")
				inside += 1
			elif d > wood.RADIUS + 2. * wood.GUARD:
				expect(not live.has(p), "far ring")
	if absf(eye.x) < 6.:
		expect(inside > 0, "empty approach")
	traversals += 1


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for zone in 5:
		start(zone * 5)
		var wood = g.world.grove
		var weather = g.world.weather
		var total = 0
		for key in wood.bins:
			for item in wood.bins[key]:
				total += 1
				var p = item[0].origin
				expect(key == wood.bucket(p) and g.world.floor_at(p).is_equal_approx(p), "root")
		expect(total == wood.count and total > 200, "inventory")
		var faces = wood.pool.mesh.get_faces()
		expect(faces.size() == 112 * 3, "mesh budget")
		# The trunk bends. Infer the axis from each ring instead of assuming
		# that the narrow upper tip encloses the root's vertical.
		var rings = {}
		for a in faces.slice(0, 80 * 3):
			if not rings.has(a.y):
				rings[a.y] = AABB(a, Vector3.ZERO)
			rings[a.y] = rings[a.y].expand(a)
		expect(rings.size() == 6, "cross-sections")
		for a in faces.slice(80 * 3):
			expect(absf(a.y - .245) < .09, "branch thickness")
		for i in range(0, 80 * 3, 3):
			var a = faces[i]
			var n = (faces[i + 2] - a).cross(faces[i + 1] - a)
			expect(n.dot(a - rings[a.y].get_center()) > 0., "outward")
		for eco in [false, true, false]:
			g.economy = eco
			g.quality()
			for p in [
				Vector3(0, 0, 50),
				Vector3(4.999, 3, 44.999),
				Vector3(5.001, 3, 45.001),
				Vector3(-4.999, 3, 35.001),
				Vector3(-5.001, 3, 34.999),
				Vector3(-187, 0, 185),
				Vector3(500, 0, 500)
			]:
				survey(wood, p, eco)
			expect(wood.live.is_empty(), "empty cell")
		weather.reset()
		g._process(.04)
		var phase = weather.gust_phase
		expect(phase > 0., "play")
		g.change("pause")
		g._process(.04)
		expect(weather.gust_phase == phase, "pause")
		g.change("play")
		g.chart.open(g)
		g._process(.04)
		expect(weather.gust_phase == phase, "chart")
		g.change("play")
		g.economy = true
		g.quality()
		g._process(.04)
		expect(weather.gust_phase == phase, "eco")
		g.economy = false
		g.quality()
		g._process(.04)
		expect(weather.gust_phase > phase, "resume")
		weather.reset()
		for k in 60:
			weather.update(.5, g.cam.position)
		expect(
			is_equal_approx(
				weather.gust_phase, fposmod(30. * (.67 + weather.WIND[zone].length() * .042), TAU)
			),
			"loop"
		)
		print("WOOD ", zone, " trees ", total, " capacity ", wood.pool.instance_count)
		await process_frame
	print("GROVE ", checks, " checks, ", traversals, " surveys, issues ", issues)
	await g.finish_recording(0 if issues.is_empty() else 1)
