extends SceneTree


## Fixed cameras shared by the old and new packs. No extra lights or scenery.
static func anchor(w, zone):
	var spot = [
		Vector2(26, 13), Vector2(-15, -16), Vector2(14, -35), Vector2(-28, 16), Vector2(-22, -13)
	][zone]
	for block in w.blocks:
		var q = block.get_center()
		if is_equal_approx(block.size.x, 8.) and Vector2(q.x, q.z).distance_to(spot) < 1.:
			return Vector3(q.x, block.position.y + 2., q.z)
	assert(false)
	return Vector3.ZERO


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
		var p = anchor(g.world, zone)
		g.world.focus(.8)
		for i in 3:
			var offsets = [Vector3(-8.8, 2.1, 14.5), Vector3(.4, 2.02, 7.2), Vector3(11., 2., 6.3)]
			var target = [Vector3(0, 3.43, 1.), Vector3(2.52, 1.65, 3.55), Vector3(4., 3.28, 0.)]
			if zone == 3:
				offsets[1] = Vector3(-.8, 4.18, 7.6)
				target[1] = Vector3(-2.52, 4.85, 3.55)
			if zone == 4:
				offsets[0] = Vector3(-5.5, 2.1, 17.5)
				target[0] = Vector3(0., 5.4, 1.)
				offsets[2] = Vector3(5.18, 2.37, 6.8)
				target[2] = Vector3(4., 2.5, 1.7)
			g.cam.fov = [38., 30., 43.][i]
			g.cam.position = p + offsets[i]
			g.cam.look_at(p + target[i])
			g.model.actors.detail(g.cam)
			await RenderingServer.frame_post_draw
			var img = root.get_texture().get_image()
			if img.save_png(dest.path_join("street-%d-%d.png" % [zone, i])) != OK:
				quit(1)
				return
	await g.finish_recording()
