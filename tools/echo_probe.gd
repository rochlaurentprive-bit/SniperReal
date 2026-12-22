extends SceneTree
## Isolate the wall responses in Godot's own stereo output. Move a single
## reflector above the terrain, then remove it for the negative control.


func _initialize():
	call_deferred("record")


func record():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.deploy()
	g.change("play")
	g.world.hide()
	g.hud.hide()
	g.cam.position = Vector3(0, 120, 0)
	g.cam.rotation = Vector3.ZERO
	for child in g.get_children():
		if child is AudioStreamPlayer or child is AudioStreamPlayer3D:
			child.stop()
	var ear = g.audio.ear
	var heard = []
	for frame in 192:
		if frame in [12, 60, 108, 156]:
			g.world.blocks.clear()
			if frame < 156:
				var x = -28. if frame == 12 else (24. if frame == 60 else 67.)
				g.world.blocks.append(AABB(Vector3(x,116,-7),Vector3(4,8,14)))
			ear.reflect(g)
		var prior = ear.echoes.size()
		ear.update(g, 1./24.)
		if ear.echoes.size() < prior:
			heard.append(frame)
		g.elapsed += 1./24.
		await process_frame
	print("PROBE ",heard)
	await g.finish_recording(0 if heard == [16, 64, 118] else 1)
