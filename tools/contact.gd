extends SceneTree


## Short regression scene for the body, the rifle and patrol state transitions.
## Only the initial viewpoint is staged. Perception and combat run normally.
func _initialize():
	call_deferred("run")


func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or g.mission != 8:
		push_error("Run with -- exercise 8")
		quit(2)
		return
	g.tips = false
	g.deploy()
	g.change("play")
	var guard = g.enemies[3 * g.site()]
	g.pos = g.world.floor_at(guard.start + Vector3(.75, 0, 15))
	var look = guard.start + Vector3.UP * 1.32 - g.pos - Vector3.UP * 1.65
	g.yaw = atan2(-look.x, -look.z)
	g.pitch = atan2(look.y, Vector2(look.x, look.z).length())
	var seen = false
	var raised = false
	var flash = false
	for n in 132:
		if n in [7, 106]:
			g.action("scope")
		if n in [39, 88]:
			g.action("zoom")
		if n > 110:
			g.walk = Vector2.RIGHT
		g._process(1. / 24.)
		seen = seen or guard.mode == g.patrol.CURIOUS
		raised = raised or (guard.mode == g.patrol.CONTACT and guard.body.raised == 1.)
		if guard.body.flash.visible:
			print("FLASH ", n, " health ", g.hp)
			flash = true
		await RenderingServer.frame_post_draw
	print("CONTACT ", seen, " ", raised, " ", flash, " health ", g.hp, " shots ", g.shots)
	if seen and raised and flash and g.hp < 100. and g.shots == 0:
		g.finish_recording()
	else:
		quit(1)
