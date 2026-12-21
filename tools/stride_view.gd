extends SceneTree


## Same tracking shot and root motion across both releases, independent of AI.
func _initialize():
	call_deferred("run")


func run():
	var out = OS.get_environment("CAPTURE_DIR")
	var args = OS.get_cmdline_user_args()
	if not DirAccess.dir_exists_absolute(out) or not "exercise" in args:
		quit(2)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.deploy()
	g.change("play")
	g.hud.hide()
	g.gun.hide()
	g.cam.fov = 23.
	g.world.focus(1.)
	var e = g.enemies[1]
	var b = e.body
	var base = Vector3(-3.6, 0., 20.)
	b.position = g.world.floor_at(base)
	b.rotation.y = PI / 2.
	b.reset_pose(1.)
	var dt = 1. / 24.
	for n in 112:
		var t = n * dt
		if n < 72:
			b.position = g.world.floor_at(base + Vector3.RIGHT * (1.17 * t))
			b.animate(dt, t, t * 1.17 * 4.3, true, 0.)
		else:
			e.alive = false
			g.patrol.step(g, dt, 0.)
		var focus = b.position + Vector3.UP * .9 + Vector3(.24, -.51, 0.) * smoothstep(72., 98., n)
		g.cam.position = focus + Vector3(.35, 1.28, 5.2)
		g.cam.look_at(focus)
		g.model.actors.detail(g.cam)
		var capture = n in [5, 12, 18, 23, 30, 40, 52, 63, 72, 78, 84, 89, 95, 102, 111]
		if "proof" in args and not capture:
			continue
		await RenderingServer.frame_post_draw
		if (
			capture
			and root.get_texture().get_image().save_png(out.path_join("step-%03d.png" % n)) != OK
		):
			quit(1)
			return
	await g.finish_recording()
