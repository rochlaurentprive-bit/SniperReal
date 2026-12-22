extends SceneTree
## Sweep all fitted truck hoods and compare the proximity cache with a full
## scan, including reversals and crouching, while keeping the world untouched.
var checks = 0
var trucks = 0
var peak = 0
var issues = []


func _initialize():
	call_deferred("run")


func reference(frame, boxes):
	var p = frame * Vector3(.055, -.19, 0.)
	var end = p - frame.basis.z * 1.42
	var closest = 1.42
	for box in boxes:
		var hit = box.intersects_segment(p, end)
		if hit != null:
			closest = minf(closest, p.distance_to(hit))
	return 1. - smoothstep(.42, 1.42, closest)


func check(ok, reason):
	checks += 1
	if not ok and issues.size() < 10:
		issues.append([trucks, reason])


func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for zone in 5:
		g.change("menu")
		g.mission = zone * 5
		g.setup()
		g.deploy()
		g.change("play")
		var w = g.world
		var carry = g.gun.carry
		var solids = w.blocks.duplicate()
		var boxes = []
		for block in solids:
			boxes.append(block.grow(.045))
		for hood in carry.bonnets:
			boxes.append(hood.grow(.04))
		check(carry.bonnets.size() == w.fleet.vehicles.size(), "fleet size")
		for vehicle in w.fleet.vehicles:
			trucks += 1
			var frame = vehicle.transform
			var near = frame * Transform3D(Basis.IDENTITY, Vector3(0., 1.65, 3.56))
			check(carry.proximity(near, w.blocks) > .94, "front")
			# Isolate the bonnet so another solid behind the player cannot
			# invalidate a backwards-facing probe.
			var isolated = preload("res://carry.gd").new()
			isolated.configure([vehicle])
			check(isolated.proximity(near, []) > .94, "bonnet only")
			near.basis = frame.basis * Basis(Vector3.UP, PI)
			check(isolated.proximity(near, []) == 0., "turned away")
			for height in [1.07, 1.65]:
				for i in 64:
					var t = TAU * i / 64.
					var angle = .65 * sin(3. * t)
					var local = Vector3(sin(t) * 1.35, height, 4.55 + .99 * cos(t))
					var camera = frame * Transform3D(Basis(Vector3.UP, angle), local)
					var cached = carry.proximity(camera, w.blocks)
					var full = reference(camera, boxes)
					check(absf(cached - full) < .00001, "cache")
					peak = maxi(peak, carry.vicinity.size())
		check(solids == w.blocks, "mutated")
		await process_frame
	check(trucks > 0, "empty")
	print(
		"COVER ", trucks, " vehicles, ", checks, " checks, peak ", peak, " nearby, issues ", issues
	)
	await g.finish_recording(0 if issues.is_empty() else 1)
