extends SceneTree
## Offline close-ups using the actual view model, regional lighting, shot and
## reload clocks. Custom framing and pans. No extra lights or proxy meshes.
const CAMERAS = [
	[Vector3(0, 1.56, 58), Vector3(4.3, 2.3, 45), 35.],
	[Vector3(-14.38, 1.65, -3), Vector3(-14.7, 3., -16), 36.],
	[Vector3(1., 1.61, 46.), Vector3(-8, 2.65, -10.), 46.],
	[Vector3(-32, 1.66, 33.), Vector3(-28, 3., 16.), 48.],
	[Vector3(-22, 1.57, 9.), Vector3(-17, 3.4, -13.), 37.],
]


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
	var dt = 1. / 24.
	for zone in 5:
		g.change("menu")
		g.mission = zone * 5
		g.setup()
		g.deploy()
		g.change("play")
		g.hud.hide()
		g.world.focus(.7)
		var route = CAMERAS[zone]
		var start = g.world.floor_at(route[0]) + Vector3.UP * route[0].y
		var end = g.world.floor_at(route[1]) + Vector3.UP * route[1].y
		g.pos = g.world.floor_at(start)
		g.elapsed = 1.
		for i in 48:
			var t = i / 47.
			var s = lerpf(t, smoothstep(0., 1., t), .56)
			g.cam.fov = route[2]
			g.cam.position = start + Vector3.RIGHT * .73 * (s - .5)
			g.cam.look_at(end + Vector3.RIGHT * (s - .5) * 1.55)
			if zone == 2 and i == 9:
				g.action("fire")
			if zone == 3 and i == 0:
				g.mag = 4
				g.action("reload")
			g.advance_weapon(dt)
			g.elapsed += dt
			g.gun.ammo = g.mag
			g.gun.pose(
				t * 2.,
				g.kick,
				0.,
				g.cool,
				g.reload_total - g.reload_time,
				g.reload_time,
				g.reload_total
			)
			match zone:
				0:
					g.gun.position += Vector3(-.081 + .027 * s, .072, .028 * s)
					g.gun.rotation += Vector3(.042, .112 - .124 * s, .069 * s)
				1:
					g.gun.position = Vector3(-.124 + .065 * s, -.087, -.415)
					g.gun.rotation = Vector3(.03, -.91 + .19 * s, .2)
				4:
					g.gun.position += Vector3(-.015 - .043 * s, .031 + .044 * s, .07 * s)
					g.gun.rotation += Vector3(.02, -.18 + .14 * s, .043)
			if g.flakes:
				g.flakes.position = g.cam.position + Vector3.UP * 8.
			g.patrol.step(g, dt, 0.)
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
