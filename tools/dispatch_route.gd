extends "dispatch_take.gd"
## Continue the first ten seconds through extraction and the next briefing.
## Only heading, movement, triggers and controller buttons are supplied.
const LENGTH = 864
var won = -1
var ready = -1
var fired = -1
var path = []


func walk_out():
	var here = Vector2(g.pos.x, g.pos.z)
	if path.is_empty():
		var grid = g.navigation_grid(.55)
		grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		path = Array(grid.get_id_path(g.cell(g.pos), g.cell(g.target())))
		print("PATH ", path.size(), " cells, target ", g.target())
	while path.size() > 1 and here.distance_to(Vector2(path.front())) < .65:
		path.pop_front()
	if path.is_empty():
		errors.append("route")
		return Vector2.ZERO
	return (Vector2(path.front()) - here).normalized().rotated(g.yaw)


func guide(n):
	if g.state == "win":
		if won < 0:
			won = n
			print("VICTORY ", n, " at ", g.pos, " sent ", g.dispatch.earned)
		if not g.ending.active:
			if ready < 0:
				ready = n
			if n == ready + 61:
				buttons.button(g, 3, JOY_BUTTON_RIGHT_STICK)
				print("R3 ", n, " ", g.state, " ", g.mission, " ", g.spawn)
		return
	if g.state != "play" or g.mission != 0:
		return
	var aim = g.target()
	var shooting = g.goal() == "S"
	var move = Vector2.ZERO
	if not shooting and n > fired + 18:
		if g.crouch:
			buttons.button(g, 3, JOY_BUTTON_B)
		move = walk_out()
		aim.y = g.cam.position.y - .85
	elif not shooting:
		aim = g.enemies[0].body.position + Vector3.UP * 1.28
	var diff = aim - g.cam.position
	var error = Vector2(
		wrapf(g.yaw - atan2(-diff.x, -diff.z), -PI, PI),
		g.pitch - atan2(diff.y, Vector2(diff.x, diff.z).length())
	)
	var gain = (
		2.35
		* tan(deg_to_rad(g.cam.fov) * .5)
		/ tan(deg_to_rad(27.))
		* lerpf(1., g.controls.option(1), g.ads)
	)
	var power = pow(clampf(error.length() * (17. if shooting else 4.5) / gain, 0., 1.), 1. / 1.8)
	var stick = error.normalized() * lerpf(g.controls.option(2), 1., power)
	var trigger = 0.
	if (
		shooting
		and g.cool <= 0.
		and n >= 278
		and g.ads > .98
		and error.length() < .004
		and n > fired + 2
	):
		trigger = 1.
		fired = n
		print("SHOT ", n, " at ", g.target(), " clear ", g.clear_path(g.cam.position, g.target()))
	g.walk = g.controls.poll(
		g, DT, move, stick, 1. if shooting or n < fired + 10 else 0., trigger, shooting, true
	)


func continue_route(folder, dry):
	var log = FileAccess.open(folder.path_join("route.csv"), FileAccess.WRITE)
	log.store_line("Image,Mission,Mode,X,Z,Tirs,Messages,Passage,Vie")
	for n in range(240, LENGTH):
		guide(n)
		g._process(DT)
		log.store_csv_line(
			[
				str(n),
				str(g.mission + 1),
				g.state,
				str(g.pos.x),
				str(g.pos.z),
				str(g.shots),
				str(g.record.letters.size()),
				str(g.dispatch.selected + 1),
				str(g.hp)
			]
		)
		if not dry:
			await RenderingServer.frame_post_draw
			if n % 16 == 0 or n in [276, 278, 281, 289]:
				if (
					root.get_texture().get_image().save_png(folder.path_join("vol-%03d.png" % n))
					!= OK
				):
					errors.append(n)
	log.close()
	if (
		g.state != "play"
		or g.mission != 1
		or g.dispatch.selected != 1
		or g.spawn != g.dispatch.flank
		or g.record.letters != [0]
		or g.cleared != [0]
		or g.pos != g.spawn
	):
		errors.append([g.state, g.mission, g.pos, g.shots, g.record.letters, g.dispatch.selected])
	print("ROUTE ", won, " ", ready, " ", fired, " issues ", errors)
