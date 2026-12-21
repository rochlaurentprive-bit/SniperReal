extends "diversion_take.gd"
## Reuse the recorded gestures. In the control pass finger 3 pans from
## bare ground instead of pressing the pebble. Every drag is replayed exactly.
var comparison = false
var tape = []
var cursor = 0


func drag(index, amount):
	if comparison:
		amount = tape[cursor]
		cursor += 1
	else:
		tape.append(amount)
	super.drag(index, amount)


func tap(key):
	if comparison and key == "pebble":
		touch(3, Vector2(737, 341), true)
	else:
		super.tap(key)


func coord(p):
	return [snappedf(p.x, .001), snappedf(p.z, .001)]


func track(e):
	return [coord(e.body.position), snappedf(e.body.rotation.y, .001), e.task, e.mode]


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or g.mission != 0 or not g.touch or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	g.testing = true
	var data = {"stills": STILLS, "boxes": [], "runs": []}
	for b in g.world.blocks:
		if b.position.x < 13 and b.end.x > -13 and b.end.z > 2 and b.position.z < 61:
			data.boxes.append([coord(b.position), coord(b.size)])
	var maximum = 0.
	for control in [false, true]:
		comparison = control
		g.deploy()
		g.change("play")
		g.tips = false
		escort = g.enemies[1]
		var frames = []
		for n in 432:
			drive(n)
			g.tick(1. / 24.)
			if n in [0, 49, 155, 251, 275, 385, 390]:
				await RenderingServer.frame_post_draw
			var frame = [
				coord(g.pos),
				track(escort),
				track(g.enemies[0]),
				g.patrol.status,
				g.crouch,
				snappedf(g.yaw, .001)
			]
			frames.append(frame)
			if control:
				var base = data.runs[0][n]
				if base[0] != frame[0] or base[5] != frame[5] or (n < 232 and base[1] != frame[1]):
					errors.append(["mismatch", n])
				var delta = (
					Vector2(base[1][0][0], base[1][0][1]) - Vector2(frame[1][0][0], frame[1][0][1])
				)
				maximum = maxf(maximum, delta.length())
			elif g.lure.heard and not data.has("impact"):
				data.impact = n
				data.point = coord(g.lure.curve[-1])
		data.runs.append(frames)
		if (
			g.shots
			or g.patrol.contacts
			or g.lure.stock != (3 if control else 2)
			or not fingers.is_empty()
		):
			errors.append(["state", g.lure.stock, g.patrol.contacts])
	if maximum < 3. or cursor != tape.size() or data.get("impact") != 232:
		errors.append(["unexpected", maximum, cursor])
	print(
		"REPLAY ",
		tape.size(),
		" drags, ",
		maximum,
		" m maximum difference, problems ",
		errors.slice(0, 5)
	)
	if errors.is_empty():
		var f = FileAccess.open(dest.path_join("map.json"), FileAccess.WRITE)
		f.store_string(JSON.stringify(data))
		f.close()
	await g.finish_recording(0 if errors.is_empty() else 1)
