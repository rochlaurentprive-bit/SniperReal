extends SceneTree
## Reproducible 24 fps capture of missions 9, 11 and 16. Inject only touch events once
## deployed. Target tracking belongs to this test driver, never to gameplay.
var g
var fingers = {}
var errors = []
var actions = 0


func _initialize():
	call_deferred("run")


func touch(index, point, down):
	var e = InputEventScreenTouch.new()
	e.index = index
	e.position = point
	e.pressed = down
	if down:
		fingers[index] = point
	else:
		fingers.erase(index)
	g._input(e)
	actions += 1


func release(index):
	if fingers.has(index):
		touch(index, fingers[index], false)


func drag(index, amount):
	var e = InputEventScreenDrag.new()
	e.index = index
	e.relative = amount
	fingers[index] += amount
	e.position = fingers[index]
	g._input(e)
	actions += 1


func tap(key):
	if not g.hud.buttons.has(key):
		errors.append(["missing", key])
		return
	touch(3, g.hud.buttons[key].get_center(), true)


func drive(frame):
	if frame % 2 == 1:
		release(3)
	match frame:
		0:
			tap("accept")
		5:
			touch(0, Vector2(158, 509), true)
		8:
			touch(1, Vector2(716, 361), true)
		48:
			release(0)
		50:
			tap("crouch")
		64:
			tap("scope")
		76:
			tap("hold")
		88:
			tap("zoom")
		142:
			tap("fire")
		157:
			release(1)
		160:
			tap("scope")
		171:
			touch(0, Vector2(160, 517), true)
		178:
			tap("reload")
		209:
			release(0)
	if frame >= 6 and frame < 12:
		drag(0, Vector2(0, -13))
	if frame >= 172 and frame < 178:
		drag(0, Vector2(11, -5))
	if frame >= 9 and frame < 31:
		drag(1, Vector2(2.15 * cos(frame * .18), .38 * sin(frame * .15)))
	if frame >= 31 and frame < 142:
		var delta = g.target() - g.cam.position
		var dx = wrapf(g.yaw - atan2(-delta.x, -delta.z), -PI, PI)
		var dy = g.pitch - atan2(delta.y, Vector2(delta.x, delta.z).length())
		var gain = (
			.0033 * tan(deg_to_rad(g.cam.fov) * .5) / tan(deg_to_rad(27.)) * lerpf(1., .85, g.ads)
		)
		drag(1, (Vector2(dx, dy) * .29 / gain).limit_length(17.))


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or g.mission not in [8, 10, 15] or not g.touch:
		push_error("Use -- exercise N touch with N = 8, 10 or 15")
		quit(2)
		return
	g.deploy()
	var opening = 132 if g.mission == 8 else 48
	if "cinema" in g.args:
		opening = 190
	for n in opening + 216:
		var frame = n - opening
		drive(frame)
		g._process(1. / 24.)
		if n % 24 == 0:
			print(
				"GESTURES ",
				n,
				" ",
				g.state,
				" stage ",
				g.stage,
				" ads ",
				g.ads,
				" zoom ",
				g.zoom,
				" shots ",
				g.shots,
				" downs ",
				g.downs,
				" mag ",
				g.mag,
				" hp ",
				g.hp
			)
		await RenderingServer.frame_post_draw
	if (
		g.stage != 1
		or g.shots != 1
		or g.downs != (0 if g.mission == 15 else 1)
		or (g.mission == 15 and g.radios[0].visible)
		or g.mag != 5
		or g.reserve != 29
		or g.zoom != 10
		or not fingers.is_empty()
	):
		errors.append(["result", g.stage, g.shots, g.downs, g.mag, g.reserve, g.zoom])
	print("TOUCH RUN ", actions, " events ", errors)
	if errors.is_empty():
		g.finish_recording()
	else:
		quit(1)
