extends SceneTree
## Sample every camera path every 100 ms against the terrain and solid
## colliders. Foliage cards and the frustum edges require visual inspection.


func _initialize():
	call_deferred("check")


func check():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	var errors = []
	var poses = 0
	for index in 25:
		g.change("menu")
		g.mission = index
		g.setup()
		g.deploy()
		for frame in 46:
			g.phase = frame * .1
			g.clock = frame * .1
			g.briefing_camera()
			poses += 1
			var p = g.cam.position
			if p.y < g.world.height(p.x, p.z) + .25:
				errors.append(["ground", index + 1, frame])
			for box in g.world.blocks:
				if box.has_point(p):
					errors.append(["solid", index + 1, frame])
		await process_frame
	print("CAMERA ", poses, " issues ", errors)
	if errors.is_empty():
		g.finish_recording()
	else:
		quit(1)
