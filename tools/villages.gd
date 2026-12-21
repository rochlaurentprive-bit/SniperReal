extends SceneTree
## Five tracking shots for an offline short. Original maps, lights and actors.
## Match the reference buildings of streets.gd, using house-local offsets.
const SHOTS = [
	[
		Vector3(-12., 1.6, 13.9),
		Vector3(-8., 2.34, 15.6),
		Vector3(-.4, 4.23, 0.),
		Vector3(-.25, 4.23, 1.),
		37.
	],
	[
		Vector3(-.56, 1.74, 7.47),
		Vector3(2.46, 1.77, 7.16),
		Vector3(2., 1.59, 3.42),
		Vector3(2.52, 1.77, 3.51),
		35.
	],
	[
		Vector3(13.5, 2.66, 6.2),
		Vector3(13.6, 2.87, 2.6),
		Vector3(4., 3.97, 1.),
		Vector3(4., 3.96, -.34),
		50.
	],
	[
		Vector3(-5.6, 4.33, 7.9),
		Vector3(-2.18, 4.75, 8.01),
		Vector3(-2.75, 4.79, 3.25),
		Vector3(-2.17, 4.89, 3.36),
		31.
	],
	[
		Vector3(-6.12, 2.9, 18.),
		Vector3(-2.2, 4.3, 19.2),
		Vector3(-2., 5.64, 0.),
		Vector3(-1., 5.63, 0.),
		39.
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
		var p = preload("streets.gd").anchor(g.world, zone)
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
