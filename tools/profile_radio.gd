extends SceneTree
## Measure the same sightline with the complete effect at fixed simulation times.
## No mobile frame-rate inference. Use an OpenGL display and a fresh data path.
var records = []
var errors = []


func _initialize():
	call_deferred("run")


func measure(g, seconds):
	var rig = g.model.field
	if seconds >= 0.:
		var effect = rig.ruins[0]
		effect.step(seconds - effect.age)
		if (seconds >= effect.END) == is_instance_valid(effect.burst):
			errors.append("lifetime")
	g.model.actors.detail(g.cam)
	g.hud.queue_redraw()
	for i in 3:
		await RenderingServer.frame_post_draw
	var draws = RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME
	)
	var primitives = RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME
	)
	var count = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	if draws <= 0 or primitives <= 0:
		errors.append("empty frame")
	var row = [
		"Éco" if g.economy else "Normal",
		"Avant" if seconds < 0 else str(seconds),
		draws,
		primitives,
		int(count)
	]
	records.append(row)
	print("BUDGET ", row)


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	if not DirAccess.dir_exists_absolute(dest) or not "exercise" in OS.get_cmdline_user_args():
		quit(2)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.tips = false
	if g.mission != 15:
		quit(2)
		return
	for eco in [false, true]:
		g.economy = eco
		g.quality()
		g.deploy()
		g.change("play")
		g.scope = true
		g.zoom = 10
		g.present_weapon(1., 0.)
		g.pos = g.world.floor_at(Vector3(0., 0., 52.))
		g.cam.position = g.pos + Vector3.UP * 1.65
		g.cam.look_at(g.target())
		if g.flakes:
			g.flakes.position = g.cam.position + Vector3.UP * 8.
		await measure(g, -1.)
		g.shoot()
		g.objectives(1. / 24.)
		if g.model.field.ruins.size() != 1 or g.stage != 1:
			push_error("Missed radio")
			quit(1)
			return
		for seconds in [.05, .19, .53, 1.2, 2.35, 4., 5.5]:
			await measure(g, seconds)
	var f = FileAccess.open(dest.path_join("Poste.csv"), FileAccess.WRITE)
	f.store_csv_line(["Qualité", "Secondes après tir", "Appels de dessin", "Primitives", "Nœuds"])
	for row in records:
		f.store_csv_line(PackedStringArray(row))
	f.close()
	print("RADIO PROFILE ", records.size(), " issues ", errors)
	if errors:
		quit(1)
		return
	await g.finish_recording()
