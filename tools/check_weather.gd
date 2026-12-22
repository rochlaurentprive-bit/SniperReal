extends SceneTree
## Verify the light and both receivers, clock, pause, restart and wrap in each mission.
var checks = 0
var issues = []
var g


func _initialize():
	call_deferred("run")


func expect(ok, label):
	checks += 1
	if not ok and issues.size() < 15:
		issues.append([g.mission, label])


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
		g.economy = false
		g.quality()
		g.deploy()
		var w = g.world.weather
		var zone = int(i / 5)
		var deck = w.DECK[zone]
		var origin = w.ORIGIN[zone]
		expect(w.region == zone and w.offset == origin, "region")
		expect(
			w.solar.is_equal_approx(g.world.sun.global_basis.z.normalized()) and w.solar.y > .1,
			"direction"
		)
		for receiver in [w.material, g.world.surface]:
			expect(receiver.get_shader_parameter("solar") == w.solar, "light")
			expect(receiver.get_shader_parameter("deck") == deck, "projection")
			expect(receiver.get_shader_parameter("cloud_map") == w.CLOUDS, "map")
		var ground = Vector3(5, 2, -70)
		var intersection = ground + w.solar * (deck.x - ground.y) / w.solar.y
		var eye = Vector3(-10, 15, 65)
		var ray = eye.direction_to(intersection)
		expect(
			(eye + ray * (deck.x - eye.y) / maxf(.04, ray.y)).distance_to(intersection) < .002,
			"sun projection"
		)
		for hz in [24, 30, 60, 120]:
			w.reset()
			for j in hz:
				w.update(1. / hz, eye)
			expect(
				w.offset.distance_to((origin + w.WIND[zone] * deck.y).posmod(1.)) < .00001, "rate"
			)
		w.offset = Vector2(.99999, .00001)
		var start = w.offset
		w.update(4., eye)
		expect(w.offset.is_equal_approx((start + w.WIND[zone] * 4. * deck.y).posmod(1.)), "wrap")
		g.deploy()
		expect(w.offset == origin, "reset")
		g._process(.02)
		expect(w.offset != origin, "intro")
		g.change("play")
		var last = w.offset
		g._process(.03)
		expect(w.offset != last, "advance")
		last = w.offset
		g.change("pause")
		g._process(.03)
		expect(w.offset == last, "pause")
		g.change("play")
		g.chart.open(g)
		g._process(.03)
		expect(w.offset == last, "chart")
		g.change("play")
		g.economy = true
		g.quality()
		g._process(.03)
		expect(
			(
				w.offset == last
				and w.material.get_shader_parameter("economy")
				and g.world.surface.get_shader_parameter("economy")
			),
			"economy"
		)
		g.economy = false
		g.quality()
		g._process(.03)
		expect(w.offset != last, "resume")
		await process_frame
	print("WEATHER ", checks, " checks, 25 missions, issues ", issues)
	await g.finish_recording(0 if issues.is_empty() else 1)
