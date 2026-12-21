extends SceneTree
## Fire through the normal weapon logic. Drive the transients at fixed and
## variable frame intervals and ensure that restarts retire every old object.
var checks = 0
var errors = []


func _initialize():
	call_deferred("run")


func expect(condition, label):
	checks += 1
	if not condition:
		errors.append(label)


func shoot_at(g, rig):
	var p = rig.position + Vector3.UP * 1.22
	g.pos = g.world.floor_at(p + Vector3(0, 0, 2.4))
	g.cam.position = p + Vector3(0, .12, 2.4)
	g.cam.look_at(p)
	g.cool = 0.
	g.action("fire")


func setup_mesh(g):
	var parts = g.model.actors.library.radio[0][1]
	var wire = parts[0]
	var proxy = parts[1]
	var close_count = 0
	for i in wire.get_surface_count():
		close_count += wire.surface_get_array_index_len(i)
	expect(close_count < 18000 and wire.get_surface_count() <= 8, "near budget")
	expect(
		proxy.get_surface_count() == 1 and proxy.surface_get_array_index_len(0) <= 1200,
		"distant budget"
	)
	var bounds = wire.get_aabb()
	var distant = proxy.get_aabb()
	expect(
		(
			bounds.position.distance_to(distant.position) < .01
			and bounds.end.distance_to(distant.end) < .01
		),
		"bounds"
	)
	for r in g.radios.values():
		expect(r.get_child(0).mesh in parts, "shared meshes")


func follow(g, damage, low):
	var voice = damage.audio
	expect(voice is AudioStreamPlayer3D and voice.stream == g.clips.arc, "voice")
	expect(absf(voice.position.y - damage.position.y - 1.26) < .001, "location")
	expect(not voice.stream.loop and voice.stream.get_length() < 1.9, "short cue")
	expect(is_instance_valid(damage.flash) != low, "eco lamp")
	expect(damage.sparks.size() == (23 if low else 46), "trails budget")
	expect(damage.clouds.size() == (10 if low else 19), "smoke budget")
	expect(damage.scraps.size() == (5 if low else 10), "shard budget")
	if low:
		await physics_frame
		await physics_frame
	g.action("back")
	g._process(.06)
	expect(
		(
			g.state == "pause"
			and (voice.stream_paused or (damage.pending and not voice.playing))
			and damage.age == 0.
		),
		"pause"
	)
	g.action("back")
	expect(not voice.stream_paused and voice.playing and g.state == "play", "resume")
	var piece = damage.trajectory(damage.scraps[0]).origin
	damage.step(.11)
	expect(
		damage.trails.visible_instance_count > 0 and damage.smoke.visible_instance_count > 0, "live"
	)
	var previous = damage.trajectory(damage.scraps[0]).origin
	expect(previous.distance_to(piece) > .04, "flight")
	# The headless dummy renderer returns identity transforms.
	if DisplayServer.get_name() != "headless":
		expect(
			damage.fragments.get_instance_transform(0).origin.is_equal_approx(previous),
			"render transform"
		)
	var rate = 24 if low else 60
	for i in rate * 6:
		damage.step(1. / rate)
		if i == rate:
			expect(damage.trails.visible_instance_count == 0, "sparks end")
			expect(low or not damage.flash.visible, "flash end")
		if i == rate * 2:
			expect(damage.fragments.visible_instance_count == 0, "debris end")
			expect(damage.smoke.visible_instance_count > 0, "residual plume")
		if i == rate * 4:
			expect(damage.flare.visible_instance_count == 0, "afterglow end")
	expect(not is_instance_valid(damage.burst) and damage.get_child_count() == 1, "cleanup")
	expect(damage.get_child(0).mesh == g.model.field.spent, "wreck")
	expect(
		damage.sparks.is_empty() and damage.scraps.is_empty() and damage.clouds.is_empty(),
		"retire buffers"
	)


func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for mission in [2, 6, 12, 15, 21]:
		g.change("menu")
		g.mission = mission
		g.setup()
		setup_mesh(g)
		for low in [false, true]:
			g.economy = low
			g.deploy()
			g.change("play")
			while g.goal() != "R" and g.stage + 1 < g.route.size():
				g.stage += 1
			expect(g.goal() == "R", "route")
			var stage = g.stage
			var rig = g.radios[g.site()]
			var field = g.model.field
			shoot_at(g, rig)
			g.objectives(.01)
			expect(
				not rig.visible and g.stage == stage + 1 and g.shots == 1 and g.mag == 4,
				"objective"
			)
			expect(field.ruins.size() == 1, "destroy once")
			if field.ruins.is_empty():
				continue
			var ruin = field.ruins[0]
			expect(ruin.position == rig.position, "stable origin")
			await follow(g, ruin, low)
			shoot_at(g, rig)
			expect(field.ruins.size() == 1 and g.record.misses == 1, "spent")
			var another = g.radios[(int(g.route[stage][1]) + 1) % 5]
			shoot_at(g, another)
			expect(field.ruins.size() == 2 and not another.visible, "second set")
			if field.ruins.size() > 1:
				var second = field.ruins[1]
				expect(second.get_child(0).mesh == ruin.get_child(0).mesh, "shared wreck")
				var clip = second.audio
				g.action("restart")
				expect(not is_instance_valid(second) and not is_instance_valid(ruin), "reset")
				expect(field.ruins.is_empty() and rig.visible and another.visible, "restored")
				expect(
					not is_instance_valid(clip) or clip.is_queued_for_deletion(), "retired voice"
				)
				g.change("play")
			await process_frame
	# The allied listening post is never one of the destructible sets.
	g.change("menu")
	g.mission = 7
	g.setup()
	g.deploy()
	g.change("play")
	shoot_at(g, g.receiver)
	expect(g.receiver.visible and g.model.field.ruins.is_empty() and g.stage == 0, "receiver")
	print("RADIOS ", checks, " failures ", errors)
	if errors:
		quit(1)
		return
	await g.finish_recording()
