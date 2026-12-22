extends SceneTree
## Run with a graphics driver. Headless Dummy returns identity for MultiMesh transforms.
## Check time, spatial audio and the lifetime of the opening set on all routes.
var issues = []
var g
var poses = 0
var min_ground = INF
var latest = 0.
var falls = 0
var bursts = 0


func _initialize():
	call_deferred("run")


func check(ok, label):
	if not ok and issues.size() < 15:
		issues.append([g.mission + 1, g.economy, label])


func chutes(o, t):
	var count = 6 if g.economy else 12
	check(o.formation.instance_count == count, "count")
	for i in count:
		var transform = o.formation.get_instance_transform(i)
		var p = transform.origin
		check(p.is_finite() and transform.basis.determinant() > .999, "rig")
		var bottom = transform * Vector3(0., -7.5, 0.)
		var gap = bottom.y - g.world.height(bottom.x, bottom.z)
		min_ground = minf(min_ground, gap)
		check(gap > .25, [i, "terrain", gap])
		check(absf(p.y - o.offsets[i].y + (t - 1.625) * 4.45) < .0001, "drop")
		for block in g.world.blocks:
			if block.has_point(bottom):
				check(false, [i, "solid", bottom])
				break


func shell(o, t):
	var age = t - o.TIMES[g.zone]
	var expected = 26 if g.economy else 64
	if age < 0:
		check(o.vapor.visible_instance_count == 0 and o.heard < 0., "premature")
	else:
		check(o.vapor.visible_instance_count == expected, "dust")
		check(is_instance_valid(o.light) != g.economy, "light")
		var travel = g.cam.position.distance_to(o.point) / o.SPEED
		if o.heard == t:
			check(age >= travel and age - travel < .045, "wave")
			latest = maxf(latest, age)
		if age > travel + .44:
			check(o.heard > 0 and o.echo > o.heard, "echo")


func inspect():
	var o = g.cinema.opening
	var view = g.cam.transform
	var old = g.enemies[3 * g.site()].body.position
	for n in 78:
		var t = n / 24.
		g.phase = t
		g.briefing_camera()
		poses += 1
		if g.zone < 2:
			chutes(o, t)
		else:
			shell(o, t)
		check(
			g.elapsed == 0. and g.shots == 0 and g.enemies[3 * g.site()].body.position == old,
			"game state"
		)
	if g.zone < 2:
		falls += o.formation.instance_count
	else:
		bursts += 1
		check(o.audio.size() == 2, "two voices")
		for voice in o.audio:
			check(is_instance_valid(voice) and voice is AudioStreamPlayer3D, "spatial")
	g.phase = 3.42
	g.briefing_camera()
	check(o.audio.is_empty(), "cut")
	if g.zone >= 2:
		check(
			(
				is_instance_valid(o.root)
				and o.fire.visible_instance_count == 0
				and o.debris.visible_instance_count == 0
			),
			"tail"
		)
	else:
		check(not is_instance_valid(o.root), "retire")
	g.action("accept")
	check(
		g.cinema.opening == null and not is_instance_valid(o.root) and g.state == "play", "release"
	)
	check(g.elapsed == 0. and g.cam.fov == 54. and g.cam.transform != view, "handover")
	g.deploy()
	o = g.cinema.opening
	g.phase = 1.89
	g.briefing_camera()
	g.action("accept")
	check(o.audio.is_empty() and not is_instance_valid(o.root) and g.state == "play", "skip")


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for index in 25:
		g.change("menu")
		g.mission = index
		g.setup()
		for eco in [false, true]:
			g.economy = eco
			g.quality()
			g.deploy()
			inspect()
			await process_frame
	print(
		"OVERTURE ",
		poses,
		" poses, ",
		falls,
		" chutes, ",
		bursts,
		" bursts, min ",
		min_ground,
		" delay ",
		latest,
		" errors ",
		issues
	)
	await g.finish_recording(0 if issues.is_empty() else 1)
