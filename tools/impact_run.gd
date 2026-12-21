extends SceneTree


## Staged first-person capture. Camera direction and input are scripted here only.
func _initialize():
	call_deferred("run")


func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.tips = false
	g.deploy()
	g.change("play")
	g.crouch = true
	var w = g.world
	var x = 5 if g.zone % 2 == 1 else -5
	var base = w.floor_at(Vector3(x, 0, 17))
	g.pos = w.floor_at(base + Vector3(-.84, 0, 3.8))
	var wood = base + Vector3(-.09, .49, .683)
	var band = base + Vector3(.45, .44, .695)
	var soil = w.floor_at(base + Vector3(-1.32, 0, -.64))
	var horizon = w.floor_at(Vector3(0, 0, -9)) + Vector3.UP * 2.35
	var kinds = []
	for n in 180:
		var target = horizon.lerp(wood, smoothstep(3., 35., n))
		target = target.lerp(band, smoothstep(48., 71., n))
		target = target.lerp(soil, smoothstep(88., 114., n))
		target = target.lerp(horizon, smoothstep(131., 178., n))
		g.walk = Vector2(0, -.8) if n < 23 else Vector2.ZERO
		var delta = target - (g.pos + Vector3.UP * 1.07)
		g.yaw = atan2(-delta.x, -delta.z)
		g.pitch = atan2(delta.y, Vector2(delta.x, delta.z).length())
		if n in [37, 75, 118]:
			var hit = w.impacts.trace(w, g.cam.position, -g.cam.global_basis.z)
			kinds.append(hit.get("kind", -1))
			g.action("fire")
			print("IMPACT ", n, " ", hit, " shots ", g.shots, " hp ", g.hp)
		if n == 147:
			g.action("reload")
		g._process(1. / 24.)
		if DisplayServer.get_name() == "headless":
			await process_frame
		else:
			await RenderingServer.frame_post_draw
	print("MATERIALS ", kinds, " state ", g.state, " marks ", w.impacts.marks.size())
	if kinds != [0, 1, 4 if g.zone == 3 else 3] or g.shots != 3 or w.impacts.marks.size() != 3:
		quit(1)
		return
	await g.finish_recording()
