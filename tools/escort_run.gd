extends "check_recon_pad.gd"
## Automated full mission. No objective writes, warps or modifications to guards.
## Only stick directions, L3, the down button and both triggers are used.
var grid
var path = []
var stage = -1
var fired = -1
const STILLS = [
	10,
	24,
	42,
	48,
	55,
	68,
	87,
	102,
	116,
	126,
	136,
	144,
	159,
	176,
	196,
	214,
	229,
	238,
	240,
	251,
	263,
	280,
	303,
	326,
	347,
	369,
	388,
	410,
	432,
	451,
	468,
	489,
	502,
	519,
	533,
	547,
	561,
	573,
	585,
	593,
	631,
	642,
	670,
	695,
	716,
	735,
	758,
	777
]


func travel():
	var here = Vector2(g.pos.x, g.pos.z)
	var goal = Vector2(g.target().x, g.target().z)
	if stage != g.stage:
		stage = g.stage
		path = Array(grid.get_id_path(g.cell(g.pos), g.cell(g.target())))
		print("OBJECTIVE ", g.goal(), " time ", g.elapsed, " cells ", path.size(), " pos ", g.pos)
	while not path.is_empty() and here.distance_to(Vector2(path[0])) < .44:
		path.pop_front()
	if here.distance_to(goal) < 1.5:
		return Vector2.ZERO
	var delta = (Vector2(path[0]) if not path.is_empty() else goal) - here
	return delta.normalized().rotated(g.yaw)


func drive(n):
	if n == 4:
		pad(JOY_BUTTON_DPAD_DOWN)
	var aim = null
	if g.goal() != "V" and g.shots < 5:
		var nearest = 100.
		for e in g.enemies:
			if e.site != 1 or not e.alive:
				continue
			var center = e.body.position + Vector3.UP * (1.22 - e.body.drop_height())
			var dist = center.distance_to(g.cam.position)
			if dist < nearest and g.clear_path(g.cam.position, center):
				aim = center
				nearest = dist
	var moving = Vector2.ZERO
	if g.goal() != "V" and aim == null:
		moving = travel()
	var target = g.target()
	if g.goal() == "X" and moving.is_zero_approx():
		target = g.courier.body.position + Vector3.UP * 1.1
	elif g.goal() != "V":
		target.y = g.cam.position.y - .6
	if aim != null:
		target = aim
	var dir = target - g.cam.position
	var error = Vector2(
		wrapf(g.yaw - atan2(-dir.x, -dir.z), -PI, PI),
		g.pitch - atan2(dir.y, Vector2(dir.x, dir.z).length())
	)
	var look = (error * 2.4).limit_length(.93)
	if look.length() > .02:
		look = look.normalized() * (.19 + .81 * pow(look.length(), .55))
	var lt = 1. if n > 6 and (g.goal() == "V" or aim != null) else 0.
	var rt = 0.
	if aim != null:
		var gain = (
			2.35
			* tan(deg_to_rad(g.cam.fov) * .5)
			/ tan(deg_to_rad(27.))
			* lerpf(1., g.controls.option(1), g.ads)
		)
		var power = pow(clampf(error.length() * 19. / gain, 0., 1.), 1. / 1.8)
		look = error.normalized() * lerpf(g.controls.option(2), 1., power)
		if (
			g.cool <= 0
			and n > fired + 2
			and g.ads > .98
			and error.length() < .005
			and not g.courier.obstructs(g.cam)
		):
			rt = 1.
			fired = n
		if g.courier.obstructs(g.cam):
			moving = Vector2.RIGHT
	g.walk = g.controls.poll(g, 1. / 24., moving, look, lt, rt, aim != null, true)


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or g.mission != 1:
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.tips = false
	g.controls.select_device(g, false, 3)
	grid = g.navigation_grid(.55)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	var dry = "dry" in g.args
	var dest = OS.get_environment("CAPTURE_DIR")
	if not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	var data = FileAccess.open(dest.path_join("mission.csv"), FileAccess.WRITE)
	data.store_line(
		"Image,Temps,X,Z,AgentX,AgentZ,Distance,Vie,Tirs,Etape,Etat,Repli,Retour,Cinematique"
	)
	var first_win = -1
	for n in 792:
		if g.state == "play":
			drive(n)
		g._process(1. / 24.)
		var c = g.courier
		data.store_csv_line(
			PackedStringArray(
				[
					n,
					g.elapsed,
					g.pos.x,
					g.pos.z,
					c.body.position.x,
					c.body.position.z,
					c.distance,
					g.hp,
					g.shots,
					g.stage,
					g.state,
					g.hold_time,
					int(c.solved),
					int(g.ending.active)
				]
			)
		)
		if n % 48 == 0:
			print(
				"N ",
				n,
				" pos ",
				g.pos,
				" agent ",
				c.body.position,
				" hp ",
				g.hp,
				" X ",
				g.hold_time
			)
		if g.state == "win" and first_win < 0:
			first_win = n
			print("END ", n, " ", g.state, " rescued ", c.solved, " hp ", g.hp, " shots ", g.shots)
		if not dry:
			await RenderingServer.frame_post_draw
			if (
				n in STILLS
				and (
					root.get_texture().get_image().save_png(dest.path_join("route-%03d.png" % n))
					!= OK
				)
			):
				issues.append(n)
	data.close()
	if (
		not g.courier.solved
		or g.state != "win"
		or first_win != 586
		or g.shots != 3
		or g.hp != 100
		or g.ending.active
		or not g.record.support(0)
	):
		issues.append(["failed", first_win, g.state, g.hp, g.shots])
	print("COMPLETE ", g.elapsed, " seconds, issues ", issues)
	await g.finish_recording(0 if issues.is_empty() else 1)
