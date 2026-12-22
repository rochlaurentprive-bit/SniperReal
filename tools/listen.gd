extends SceneTree
## Music-only recording. One complete synchronized loop per region.
## Drive the real mixer through staged states with no scene audio or HUD.
## Use 12 fps for 576 frames per chapter, at the recorder’s mix rate.


func _initialize():
	call_deferred("record")


func record():
	root.disable_3d = true
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.hud.hide()
	if not g.exercise:
		quit(2)
		return
	var a = g.audio
	for zone in 5:
		g.change("menu")
		g.mission = zone * 5
		g.setup()
		g.world.hide()
		for n in g.get_children():
			if (n is AudioStreamPlayer or n is AudioStreamPlayer3D) and n != a.music:
				n.stop()
		a.music.stop()
		a.music.volume_db = -60.
		a.music.play()
		for frame in 576:
			var t = frame / 12.
			g.state = "intro" if t < 6. else ("win" if t >= 39. else "play")
			g.patrol.status = g.Patrol.ROUTINE
			if t >= 12. and t < 24.:
				g.patrol.status = g.Patrol.CURIOUS
				g.patrol.level = (t - 12.) / 12.
			elif t >= 24. and t < 33.:
				g.patrol.status = g.Patrol.CONTACT
			elif t >= 33. and t < 39.:
				g.patrol.status = g.Patrol.SEARCH
			a.update(g, 1. / 12.)
			var edge = smoothstep(0., .58, t) * (1. - smoothstep(46.6, 48., t))
			a.music.volume_db = linear_to_db(maxf(.0001, edge))
			await RenderingServer.frame_post_draw
		print("SUITE ", a.solo, " ", a.music.get_playback_position())
	a.music.stop()
	g.finish_recording()
