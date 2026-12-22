extends SceneTree
## Read yaw after the same right-stick deflection or swipe. No world targets.
var failures = []
var g
var f = preload("res://check_controls.gd").new()


func _initialize():
	call_deferred("run")


func measure(mobile, hz, zoom, dead, mode):
	var ctrl = g.controls
	ctrl.reset_input(g)
	ctrl.select_device(g, mobile, -1 if mobile else 7)
	ctrl.values[2] = dead
	ctrl.values[8] = mode
	g.ads = 1.
	g.scope = true
	g.cam.fov = 54. / zoom
	g.yaw = 0.
	if mobile:
		var origin = Vector2(1165, 467)
		# In direct mode the identical sweep starts on the free look area.
		if mode == 0:
			origin = Vector2(760, 315)
		f.finger(g, 2, origin, true)
		for i in hz:
			var drag = InputEventScreenDrag.new()
			drag.index = 2
			drag.relative = Vector2(60. / hz, 0.)
			drag.position = origin + Vector2(60. * (i + 1) / hz, 0.)
			g._input(drag)
		f.finger(g, 2, origin, false, true)
	else:
		ctrl.poll(g, 1. / hz, Vector2.ZERO, Vector2.ZERO, 1., 0., false, false)
		for i in hz:
			ctrl.poll(
				g, 1. / hz, Vector2.ZERO, Vector2(.6, 0.), 1., .5 if mode else 0., false, false
			)
	if ctrl.trigger.pending or g.shots > 0:
		failures.append("unexpected shot")
	return rad_to_deg(-g.yaw)


func run():
	var path = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or path.is_empty():
		quit(2)
		return
	g.testing = true
	g.deploy()
	g.change("play")
	g.hud.buttons["fire"] = Rect2(1104, 406, 122, 122)
	var out = FileAccess.open(path.path_join("Sensibilite.csv"), FileAccess.WRITE)
	if not out:
		quit(3)
		return
	out.store_csv_line(
		[
			"Commande",
			"Hz",
			"Zoom",
			"Zone morte (%)",
			"Gain (%)",
			"Rotation (degrés)",
			"Rapport mesuré (%)"
		]
	)
	var rows = 0
	var worst = 0.
	for mobile in [false, true]:
		for hz in [24, 30, 60, 90, 120]:
			for zoom in [6, 10]:
				for dead in 5:
					var base = 0.
					for mode in 3:
						var value = measure(mobile, hz, zoom, dead, mode)
						if mode == 0:
							base = value
						var ratio = 100. * value / base if base > 0. else 0.
						var gain = g.controls.option(8) * 100.
						worst = maxf(worst, absf(ratio - gain))
						out.store_csv_line(
							[
								"Tactile" if mobile else "Manette",
								str(hz),
								str(zoom),
								str(roundi(g.controls.option(2) * 100.)),
								str(roundi(gain)),
								"%.7f" % value,
								"%.5f" % ratio
							]
						)
						rows += 1
	out.close()
	if worst > .001 or rows != 300:
		failures.append([worst, rows])
	print("MEASURE ", rows, " trials, maximum error ", worst, " issues ", failures)
	await g.finish_recording(0 if failures.is_empty() else 1)
