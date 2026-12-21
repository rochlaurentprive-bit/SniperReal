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
				g.patrol.travel(g, e, .1)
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
