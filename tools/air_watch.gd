extends "touch_run.gd"
## Touch-only harness, following the second aircraft from the road.
## Lead prediction is used for this recording only. The player aims manually.
const COUNT = 168
const STILLS = [8, 26, 39, 45, 52, 57, 60, 63, 66, 69, 72, 77, 82, 88, 94, 107, 123, 149]
var seen = {}
var closest = INF


func pan(dx, dy, gain):
	var scale = (
		.0033 * tan(deg_to_rad(g.cam.fov) * .5) / tan(deg_to_rad(27.)) * lerpf(1., .85, g.ads)
	)
	drag(1, (Vector2(dx, dy) * gain / scale).limit_length(118.))


func follow(n):
	if n in [2, 43, 51, 72, 98]:
		release(3)
	match n:
		1:
			tap("run")
			touch(0, Vector2(154, 526), true)
		3:
			drag(0, Vector2(87, -10))
		32:
			release(0)
		2:
			touch(1, Vector2(698, 331), true)
		42, 97:
			tap("scope")
		50:
			tap("hold")
		71:
			tap("zoom")
		151:
			release(1)
	if n >= 3 and n < 28:
		pan(g.yaw + .34, g.pitch - .16, .15)
	if n >= 28 and n < 104:
		var b = g.barrage
		var aircraft = b.aircraft[1]
		var delta = aircraft.position - g.cam.position
		var v = -b.heading.z * 52.
		v.y = 4.2 * cos(1.4 * (g.elapsed - b.start - .82))
		var look = delta + v * (.065 if n >= 41 else .12)
		var dx = wrapf(g.yaw - atan2(-look.x, -look.z), -PI, PI)
		var dy = g.pitch - atan2(look.y, Vector2(look.x, look.z).length())
		pan(dx, dy, .62 if n >= 41 else .24)
	if n >= 104 and n <= 150:
		var delta = g.target() - g.cam.position
		pan(
			wrapf(g.yaw - atan2(-delta.x, -delta.z), -PI, PI),
			g.pitch - atan2(delta.y, Vector2(delta.x, delta.z).length()) - .07,
			.09
		)


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not g.touch or g.mission != 0 or not dest.is_absolute_path():
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.tips = false
	var levels = []
	var scoped = 0
	for n in COUNT:
		follow(n)
		g._process(1. / 24.)
		var body = g.barrage.aircraft[1]
		var mesh = body.mesh.resource_path.get_file()
		if levels.is_empty() or levels.back() != mesh:
			levels.append(mesh)
			print("LOD ", n, " ", mesh, " ", g.cam.fov)
		if n in range(53, 96):
			var pixel = g.cam.unproject_position(body.position)
			var d = pixel.distance_to(Vector2(640, 360))
			closest = minf(closest, d)
			if g.cam.fov < 10. and d < 90 and body.mesh == g.ending.FRAME:
				scoped += 1
			seen[g.zoom] = true
		if n in STILLS or "proof" not in g.args or n in [0, 41, 49, 70, 96]:
			await RenderingServer.frame_post_draw
		if n in STILLS:
			if root.get_texture().get_image().save_png(dest.path_join("watch-%03d.png" % n)) != OK:
				errors.append("save")
	if (
		g.state != "play"
		or g.shots != 0
		or g.scope
		or g.zoom != 10
		or not fingers.is_empty()
		or not g.recon.complete()
		or not g.recon.fresh(g)
		or g.recon.contacts.size() != 3
		or scoped < 30
		or seen.size() != 2
		or (
			levels
			!= [
				"liaison_far.res",
				"liaison_mid.res",
				"liaison.res",
				"liaison_mid.res",
				"liaison_far.res"
			]
		)
		or g.pos.distance_to(g.spawn) < 7.
	):
		errors.append([g.state, g.shots, g.scope, g.zoom, fingers, scoped, seen, levels])
	print("MOVE ", g.pos, " distance ", g.pos.distance_to(g.spawn))
	print("WATCH ", actions, " touches ", scoped, " tracked min ", closest, " errors ", errors)
	await g.finish_recording(0 if errors.is_empty() else 1)
