extends SceneTree
## A controlled camera sweep for all 25 optional exposures. For the touch-only run from spawn, see photo_take.gd.
var g
var dest
var errors = []
var checks = 0


func _initialize():
	call_deferred("run")


func expect(valid, reason):
	checks += 1
	if not valid:
		errors.append([g.mission + 1, reason])


func pad(button):
	var event = InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = true
	g._input(event)


func subject(kind, site):
	var e = g.enemies[3 * site + 1]
	match kind:
		"A":
			g.delivery.show()
			g.delivery.advance(g, 2.)
			return g.delivery.load_box.global_position + Vector3.UP * .6
		"H":
			return g.receiver.position + Vector3.UP * 1.25
		"R":
			return g.radios[site].position + Vector3.UP * 1.21
		"B":
			return g.bags[site].position + Vector3.UP * .34
		"S":
			e = g.enemies[3 * site]
		"D":
			g.patrol.divert(g, e.body.position + Vector3.RIGHT * 2.8, 15.)
			expect(e.task == g.patrol.CHECK, "diversion")
		"P":
			for n in 10:
				g.patrol.step(g, .05, 0.)
			expect(e.body.pace > .5 and e.mode == g.patrol.ROUTINE, "routine")
	return e.body.position + Vector3.UP * 1.24


func position_camera(target, kind):
	var radius = {"A": 49., "H": 14., "B": 9., "R": 13.}.get(kind, 24.)
	var sign_ = -1 if kind == "H" else 1
	for turn in [.4, -.4, 1., -1., 1.5, -1.5, 2., -2., 2.5, -2.5, 3., 0.]:
		var angle = sign_ * turn
		var point = (
			g.world.floor_at(target + Vector3.BACK.rotated(Vector3.UP, angle) * radius)
			+ Vector3.UP * 1.65
		)
		if g.album.visible_from(g, point, target):
			g.cam.position = point
			g.cam.look_at(target)
			return
	expect(false, "no vantage")


func ineligible(kind, site):
	match kind:
		"S":
			g.patrol.contacts = 1
			expect(not g.album.assess(g), "identified")
			g.patrol.contacts = 0
		"A":
			g.delivery.landed = true
			expect(not g.album.assess(g), "landed")
			g.delivery.landed = false
		"R", "B":
			var prop = g.radios[site] if kind == "R" else g.bags[site]
			prop.hide()
			expect(not g.album.assess(g), "missing")
			prop.show()
		"D", "P":
			var e = g.enemies[3 * site + 1]
			var task = e.task
			var pace = e.body.pace
			e.task = g.patrol.NONE
			e.body.pace = 0.
			expect(not g.album.assess(g), "rest")
			e.task = task
			e.body.pace = pace


func run():
	dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	pad(JOY_BUTTON_BACK)
	pad(JOY_BUTTON_B)
	var roll = g.album
	roll.prefix = dest.path_join("test-")
	roll.durable = true
	for i in 25:
		g.change("menu")
		g.mission = i
		g.setup()
		g.deploy()
		g.change("play")
		var kind = roll.FRAMES[i][0]
		var site = g.site()
		var p = subject(kind, site)
		g.scope = true
		g.ads = 1.
		g.cam.fov = 9.
		g.world.focus(1.)
		g.gun.hide()
		position_camera(p, kind)
		g.model.actors.detail(g.cam)
		expect(roll.assess(g), "target " + roll.hint)
		g.patrol.status = g.patrol.CONTACT
		expect(not roll.assess(g), "contact")
		g.patrol.status = g.patrol.ROUTINE
		g.cam.rotate_y(PI)
		expect(not roll.assess(g), "behind")
		g.cam.look_at(p)
		var block = AABB(g.cam.position.lerp(p, .5) - Vector3.ONE, Vector3.ONE * 2)
		g.world.blocks.append(block)
		expect(not roll.assess(g), "blocked")
		g.world.blocks.pop_back()
		var blocker = g.enemies[site * 3 + 2].body
		var position = blocker.position
		blocker.position = g.cam.position.lerp(p, .5) - Vector3.UP * 1.2
		expect(not roll.visible_from(g, g.cam.position, p), "foreground guard")
		blocker.position = position
		ineligible(kind, site)
		g.ads = .4
		pad(JOY_BUTTON_A)
		expect(roll.pending, "pad")
		roll.tick(g, .05)
		expect(not roll.exposing and not roll.pending, "unscoped")
		g.ads = 1.
		pad(JOY_BUTTON_A)
		roll.tick(g, .05)
		g.hud.queue_redraw()
		await RenderingServer.frame_post_draw
		expect(roll.prints.has(i) and not roll.failed, "capture")
		expect(g.shots == 0 and g.mag == 5, "no shot")
		roll.pending = true
		roll.tick(g, .05)
		expect(not roll.exposing, "duplicate")
		print("FRAME ", i + 1, " ", kind, " prints ", roll.prints.size(), " errors ", errors)
		if i % 5 == 4:
			g.change("pause")
			pad(JOY_BUTTON_BACK)
			expect(roll.page == i, "open")
			pad(JOY_BUTTON_DPAD_RIGHT)
			expect(roll.page == (i + 1) % 25, "next")
			pad(JOY_BUTTON_DPAD_UP)
			expect(roll.page == posmod(i - 4, 25), "front")
			pad(JOY_BUTTON_DPAD_DOWN)
			pad(JOY_BUTTON_DPAD_LEFT)
			expect(roll.page == i, "return")
			g.hud.queue_redraw()
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(dest.path_join("album-%02d.png" % (i + 1)))
			pad(JOY_BUTTON_B)
			expect(roll.page == -1 and g.state == "pause" and g.mission == i, "close")
	var loaded = load("res://archive.gd").new()
	loaded.prefix = roll.prefix
	loaded.load_roll()
	expect(
		loaded.prints.size() == 25 and g.cleared.is_empty() and g.record.awards.is_empty(),
		"persistence"
	)
	for key in loaded.prints:
		expect(loaded.prints[key].get_size() == Vector2(480, 360), "size")
	print("ALBUM ", checks, " checks ", loaded.prints.size(), " prints, errors ", errors)
	await g.finish_recording(0 if errors.is_empty() else 1)
