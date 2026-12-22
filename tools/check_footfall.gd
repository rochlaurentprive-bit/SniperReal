extends "check_courier.gd"
## Sample the five road profiles, sole planes and occlusion in live worlds.
var marks = 0
var pairs = 0
var surfaces = {}
var barriers = 0
var longest_gap = 0.


func verify_material(zone, eco):
	g.economy = eco
	start(zone * 5)
	g.quality()
	var b = g.audio.boots
	var w = g.world
	var cap = 48 if eco else 112
	for i in 152:
		var z = 42. + i * .137
		var field = i % 4 >= 2
		var point = Vector3(4.9 if field else -w.bend(z), 0, z)
		var side = i % 2
		var mat = b.material(w, point)
		var wanted = ([4, 4, 2, 0, 1] if field else [1, 3, 3, 1, 3])[zone]
		expect(mat == wanted, "material")
		var sole = b.ground.ground(w, point, Vector3.FORWARD)
		var next = b.index
		if i < 4:
			g.cam.position = sole.origin + Vector3.UP * 1.45
			b.contact(g, sole, side, -16., .96, false)
			var heel = b.voices[-2]
			var layer = b.voices[-1]
			var name = "pas_%s_%d" % [b.SURFACES[wanted], side]
			expect(heel.get_meta("clip") == "step" and layer.get_meta("clip") == name, "contact")
			expect(layer.stream == g.clips[name] and not layer.stream.loop, "sample")
			expect(heel.position == layer.position and heel.bus == layer.bus, "pair")
			expect(layer.max_distance == 38. and layer.unit_size == 7., "radius")
			expect(layer.position.distance_to(sole.origin + Vector3.UP * .09) < .0001, "plant")
			expect(b.approach == 0., "friendly")
			surfaces[name] = true
			pairs += 1
		else:
			b.mark(g, sole, side, mat)
		var buf = b.batch.multimesh
		var t = buf.get_instance_transform(next)
		var data = buf.get_instance_custom_data(next)
		expect(
			buf.instance_count == cap and buf.visible_instance_count == mini(i + 1, cap), "budget"
		)
		expect(t.basis.y.dot(sole.basis.y) > .999, "normal")
		var gap = w.contact_plane(point).distance_to(t.origin)
		expect(gap > .005 and gap < .009, "terrain")
		longest_gap = maxf(longest_gap, gap)
		expect(signf(data.g) == (1. if side else -1.) and (data.b > .5) == (mat == 0), "left/right")
		marks += 1
	expect(b.count == cap and b.index == 152 % cap, "recycle")
	var old = b.batch
	g.change("menu")
	expect(not is_instance_valid(old) and b.voices.is_empty() and not b.count, "cleanup")


func listen(zone):
	start(zone * 5)
	var b = g.audio.boots
	var probe = b.ground.ground(g.world, Vector3(0., 0., 55.), Vector3.FORWARD)
	g.cam.position = probe.origin + Vector3(0., 1.6, 4.)
	var heard = g.patrol.heard
	var mask = AABB(probe.origin + Vector3(-2., -1., 1.), Vector3(4., 5., .38))
	g.world.blocks.append(mask)
	b.contact(g, probe, 0, -11., 1., true)
	expect(
		(
			b.approach == 0.
			and b.voices[-1].bus == g.audio.MUFFLED
			and b.voices[-2].bus == g.audio.MUFFLED
		),
		"wall"
	)
	g.world.blocks.pop_back()
	b.contact(g, probe, 1, -16., 1., true)
	expect(b.approach > .9 and b.voices[-1].bus == &"Master", "open")
	expect(g.audio.targets(g)[5] > -15., "music")
	g.action("music")
	expect(g.audio.music.stream_paused and not b.voices[-1].stream_paused, "independent")
	g.action("music")
	var before = b.approach
	var first = b.batch
	g.change("pause")
	g.audio.update(g, .5)
	expect(b.approach == before and b.batch == first, "frozen")
	g.change("play")
	expect(not b.voices[-1].stream_paused, "resume")
	for i in 72:
		g.audio.update(g, 1. / 30.)
	expect(b.approach == 0. and g.audio.targets(g)[5] == -72., "fade")
	g.cam.position += Vector3.BACK * 20.
	b.contact(g, probe, 0, -11., 1., true)
	expect(b.approach == 0. and g.patrol.heard == heard, "distance")
	g.change("menu")


func gates(zone):
	start(zone * 5)
	for site in [0, 3]:
		var base = g.World.SITES[site]
		for side in [-1., 1.]:
			for z in [21.6, 27., 34., 37., 54.6, 62.4, 41., 42., 49., 58.1]:
				# The Normandy lorry blocks the eastern approach at z=42.
				var truck = zone == 0 and site == 0 and side == 1. and z == 42.
				var solid = z < 39. or z == 54.6 or z > 60. or truck
				g.pos = g.world.floor_at(base + Vector3(side * 5., 0, z))
				for j in 6:
					g.move_player(Vector3.RIGHT * side, .33)
				var x = absf(g.pos.x - base.x)
				expect(x < 5.66 if solid else x > 6.62, ["corridor", zone, site, z, x])
				barriers += 1
	g.change("menu")


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if DisplayServer.get_name() == "headless":
		printerr(
			"Ce contrôle lit les instances GPU. Utiliser --audio-driver Dummy avec un écran OpenGL."
		)
		quit(2)
		return
	if not g.exercise:
		quit(2)
		return
	for zone in 5:
		for eco in [true, false]:
			verify_material(zone, eco)
			await process_frame
		listen(zone)
		if zone in [0, 3]:
			gates(zone)
		await process_frame
	expect(surfaces.size() == 10, "coverage")
	print(
		"SOLES ",
		checks,
		" checks ",
		marks,
		" marks, ",
		pairs,
		" contacts, ",
		surfaces.size(),
		" cues, ",
		barriers,
		" crossings, gap ",
		longest_gap,
		" issues ",
		issues
	)
	await g.finish_recording(0 if issues.is_empty() else 1)
