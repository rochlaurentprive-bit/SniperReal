extends SceneTree
## Audit the visible openings in all templates, even when the low detail
## mesh is currently drawn. Exercise both independent and global shot paths.
var errors = []
var checks = 0
var houses = 0
var panes = 0
var rooms = 0
var lit = 0


func _initialize():
	call_deferred("run")


func expect(ok, info):
	checks += 1
	if not ok and errors.size() < 10:
		errors.append(info)


func probe(w, center, n, offset, kind):
	var p = center + Vector3.UP * offset.y + Vector3.UP.cross(n) * offset.x
	var hit = w.architecture.trace(w, p + n * .36, p - n * .03)
	expect(hit.get("kind", -1) == kind, [w.zone, p, kind, hit.get("kind", -1)])
	if hit:
		expect(hit.normal.dot(n) > .999, [p, hit.normal, n])
	return hit


func inspect(w):
	var facade = w.architecture
	var fx = w.impacts
	var first = houses
	var count = 0
	for block in w.blocks:
		if is_equal_approx(block.size.x, 8.) and is_equal_approx(block.size.z, 7.):
			count += 1
	expect(count == facade.houses.size(), [w.zone, count, facade.houses.size()])
	for h in facade.houses:
		houses += 1
		var shape = h.shape
		var p = h.node.position
		var floors = roundi(h.up.y / 1.6)
		var church = w.zone in [0, 2, 3] and absf(p.z + 16.) < .01 and absf(absf(p.x) - 15.) < .01
		var ids = {}
		var sample = {}
		for n in [Vector3.BACK, Vector3.FORWARD, Vector3.RIGHT, Vector3.LEFT]:
			if church and n == Vector3.BACK:
				continue
			var end = n.x != 0.
			var mid = p + n * (4. if end else 3.5)
			for f in floors:
				for slot in [-1, 0, 1]:
					if slot == 0 and (end or f == 0):
						continue
					var q = (
						mid
						+ Vector3.UP * (1.65 + f * 3.2)
						+ Vector3.UP.cross(n) * slot * (1.8 if end else 2.52)
					)
					var id = -1
					for j in [-1, 1]:
						for k in [-1, 0, 1]:
							var hit = probe(w, q, n, Vector2(.22 * j, .48 * k), fx.GLASS)
							if not hit.has("pane"):
								continue
							panes += 1
							if id == -1:
								id = hit.room
								expect(id < 28 and not ids.has(id), [q, id])
								ids[id] = true
								sample = hit
							expect(
								hit.room == id and hit.house == h and hit.pane.size() == 6, "pane"
							)
							for vertex in hit.pane:
								var d = vertex - q
								expect(
									(
										absf(d.dot(n) - .062) < .0001
										and absf(d.y - .48 * k) < .241
										and absf(d.dot(Vector3.UP.cross(n)) - .25 * j) < .251
									),
									"clip"
								)
					probe(w, q, n, Vector2.ZERO, fx.WOOD)
					probe(w, q, n, Vector2(.85, .33), fx.WOOD)
					probe(w, q, n, Vector2(.81, .54), fx.STEEL)
					probe(w, q, n, Vector2(0., -.83), fx.STONE)
					rooms += 1
		expect(ids.size() == floors * 10 - 2 - (5 if church else 0), ["openings", ids.size(), p])
		expect(shape.near.get_surface_count() == 1 and shape.far.get_surface_count() == 1, "batch")
		expect(
			(
				shape.far.surface_get_array_index_len(0)
				< shape.near.surface_get_array_index_len(0) / 4
			),
			"detail"
		)
		# Repeat the shot through the world trace so closer masonry or an
		# incorrect wall coordinate cannot silently mask a window.
		if not sample:
			continue
		var actual = fx.trace(w, sample.point + sample.normal * .17, -sample.normal, .29)
		expect(actual.get("kind", -1) == fx.GLASS, [p, "nearest", actual.get("kind", -1)])
		var old = h.full
		facade.blackout(w, sample)
		if w.zone > 2:
			var mask = 1 << sample.room
			expect(h.full != old and h.mask == mask, "unique")
			for mat in [h.full, h.simple]:
				expect(mat.get_shader_parameter("dark_rooms") == mask, "blackout")
			if h.lights:
				lit += 1
		else:
			expect(old == h.full and h.mask == 0, "day")
		facade.reset(w)
		expect(h.full == old and h.mask == 0, "reset")
		var frame = Transform3D(Basis.IDENTITY, -p - Vector3.BACK * 46.)
		facade.economy = false
		facade.detail(frame, .54, 1.8)
		expect(h.node.mesh == shape.far, "far")
		facade.detail(frame, .046, 1.8)
		expect(h.node.mesh == shape.near, "scope")
		facade.detail(frame, .38, 1.8)
		expect(h.node.mesh == shape.near, "hysteresis")
		facade.economy = true
		facade.detail(frame, .38, 1.8)
		expect(h.node.mesh == shape.far, "eco")
	print("REGION ", w.zone, " houses ", houses - first, " shapes ", facade.shapes.size())


func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	for zone in 5:
		g.change("menu")
		g.mission = zone * 5
		g.setup()
		inspect(g.world)
	expect(lit > 0 and rooms > 0 and panes == rooms * 6, "counts")
	print(
		"HOUSES ",
		houses,
		" rooms ",
		rooms,
		" panes ",
		panes,
		" houses with lit ground floor ",
		lit,
		" checks ",
		checks,
		" failures ",
		errors
	)
	if errors.is_empty():
		await g.finish_recording()
	else:
		quit(1)
