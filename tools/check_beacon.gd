extends "check_courier.gd"
## Probe the actual rescue, skipped cut, replay and ordinary departure. Test
## at multiple rates and angles without advancing the tactical simulation.
var inserts = 0
var poses = 0
var skips = 0
var margin = 1.
var closest = 10.


func win_here(c, direction, rescue):
	g.stage = g.route.size() - 1
	place(g.target())
	c.body.position = g.world.floor_at(g.target() + direction)
	c.mode = c.FOLLOW if rescue else c.WAITING
	g.hold_time = 4.
	g.objectives(.1)
	expect(g.state == "win" and g.ending.active, "objective")


func inspect(region, rate, cheap):
	g.economy = cheap
	var c = start(region * 5 + 1)
	var angle = float(region) * .53 + rate * .7
	var place_at = Vector3(0., 0., 4.9).rotated(Vector3.UP, angle)
	win_here(c, place_at, true)
	var end = g.ending
	var s = end.signal_shot
	expect(c.solved and s != null, "missing signal")
	if not s:
		return
	inserts += 1
	var root_pose = c.body.transform
	var start_time = g.elapsed
	var score = g.record.best.duplicate()
	var aircraft = end.aircraft.duplicate()
	var after = 0
	var last_eye = g.cam.position
	var insert = s.actor
	var hand
	var hit = -1.
	var hot = false
	var lit = false
	var zoom = false
	for n in ceili(rate * end.DURATION):
		var t = float(n) / rate
		g.phase = t
		end.advance(g)
		poses += 1
		if t < end.CUT:
			expect(not c.body.visible and is_instance_valid(s.actor), "double")
			expect(g.cam.position.distance_to(last_eye) < 2.2 / rate, "dolly jump")
			last_eye = g.cam.position
			var p = g.cam.position
			var above = p.y - g.world.height(p.x, p.z)
			closest = minf(closest, above)
			expect(above > .25, "ground")
			expect(s.plume.visible == (t >= s.STRIKE), "trigger")
			var wrist = s.actor.global_transform * s.actor.get_bone_pose(9) * Vector3(0, -.314, 0)
			expect(wrist.distance_to(s.handle.global_position) < .00005, "wrist")
			expect(g.clear_path(p, s.actor.position + Vector3.UP * 1.4), "occluded")
			var face = s.actor.global_transform * s.actor.get_bone_pose(1) * Vector3(0, .12, .06)
			for aim in [face, s.tip]:
				var local = g.cam.to_local(aim)
				var v = 1. - absf(local.y / (-local.z * tan(deg_to_rad(g.cam.fov) * .5)))
				margin = minf(margin, v)
				expect(v > .23 and g.cam.is_position_in_frustum(aim), ["letterbox", t, v])
			if hand != null:
				longest = maxf(longest, s.tip.distance_to(hand) * rate)
			hand = s.tip
			if s.fired:
				hot = true
				if hit < 0.:
					hit = t
				expect(
					s.light.light_energy > 1.8 and s.trail[0].distance_to(s.tip) < .00001, "flame"
				)
				if t > 1.6:
					lit = true
		else:
			after += 1
			expect(
				not is_instance_valid(insert) and c.body.visible and not s.established, "handover"
			)
			expect(not is_instance_valid(s.hiss), "signal leak")
			expect(g.cam.is_position_in_frustum(aircraft[0].global_position), "aircraft")
			if t > 3.6 and t < 4.6:
				expect(end.wake == null if cheap else end.wake.visible, "wake quality")
				zoom = true
		expect(c.body.transform == root_pose and g.elapsed == start_time, "frozen")
	expect(
		hot and lit and zoom and after > 0 and absf(hit - s.STRIKE) < 1. / rate + .00001, "timeline"
	)
	g.phase = end.DURATION
	end.advance(g)
	expect(not end.active and not is_instance_valid(aircraft[0]) and not end.wake, "aircraft leak")
	g.action("rewatch")
	expect(end.active and end.signal_shot != null, "replay")
	var double = end.signal_shot.actor
	g.phase = 1.6
	end.advance(g)
	g.action("accept")
	skips += 1
	expect(c.body.visible and not is_instance_valid(double) and not end.active, "skip")
	expect(g.record.best == score and g.elapsed == start_time, "frozen score")
	if cheap:
		var ordinary = start(region * 5 + 1)
		win_here(ordinary, place_at, false)
		expect(not ordinary.solved and not end.signal_shot and ordinary.body.visible, "solo")
		g.action("back")


## A rescue and a posted letter share one cut. Test release of the camera
## and audio, plus the rewards when the transition is replayed or skipped.
func paired(region, cheap):
	g.economy = cheap
	var index = region * 5 + 1
	var courier = start(index)
	var mask = g.cam.cull_mask
	g.dispatch.sent = true
	win_here(courier, Vector3(0., 0., 3.), true)
	var ending = g.ending
	var earned = g.record.letters.duplicate()
	expect(earned.count(index) == 1 and courier.solved, "both rewards")
	for skip in [false, true]:
		if skip:
			g.action("rewatch")
		var flare = ending.signal_shot
		var room = ending.postroom
		expect(flare != null and room != null, "paired scenes")
		if not flare or not room:
			return
		var desk = room.set_piece
		g.phase = ending.CUT - .01
		ending.advance(g)
		expect(flare.fired and not desk.visible and not courier.body.visible, "flare first")
		g.phase = ending.CUT
		ending.advance(g)
		expect(not flare.established and courier.body.visible and desk.visible, "desk second")
		expect(not is_instance_valid(flare.hiss) and g.cam.cull_mask == room.LAYER, "transfer")
		g.phase = ending.CUT + room.HIT + .02
		ending.advance(g)
		expect(room.ink and is_instance_valid(room.voice), "receipt")
		if skip:
			g.action("back")
		else:
			g.phase = ending.DURATION
			ending.advance(g)
		expect(
			not ending.active and not is_instance_valid(desk) and g.cam.cull_mask == mask, "cleanup"
		)
		expect(g.record.letters == earned and courier.body.visible, "paired replay")


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for region in 5:
		for rate in [10, 24, 60]:
			for cheap in [false, true]:
				inspect(region, rate, cheap)
				await process_frame
		for cheap in [false, true]:
			paired(region, cheap)
			await process_frame
	g.change("menu")
	print("PAIRED 10 rescues with mail, 10 replays")
	print(
		"BEACON ",
		checks,
		" checks, ",
		inserts,
		" inserts, ",
		poses,
		" poses, ",
		skips,
		" skips, margin ",
		margin,
		" terrain ",
		closest,
		" speed ",
		longest,
		" issues ",
		issues
	)
	await g.finish_recording(0 if issues.is_empty() else 1)
