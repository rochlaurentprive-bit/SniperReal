extends SceneTree
## Compare the same position and subject before and during the overflight.
## Aim is staged for this diagnostic. The engine resolves every consequence.
var g


func _initialize():
	call_deferred("run")


func point(p):
	return [snappedf(p.x, .01), snappedf(p.z, .01)]


func record(e):
	return [
		point(e.body.position), snappedf(e.body.rotation.y, .001), e.mode if e.alive else -1, e.task
	]


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or g.mission != 0 or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	g.testing = true
	var data = {"runs": [], "boxes": [], "shots": [30, 76]}
	for b in g.world.blocks:
		if b.position.x < 26 and b.end.x > -26 and b.end.z > -18 and b.position.z < 142:
			data.boxes.append([point(b.position), point(b.size)])
	var errors = []
	for shot in data.shots:
		g.deploy()
		g.change("play")
		var ai = g.patrol
		var frames = []
		for n in 288:
			if n == 2:
				g.action("crouch")
			if n == shot:
				g.cam.look_at(g.enemies[1].body.position + Vector3.UP * 1.13)
				g.shoot()
			g.tick(1. / 24.)
			var frame = {
				"team":
				[
					record(g.enemies[0]),
					record(g.enemies[1]),
					record(g.enemies[2]),
					record(g.enemies[9]),
					record(g.enemies[10]),
					record(g.enemies[11])
				],
				"player": point(g.pos),
				"hp": roundi(g.hp),
				"contacts": ai.contacts,
				"reports": ai.reports,
				"status": ai.status,
				"heard": ai.heard
			}
			if shot == 76 and n < 30 and frame != data.runs[0][n]:
				errors.append(["different start", n])
			frames.append(frame)
		data.runs.append(frames)
		if g.downs != 1 or g.shots != 1 or g.enemies[1].alive or g.state != "play":
			errors.append(["state", g.state, g.shots, g.downs])
		if shot == 30 and (ai.contacts == 0 or ai.heard == 0 or g.hp >= 100):
			errors.append("audible")
		if shot == 76 and (ai.contacts > 0 or ai.heard > 0 or ai.reports != 1 or g.hp < 100.):
			errors.append("masked")
		print(
			"COMPARE ", shot, " contacts ", ai.contacts, " reports ", ai.reports, " health ", g.hp
		)
	if errors.is_empty():
		var output = FileAccess.open(dest.path_join("patrol.json"), FileAccess.WRITE)
		output.store_string(JSON.stringify(data))
		output.close()
	print("COMPARE 576 frames errors ", errors)
	await g.finish_recording(0 if errors.is_empty() else 1)
