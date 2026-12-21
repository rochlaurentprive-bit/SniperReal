extends SceneTree
## Record the same footstep at the left, right and behind a test obstacle.
## Camera and emitters are high above the level to isolate the test.


func _initialize():
	call_deferred("measure")


func measure():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.world.hide()
	g.hud.hide()
	g.cam.position = Vector3(0, 100, 0)
	g.cam.rotation = Vector3.ZERO
	g.testing = true
	g.music_on = true
	g.action("music")
	g.testing = false
	if not g.audio.music.stream_paused or g.audio.voices[0].stream_paused:
		push_error("Music switch also changed the ambience")
		quit(1)
		return
	for sound in g.get_children():
		if sound is AudioStreamPlayer or sound is AudioStreamPlayer3D:
			sound.stop()
	for frame in 86:
		if frame in [8, 32, 56]:
			if frame == 56:
				g.world.blocks.append(AABB(Vector3(1., 98., -3.), Vector3(2., 4., 5.)))
			var p = g.cam.position + Vector3(-5 if frame == 8 else 5, 0, -1)
			var sound = g.sound("step", -6., p)
			print(frame, " bus ", sound.bus)
		await process_frame
	g.finish_recording()
