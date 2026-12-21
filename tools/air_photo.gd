extends "touch_run.gd"
## Mission 06. Follow the parcel from deployment solely through virtual touch inputs.
## Pass 'restore' for the second process in the isolated persistence test.
const PICKS = [14, 34, 48, 62, 71, 73, 85, 110, 126, 141, 178, 207]


func drive(frame):
	match frame:
		2:
			touch(1, Vector2(740, 322), true)
		41, 87:
			tap("scope")
		42, 60, 73, 88:
			release(3)
		59:
			tap("hold")
		72:
			tap("photo")
		128:
			release(1)
		129:
			tap("crouch")
		130:
			release(3)
		135:
			touch(0, Vector2(150, 503), true)
		136:
			drag(0, Vector2(0, -84))
		203:
			release(0)
	if frame >= 3 and frame < 128:
		var delta = g.target() - g.cam.position
		var optics = tan(deg_to_rad(g.cam.fov) * .5) / tan(deg_to_rad(27.))
		var gain = .0033 * optics * lerpf(1., .85, g.ads)
		delta.y += lerpf(1.45, -.32, g.ads)
		var dx = wrapf(g.yaw - atan2(-delta.x, -delta.z), -PI, PI)
		var dy = g.pitch - atan2(delta.y, Vector2(delta.x, delta.z).length())
		drag(1, (Vector2(dx, dy) * .35 / gain).limit_length(21.))


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	var args = OS.get_cmdline_user_args()
	var exercise = "exercise" in args
	if not DirAccess.dir_exists_absolute(dest) or not "touch" in args:
		quit(2)
		return
	if not exercise and not OS.get_user_data_dir().begins_with(dest.path_join("data/")):
		quit(2)
		return
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if g.mission != 5 or not g.touch:
		quit(2)
		return
	if "restore" in args:
		if (
			g.album.prints.keys() != [5]
			or not g.cleared.is_empty()
			or not g.record.awards.is_empty()
		):
			errors.append("persistence")
		g.action("album")
		g.hud.queue_redraw()
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(dest.path_join("Reprise.png"))
		print("REOPEN ", g.album.prints.keys(), " errors ", errors)
		await g.finish_recording(0 if errors.is_empty() else 1)
		return
	g.deploy()
	g.change("play")
	g.tips = false
	for n in 216:
		drive(n)
		g._process(1. / 24.)
		if n == 71:
			print("AIR PHOTO ready ", g.album.ready, " aim ", g.album.point)
		if "proof" not in args or n in PICKS or n in [0, 40, 58, 72, 86, 88]:
			await RenderingServer.frame_post_draw
		if n in PICKS:
			root.get_texture().get_image().save_png(dest.path_join("air-%03d.png" % n))
	if (
		not g.album.prints.has(5)
		or g.album.failed
		or g.shots
		or g.patrol.contacts
		or not g.delivery.landed
		or not fingers.is_empty()
		or g.state != "play"
	):
		errors.append(
			[
				g.album.prints.keys(),
				g.album.failed,
				g.shots,
				g.patrol.contacts,
				g.delivery.landed,
				fingers,
				g.state
			]
		)
	print(
		"AIR PHOTO ",
		actions,
		" events, ",
		g.shots,
		" shots, ",
		g.patrol.contacts,
		" contacts, errors ",
		errors
	)
	await g.finish_recording(0 if errors.is_empty() else 1)
