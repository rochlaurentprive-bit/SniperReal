extends "touch_run.gd"
## Both takes start at the same roadside position. After deployment all changes
## to player movement, posture and field of view pass through input handlers.
const DT = 1. / 24.
const SNAP = [
	0,
	12,
	22,
	34,
	42,
	54,
	65,
	73,
	85,
	91,
	96,
	101,
	110,
	115,
	119,
	124,
	129,
	131,
	135,
	141,
	149,
	163,
	172,
	175,
	181,
	189,
	196,
	203,
	208,
	210,
	212,
	216,
	220,
	228
]
var buttons = preload("res://check_controls.gd").new()


func run():
	var folder = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var quick = "proof" in g.args
	var dry = DisplayServer.get_name() == "headless"
	var pad_mode = "pad" in g.args
	g.economy = "eco" in g.args
	g.quality()
	g.deploy()
	g.change("play")
	g.tips = false
	g.controls.select_device(g, not pad_mode, 3)
	if dry and not pad_mode:
		# Displayless runs have no Control draw pass. Rendered runs use actual hitboxes.
		g.hud.buttons["crouch"] = Rect2(865, 510, 78, 78)
		g.hud.buttons["scope"] = Rect2(983, 465, 92, 92)
	# The same driver also runs on the 0.40.0 Android pack for comparison.
	var r = g.world.get("reeds")
	var bed = r.beds[0] if r else g.world.floor_at(Vector3(-5, 0, 30))
	g.pos = g.world.floor_at(bed + Vector3.BACK * 5.8)
	g.yaw = 0.
	g.pitch = -.165
	var trace = FileAccess.open(folder.path_join("abri.csv"), FileAccess.WRITE)
	(
		trace
		. store_line(
			"Image,X,Z,Accroupi,Herbes,Repos,Dissimulé,En vue,État,Détection,Contacts,Tirs,Vie,Angle,Étape"
		)
	)
	print("BEDS ", r.beds.slice(0, 4) if r else [])
	for n in 240:
		var target = g.enemies[0].body.position + Vector3.UP * 1.34
		var diff = target - g.cam.position
		var blend = smoothstep(58., 127., n)
		var goal = Vector2(atan2(-diff.x, -diff.z), atan2(diff.y, Vector2(diff.x, diff.z).length()))
		var aim = Vector2(0., -.165).lerp(goal, blend)
		var error = Vector2(g.yaw, g.pitch) - aim
		var optical = (
			tan(deg_to_rad(g.cam.fov) * .5)
			/ tan(deg_to_rad(27.))
			* lerpf(1., g.controls.option(1), g.ads)
		)
		if pad_mode:
			if n == 2:
				buttons.button(g, 3, JOY_BUTTON_B)
			var strength = minf(1., .36 * error.length() / (DT * 2.35 * optical))
			var stick = (
				error.normalized() * lerpf(g.controls.option(2), 1., pow(strength, 1. / 1.8))
			)
			var move = Vector2.UP if n >= 4 and n < 95 else Vector2.ZERO
			g.walk = g.controls.poll(
				g,
				DT,
				move,
				stick,
				float(n >= 134 and n < 222),
				float(n == 208),
				n >= 142 and n < 215,
				false
			)
		else:
			if n in [3, 135, 180, 223]:
				release(3)
			if n == 2 or n == 179:
				tap("crouch")
			if n == 4:
				touch(0, Vector2(151, 508), true)
			if n == 5:
				drag(0, Vector2(0, -93))
			if n == 83:
				release(0)
			if n == 56:
				touch(1, Vector2(677, 368), true)
			if n > 56 and n < 221:
				drag(1, (error * .36 / (.0033 * optical)).limit_length(23.))
			if n == 221:
				release(1)
			if n in [134, 222]:
				tap("scope")
		g._process(DT)
		trace.store_csv_line(
			[
				str(n),
				str(g.pos.x),
				str(g.pos.z),
				str(int(g.crouch)),
				str(int(r.inside)) if r else "",
				str(r.rest) if r else "",
				str(int(r.concealed and not r.seen)) if r else "",
				str(int(r.seen)) if r else "",
				str(g.patrol.status),
				str(g.patrol.level),
				str(g.patrol.contacts),
				str(g.shots),
				str(g.hp),
				str(g.cam.fov),
				str(g.stage)
			]
		)
		if not dry and (not quick or n in SNAP):
			await RenderingServer.frame_post_draw
			if (
				n in SNAP
				and (
					root.get_texture().get_image().save_png(folder.path_join("abri-%03d.png" % n))
					!= OK
				)
			):
				errors.append("write")
	trace.close()
	if not fingers.is_empty() or g.state != "play" or g.scope:
		errors.append("end")
	print("TAKE ", g.shots, " stage ", g.stage, " contacts ", g.patrol.contacts, " errors ", errors)
	await g.finish_recording(0 if errors.is_empty() else 1)
