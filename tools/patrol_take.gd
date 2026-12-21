extends SceneTree


## Directed first-person take. Only the starting position and user actions are
## scripted. Patrol, detection, shot and animation all run in the game loop.
func _initialize():
	call_deferred("run")


func run():
	var args = OS.get_cmdline_user_args()
	if not "exercise" in args:
		quit(2)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.deploy()
	g.change("play")
	g.tips = false
	g.action("crouch")
	var e = g.enemies[3 * g.site() + 1]
	g.pos = g.world.floor_at(e.start + Vector3(1.8, 0., 27.))
	var received = {}
	var steps = 0
	var falls = 0
	var errors = []
	for n in 192:
		var target = e.body.position + Vector3.UP * (1.01 - .58 * smoothstep(117., 143., n))
		var delta = target - (g.pos + Vector3.UP * 1.07)
		g.yaw = atan2(-delta.x, -delta.z)
		g.pitch = atan2(delta.y, Vector2(delta.x, delta.z).length())
		if n in [12, 158]:
			g.action("scope")
		if n == 35:
			g.action("zoom")
			g.action("hold")
		if n == 115:
			g.action("fire")
		g._process(1. / 24.)
		# Check each new 3D cue against the actual contact point on that tick.
		var expected = []
		for guard in g.enemies:
			var gait = guard.body.gait
			if (
				guard.alive
				and gait.contact >= 0
				and gait.last_length > .21
				and guard.body.position.distance_to(g.pos) < 38.
			):
				expected.append(gait.feet[gait.contact].origin + Vector3.UP * .09)
		for voice in g.get_children():
			if not voice is AudioStreamPlayer3D or received.has(voice.get_instance_id()):
				continue
			received[voice.get_instance_id()] = true
			match voice.get_meta("clip", ""):
				"step":
					steps += 1
					var found = expected.find(voice.position)
					if found < 0:
						errors.append(["misplaced", n])
					else:
						expected.remove_at(found)
				"kit":
					falls += 1
					if (
						e.fall < .48
						or e.fall > .53
						or voice.position.distance_to(e.body.position + Vector3.UP * .18) > .001
					):
						errors.append(["kit", n])
		if not expected.is_empty():
			errors.append(["missing", n])
		if n % 24 == 0:
			print(n, " ", e.body.position, " ", e.mode, " ", g.hp, " ", g.goal(), g.site())
		if DisplayServer.get_name() == "headless":
			await process_frame
		elif "proof" in args:
			if n in [5, 30, 44, 66, 92, 109, 114, 119, 125, 129, 134, 139, 148, 156, 175]:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(
					OS.get_environment("CAPTURE_DIR").path_join("take-%03d.png" % n)
				)
		else:
			await RenderingServer.frame_post_draw
	print("CUES ", steps, " steps ", falls, " falls ", errors)
	if steps < 5 or falls != 1 or not errors.is_empty():
		quit(1)
		return
	print("TAKE ", g.shots, " ", g.downs, " ", e.fall, " ", g.mag, " ", g.hp)
	if g.shots != 1 or g.downs != 1 or e.alive or e.fall != 1. or g.mag != 4 or g.hp <= 0:
		quit(1)
		return
	await g.finish_recording()
