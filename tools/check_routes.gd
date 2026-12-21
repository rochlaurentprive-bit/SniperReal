extends SceneTree
## Exercise the actual patrol circuits, outside player perception.


func _initialize():
	call_deferred("check")


func check():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	var failures = []
	var guards = 0
	var max_slide = 0.
	var max_reach = 0.
	var min_separation = INF
	var contacts = 0
	var steps = 0
	for zone in 5:
		g.change("menu")
		g.mission = zone * 5
		g.setup()
		g.deploy()
		for e in g.enemies:
			if e.rank == 0:
				continue
			guards += 1
			var distance = 0.
			var returned = false
			for i in 300:
				var p = e.body.position
				e.timer = maxf(e.timer - .1, 0.)
				var walking = g.patrol.travel(g, e, .1)
				var b = e.body
				var previous = b.gait.feet.duplicate()
				b.animate(.1, i * .1, e.stride, walking, 0.)
				var shift = INF
				for foot in 2:
					var ankle = b.gait.feet[foot] * b.gait.ANKLE
					var hip = b.transform * b.get_bone_pose(2 + foot * 2).origin
					max_reach = maxf(max_reach, hip.distance_to(ankle))
					shift = minf(shift, previous[foot].origin.distance_to(b.gait.feet[foot].origin))
				min_separation = minf(
					min_separation, b.gait.feet[0].origin.distance_to(b.gait.feet[1].origin)
				)
				max_slide = maxf(max_slide, shift)
				if b.gait.contact != -1:
					contacts += 1
				var d = p.distance_to(e.body.position)
				steps += 1
				distance += d
				if distance > 10. and e.body.position.distance_to(e.start) < .9:
					returned = true
				if d > .121:
					failures.append(["jump", zone, e.site, e.rank])
					break
				for block in g.world.blocks:
					if block.grow(.26).has_point(e.body.position + Vector3.UP * .64):
						failures.append(["solid", zone, e.site, e.rank, e.body.position])
						break
			if distance < 12. or not returned:
				failures.append(["loop", zone, e.site, e.rank, distance])
		await process_frame
	print(
		"MOVEMENT contacts ",
		contacts,
		" reach ",
		max_reach,
		" drift ",
		max_slide,
		" separation ",
		min_separation
	)
	if max_slide > .001 or max_reach > .825 or min_separation < .14 or contacts < 1500:
		failures.append("footwork")
	print(
		"PATROL routes ",
		guards,
		" steps ",
		steps,
		" failures ",
		failures.size(),
		" ",
		failures.slice(0, 8)
	)
	if failures.is_empty():
		g.finish_recording()
	else:
		quit(1)
