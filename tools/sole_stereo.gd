extends SceneTree
## Replay the close-to-centre step at frame 215 in the Vosges, plus its
## mirror and wider controls. Keep ground coordinates but isolate other sounds.
const RAY = Vector3(.6116488, -.78485036, -8.040498)


func _initialize():
	call_deferred("run")


func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or g.mission != 10:
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.world.hide()
	g.hud.hide()
	g.gun.hide()
	g.cam.rotation = Vector3.ZERO
	for child in g.get_children():
		if child is AudioStreamPlayer or child is AudioStreamPlayer3D:
			child.stop()
	var pose = Transform3D(Basis.IDENTITY, Vector3(0, 100, -8.04))
	var point = pose.origin + Vector3.UP * .09
	var b = g.audio.boots
	var trials = [-RAY.x, RAY.x, -6., 6., 6.]
	for n in 120:
		var k = int(n / 24)
		if n % 24 == 0:
			g.cam.position = point - Vector3(trials[k], RAY.y, RAY.z)
			if k == 4:
				g.world.blocks.append(AABB(point + Vector3(-4, -1., 3.), Vector3(2., 3., 1.)))
		if n % 24 == 5:
			b.contact(g, pose, 0, -16., .98, true)
			var layer = b.voices[-1]
			var muted = layer.bus == g.audio.MUFFLED
			print(
				"PAN ",
				k,
				" ",
				layer.get_meta("clip"),
				" ",
				g.cam.to_local(layer.position),
				" ",
				layer.bus
			)
			if layer.get_meta("clip") != "pas_cailloux_0" or muted != (k == 4):
				quit(1)
				return
		await process_frame
	await g.finish_recording()
