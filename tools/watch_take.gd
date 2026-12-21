extends SceneTree
## External views of the live AI. Only the camera is staged. Restore gameplay
## camera before every tick so the observers never influence perception.
const STILL = [0, 17, 36, 59, 60, 80, 98, 117, 135, 136, 155, 175, 195, 215]
var g
var focus


func _initialize():
	call_deferred("run")


func camera(n):
	var eye
	var target
	var soldier = g.enemies[1].body
	if n < 60:
		var t = n / 59.
		eye = focus + Vector3(-6.9 - .82 * t, 5.1 - 2.35 * t, 2.9 - 1.7 * t)
		target = focus.lerp(
			soldier.position + Vector3.UP * 1.23, .39 + .51 * smoothstep(.13, .96, t)
		)
		g.cam.fov = lerpf(39., 26., t)
	elif n < 136:
		var t = (n - 60.) / 75.
		eye = Vector3(-2.37 + 2.76 * t, 1.55 + .52 * t, 21.9 + .71 * t)
		target = soldier.position + Vector3.UP * 1.13
		g.cam.fov = 30.
	else:
		var t = (n - 136.) / 79.
		eye = soldier.position + Vector3(-2.42 - t, 1.54, 2.12 - t * 1.85)
		target = soldier.position + Vector3.UP * 1.38
		g.cam.fov = 25.
	g.cam.position = eye
	g.cam.look_at(target)
	g.world.focus(.82)
	g.model.actors.detail(g.cam)


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or g.mission != 0 or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.hud.hide()
	g.crouch = true
	g.pos = g.world.floor_at(Vector3(-1.920095, 0., 44.55923))
	g.yaw = -.24526
	g.pitch = .15475
	g.testing = true
	for i in 216:
		if i == 156:
			g.lure.begin(g, 1)
		if i == 186:
			g.lure.release(g, 1)
		g.tick(1. / 24.)
	focus = g.lure.curve[-1]
	g.testing = false
	var proof = "proof" in g.args
	var paired = false
	var closest = 100.
	var prior = g.cam.global_transform
	for n in 216:
		g.cam.global_transform = prior
		g.tick(1. / 24.)
		prior = g.cam.global_transform
		paired = (
			paired or (g.enemies[1].task == g.patrol.CHECK and g.enemies[0].task == g.patrol.WATCH)
		)
		closest = minf(closest, g.enemies[1].body.position.distance_to(focus))
		g.gun.hide()
		camera(n)
		g.audio.update(g, 1. / 24.)
		g.audio.log_frame(g)
		if not proof or n in STILL:
			await RenderingServer.frame_post_draw
		if n in STILL:
			var path = dest.path_join("watch-%03d.png" % n)
			if root.get_texture().get_image().save_png(path) != OK:
				quit(1)
				return
	print("SENTRIES pair ", paired, " nearest ", closest, " contacts ", g.patrol.contacts)
	await g.finish_recording(0 if paired and closest < 1.3 and g.patrol.contacts == 0 else 1)
