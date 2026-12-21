extends "touch_run.gd"
## Scripted touchscreen take in mission 16. Position the player once before
## the first frame. The rest of the take uses only touch events.
var point
var glass = false


func drive(frame):
	if frame % 2 == 1:
		release(3)
	match frame:
		4:
			touch(1, Vector2(716, 361), true)
		30:
			tap("scope")
		46:
			tap("hold")
		62:
			tap("zoom")
		88:
			tap("fire")
			glass = g.notify.contains("Verre")
			print("SHOT ", g.notify)
		130:
			tap("scope")
		136:
			touch(0, Vector2(158, 509), true)
		144:
			tap("reload")
		185:
			release(0)
		198:
			release(1)
	if frame >= 137 and frame < 143:
		drag(0, Vector2(-2., -13.))
	if frame >= 5 and frame < 198:
		var target = point + Vector3(2.87, -2.91, .16) * smoothstep(132., 193., frame)
		var delta = target - g.cam.position
		var dx = wrapf(g.yaw - atan2(-delta.x, -delta.z), -PI, PI)
		var dy = g.pitch - atan2(delta.y, Vector2(delta.x, delta.z).length())
		var gain = (
			.0033 * tan(deg_to_rad(g.cam.fov) * .5) / tan(deg_to_rad(27.)) * lerpf(1., .85, g.ads)
		)
		drag(1, (Vector2(dx, dy) * .22 / gain).limit_length(9.))


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or g.mission != 15 or not g.touch:
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.tips = false
	var p = preload("streets.gd").anchor(g.world, 3)
	point = p + Vector3(-2.72, 4.91, 3.562)
	var start = g.world.floor_at(p + Vector3(-5., 0., 19.))
	g.pos = start
	g.yaw = -.33
	g.pitch = .081
	var proof = "proof" in g.args
	for n in 216:
		drive(n)
		g._process(1. / 24.)
		var save = n in [3, 24, 49, 75, 87, 88, 89, 90, 92, 99, 113, 126, 141, 163, 194]
		if not proof or save or n in [0, 31, 45, 61, 131, 143]:
			await RenderingServer.frame_post_draw
		if proof and save:
			root.get_texture().get_image().save_png(
				OS.get_environment("CAPTURE_DIR").path_join("drive-%03d.png" % n)
			)
	if (
		not glass
		or g.shots != 1
		or g.downs != 0
		or g.mag != 5
		or g.reserve != 29
		or g.world.impacts.marks.size() != 1
		or not g.world.architecture.houses.any(func(h): return h.mask != 0)
		or g.pos.distance_to(start) < 5.
		or not fingers.is_empty()
	):
		errors.append(["result", g.stage, g.shots, g.downs, g.mag, g.reserve, g.pos, glass])
	print("WINDOW ", actions, " events ", g.pos.distance_to(start), " metres ", errors)
	if errors.is_empty():
		await g.finish_recording()
	else:
		quit(1)
