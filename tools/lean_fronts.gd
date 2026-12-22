extends "check_courier.gd"
## Screen-space proof of the three postures and the side stop. A real house
## supplies each wall. Only the initial placement is injected.
var f = preload("res://check_controls.gd").new()
var folder
var count = 0


func tap(key):
	expect(g.hud.buttons.has(key), ["missing", key])
	if not g.hud.buttons.has(key):
		return
	var p = g.hud.buttons[key].get_center()
	f.finger(g, 9, p, true)
	f.finger(g, 9, p, false)


func take(name):
	for i in 15:
		g._process(1. / 24.)
	await RenderingServer.frame_post_draw
	var target = folder.path_join("front-%d-%s.png" % [g.zone, name])
	expect(root.get_texture().get_image().save_png(target) == OK, "storage")
	count += 1


func run():
	folder = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not g.touch or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	for region in 5:
		start(region * 5)
		g.controls.values[4] = region % 2
		g.controls.values[5] = region % 3
		var side = 1 if region % 2 == 0 else -1
		var inward = "lean_left" if side == 1 else "lean_right"
		var outward = "lean_right" if side == 1 else "lean_left"
		var wall = null
		for block in g.world.blocks:
			if (
				block.size.x == 8.
				and absf(block.get_center().x - side * 15.) < .01
				and absf(block.get_center().z + 16.) < .01
			):
				wall = block
				break
		if wall == null:
			issues.append([region, "house"])
			continue
		place(Vector3(side * 10.64, 0., -14.8))
		var origin = g.pos
		g.yaw = PI + .16 * side
		g.pitch = -.025
		var l = g.controls.lean
		await take("centre")
		expect(l.side == 0, "start")
		tap(inward)
		await take("mur")
		expect(
			l.limited and absf(l.offset.x) < .252 and not wall.grow(.10).has_point(g.cam.position),
			["limit", l.offset]
		)
		var stopped = l.offset.length()
		tap(outward)
		await take("libre")
		expect(not l.limited and absf(l.amount) > .99, "standing")
		tap("crouch")
		await take("bas")
		expect(g.crouch and absf(Vector2(l.offset.x, l.offset.z).length() - .32) < .001, "low")
		expect(origin == g.pos and g.shots == 0 and g.state == "play", "simulation")
		print(
			"FRONT ", region, " left ", g.controls.option(4), " wall ", stopped, " issues ", issues
		)
	print("FRONTS ", count, " captures, ", checks, " checks, issues ", issues)
	await g.finish_recording(0 if issues.is_empty() else 1)
