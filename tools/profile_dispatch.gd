extends "check_dispatch.gd"
## Real UI and controlled player checkpoints on each front, for the field guide.
const NAMES = ["Normandie", "Provence", "Vosges", "Ardennes", "Rhenanie"]


func snap(name):
	g.hud.queue_redraw()
	await RenderingServer.frame_post_draw
	if name != "":
		var path = OS.get_environment("CAPTURE_DIR").path_join(name + ".png")
		expect(root.get_texture().get_image().save_png(path) == OK, name)


func tap():
	var buttons = g.hud.buttons
	expect(buttons.has("passage"), "missing action")
	if not buttons.has("passage"):
		return
	var point = buttons.passage.get_center()
	for key in buttons:
		if key != "passage":
			expect(not buttons[key].intersects(buttons.passage), ["overlap", key])
	pad_input.finger(g, 5, point, true)
	pad_input.finger(g, 5, point, false)


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	g.tips = false
	var p = g.dispatch
	for z in 5:
		g.cleared = range(z * 5)
		start(z * 5)
		g.controls.select_device(g, false, 3)
		if not z:
			g.action("map")
			await snap("Carte")
			g.action("resume")
		arrive()
		for n in 48:
			if p.sent:
				g.cam.look_at(p.rig.bird.global_position + Vector3.UP * .14)
				g.pitch = g.cam.rotation.x
				g.yaw = g.cam.rotation.y
			g._process(1. / 24.)
			if n == 19:
				await snap("Panier" + str(z))
			if n == 46:
				await snap(NAMES[z])
		expect(p.sent and not p.earned, "send")
		exit_post()
		if g.ending.active:
			g.action("accept")
		g.controls.select_device(g, true, -1)
		await snap("Retour" if not z else "")
		tap()
		expect(g.state == "intro" and g.mission == z * 5 + 1 and g.spawn == p.flank, "quick start")
		g.action("menu")
		await snap("Choix" if not z else "")
		tap()
		expect(g.spawn == p.normal, "touch")
		var e = InputEventKey.new()
		e.pressed = true
		e.keycode = KEY_F
		g._input(e)
		expect(g.spawn == p.flank, "keyboard")
		pad_input.button(g, 3, JOY_BUTTON_RIGHT_STICK)
		expect(g.spawn == p.normal, "stick")
		await snap("Depart" if not z else "")
		g.action("accept")
		expect(g.state == "intro" and g.pos == p.normal, "standard")
		print("REGION ", z, " issues ", issues.size())
	print("POST_UI ", checks, " checks, issues ", issues)
	await g.finish_recording(0 if issues.is_empty() else 1)
