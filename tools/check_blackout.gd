extends SceneTree
## Pixel regression using the actual Compatibility renderer. Do not run headless.
## A near window, an adjacent window and both quality levels share one camera.
var errors = []
var dest
var g
var view
var building


func _initialize():
	call_deferred("run")


func sample(point):
	var center = Vector2i(g.cam.unproject_position(point))
	var value = 0.
	for x in range(-3, 4):
		for y in range(-3, 4):
			value += view.get_pixel(center.x + x, center.y + y).get_luminance()
	return value / 49.


func measure(point, name, eco):
	g.world.architecture.economy = eco
	g.model.actors.detail(g.cam)
	await RenderingServer.frame_post_draw
	view = root.get_texture().get_image()
	var quality = "eco" if eco else "full"
	if (building.node.mesh == building.shape.far) != eco:
		errors.append("detail " + quality)
	if view.save_png(dest.path_join(quality + "-" + name + ".png")) != OK:
		errors.append("save")
	var values = Vector2(sample(point), sample(point + Vector3.RIGHT * 2.52))
	print("PIXELS ", quality, " ", name, " ", values)
	return values


func run():
	dest = OS.get_environment("CAPTURE_DIR")
	if not DirAccess.dir_exists_absolute(dest) or not "exercise" in OS.get_cmdline_user_args():
		quit(2)
		return
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if g.mission != 15:
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.hud.hide()
	g.gun.hide()
	if g.flakes:
		g.flakes.hide()
	var base = preload("streets.gd").anchor(g.world, 3)
	var point = base + Vector3(-2.75, 4.85, 3.562)
	g.cam.position = base + Vector3(-1.24, 4.6, 27.)
	g.cam.look_at(base + Vector3(-1.24, 4.6, 3.562))
	g.cam.fov = 53.
	var hit = g.world.impacts.trace(g.world, point + Vector3.BACK, Vector3.FORWARD, 1.25)
	if not hit.has("house"):
		quit(1)
		return
	building = hit.house
	await RenderingServer.frame_post_draw
	for eco in [false, true]:
		var on = await measure(point, "on", eco)
		g.world.architecture.blackout(g.world, hit)
		var off = await measure(point, "off", eco)
		var other = await measure(point, "switch", not eco)
		var back = await measure(point, "back", eco)
		g.world.architecture.reset(g.world)
		var restored = await measure(point, "reset", eco)
		if (
			on.x - off.x < .12
			or absf(on.y - off.y) > .02
			or off.distance_to(back) > .025
			or restored.distance_to(on) > .025
			or other.x > .4
		):
			errors.append(["light", eco, on, off, back, restored, other])
	print("BLACKOUT failures ", errors)
	if errors.is_empty():
		await g.finish_recording()
	else:
		quit(1)
