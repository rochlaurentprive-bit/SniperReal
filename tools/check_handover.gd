extends SceneTree
## Drive the live HUD with a finger, gamepad and keyboard. The test needs
## a graphics display so the skip target has been laid out by _draw().


func _initialize():
	call_deferred("test")


func test():
	var out = OS.get_environment("CAPTURE_DIR")
	if out.is_empty() or not DirAccess.dir_exists_absolute(out):
		push_error("Choose a directory with CAPTURE_DIR.")
		quit(2)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	var problems = []
	var attempts = 0
	for mission in [0, 5, 11, 15, 20]:
		g.change("menu")
		g.mission = mission
		g.setup()
		for choice in 3:
			g.deploy()
			var t = [1.65, 4.7, 6.9][choice]
			g._process(t)
			g.hud.queue_redraw()
			await RenderingServer.frame_post_draw
			if g.elapsed != 0. or g.state != "intro" or not g.hud.buttons.has("accept"):
				problems.append([mission, choice, "intro"])
			var image = root.get_texture().get_image()
			if image.save_png(out.path_join("scene-%02d-%d.png" % [mission + 1, choice])) != OK:
				problems.append(["storage"])
			var test_event
			if choice == 0:
				test_event = InputEventScreenTouch.new()
				test_event.index = 2
				test_event.position = Vector2(g.hud.w - 85., g.hud.h - 37.)
			elif choice == 1:
				test_event = InputEventJoypadButton.new()
				test_event.button_index = JOY_BUTTON_A
			else:
				test_event = InputEventKey.new()
				test_event.keycode = KEY_SPACE
			test_event.pressed = true
			g._input(test_event)
			attempts += 1
			if (
				g.state != "play"
				or not g.cam.position.is_equal_approx(g.spawn + Vector3.UP * 1.65)
				or not g.hud.buttons.is_empty()
				or g.elapsed != 0.
			):
				problems.append([mission, choice, "jump"])
			if g.delivery and g.delivery.clock != 0.:
				problems.append("clock")
			g._process(.016)
			if g.elapsed <= 0. or not g.gun.visible:
				problems.append("control")
		print("REGION ", mission, " width ", g.hud.w, " height ", g.hud.h)
	print("PACK INPUT ", attempts, " issues ", problems)
	if problems.is_empty():
		g.finish_recording()
	else:
		quit(1)
