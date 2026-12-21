extends SceneTree


## Fixed cameras shared by the old and new packs. No extra lights or scenery.
func _initialize():
	call_deferred("run")


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	var args = OS.get_cmdline_user_args()
	if not DirAccess.dir_exists_absolute(dest) or not "exercise" in args:
		quit(2)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	for zone in 5:
		if "proof" in args and not zone in [0, 3]:
			continue
		g.change("menu")
		g.mission = zone * 5
		g.setup()
		g.deploy()
		g.change("play")
		g.hud.hide()
		g.gun.hide()
		var flip = 1. if zone % 2 == 0 else -1.
		var p = g.world.floor_at(Vector3(4.3, 0., 45.) if zone == 0 else Vector3(7. * flip, 0., 5.))
		g.world.focus(.8)
		for i in 3:
			var offsets = [
				Vector3(-4.8 * flip, 1.9, 8.),
				Vector3(-3.2 * flip, 2.2, 6.1),
				Vector3(-5. * flip, 2.35, -7.8)
			]
			g.cam.fov = [29., 22., 30.][i]
			g.cam.position = p + offsets[i]
			g.cam.look_at(p + Vector3(0., [1.52, 1.94, 1.48][i], [.15, 2.01, -.4][i]))
			g.model.actors.detail(g.cam)
			await RenderingServer.frame_post_draw
			var img = root.get_texture().get_image()
			if img.save_png(dest.path_join("truck-%d-%d.png" % [zone, i])) != OK:
				quit(1)
				return
	await g.finish_recording()
