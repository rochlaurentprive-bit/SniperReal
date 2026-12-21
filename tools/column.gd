extends SceneTree
## Five tracking shots for an offline short. Original maps, lights and actors.
## Offsets are relative to an existing truck, with no added scene geometry.
const SHOTS = [
	[
		Vector3(-6.55, 1.52, 7.85),
		Vector3(-3.36, 2.12, 8.52),
		Vector3(0., 1.47, .34),
		Vector3(0., 1.52, .07),
		29.
	],
	[
		Vector3(4.6, 1.25, 3.15),
		Vector3(4.61, 1.94, .23),
		Vector3(1., 1.4, 1.5),
		Vector3(1., 1.58, .72),
		31.
	],
	[
		Vector3(-5.9, 2.16, -8.25),
		Vector3(-3.95, 2.76, -7.31),
		Vector3(0., 1.32, -.83),
		Vector3(0., 1.74, -1.47),
		32.
	],
	[
		Vector3(1.81, 1.59, 5.14),
		Vector3(3.39, 2.18, 6.32),
		Vector3(.52, 1.65, 2.27),
		Vector3(-.08, 1.77, 1.52),
		32.
	],
	[
		Vector3(-3.93, 2.21, 7.41),
		Vector3(-6.27, 1.53, 9.24),
		Vector3(.2, 1.47, .54),
		Vector3(.12, 1.71, .06),
		31.
	],
]


func _initialize():
	call_deferred("run")


func run():
	var args = OS.get_cmdline_user_args()
	var dest = OS.get_environment("CAPTURE_DIR")
	if not DirAccess.dir_exists_absolute(dest) or not "exercise" in args:
		quit(2)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	var dt = 1. / 24.
	for zone in 5:
		g.change("menu")
		g.mission = zone * 5
		g.setup()
		g.deploy()
		g.change("play")
		g.hud.hide()
		g.gun.hide()
		g.world.focus(.87)
		var spot = (
			Vector3(4.3, 0., 45.)
			if zone == 0
			else Vector3(7. * (1 if zone % 2 == 0 else -1), 0., 5.)
		)
		var p = g.world.floor_at(spot)
		var shot = SHOTS[zone]
		for i in 48:
			var t = i / 47.
			var u = lerpf(t, smoothstep(0., 1., t), .31)
			g.cam.position = p + shot[0].lerp(shot[1], u)
			g.cam.look_at(p + shot[2].lerp(shot[3], u))
			g.cam.fov = shot[4]
			g.elapsed += dt
			g.patrol.step(g, dt, 0.)
			for sails in g.world.mills:
				sails.rotation.z -= dt * .36
			if g.flakes:
				g.flakes.position = g.cam.position + Vector3.UP * 8
			g.model.actors.detail(g.cam)
			g.audio.update(g, dt)
			g.audio.log_frame(g)
			if "proof" in args and not i in [0, 23, 47]:
				continue
			await RenderingServer.frame_post_draw
			if i in [0, 23, 47]:
				root.get_texture().get_image().save_png(
					dest.path_join("region-%d-%02d.png" % [zone, i])
				)
		print("REGION ", zone, " 48 frames")
	await g.finish_recording()
