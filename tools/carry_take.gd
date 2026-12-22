extends "touch_run.gd"
## Walk, sprint, approach the parked truck, disengage and raise the scope.
## Inputs only, from the mission 01 insertion point.
const STILLS = [
	15,
	25,
	33,
	40,
	48,
	54,
	59,
	63,
	69,
	74,
	79,
	85,
	92,
	99,
	105,
	112,
	118,
	120,
	122,
	124,
	131,
	139,
	150,
	155,
	171,
	185,
	196,
	209,
	222,
	233
]


func drive(n):
	if n in [23, 80, 120, 140, 155, 175]:
		release(3)
	match n:
		10:
			touch(0, Vector2(153, 514), true)
		11:
			drag(0, Vector2(31, -77))
		22, 79:
			tap("run")
		53:
			drag(0, Vector2(-31, 0))
		75:
			release(0)
		82:
			touch(0, Vector2(153, 514), true)
		83:
			drag(0, Vector2(-76, 24))
		105:
			release(0)
		107:
			touch(1, Vector2(717, 355), true)
		118:
			release(1)
		119, 139:
			tap("scope")
		154, 174:
			tap("run")
		151:
			touch(0, Vector2(153, 514), true)
		152:
			drag(0, Vector2(-41, -72))
		184:
			release(0)
		192:
			touch(0, Vector2(153, 514), true)
		193:
			drag(0, Vector2(78, 0))
		220:
			release(0)
	if n > 107 and n < 118:
		drag(1, Vector2(-3., (g.pitch + .05) * .24 / .0033))


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not g.touch or g.mission != 0 or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	g.deploy()
	g.change("play")
	g.tips = false
	var baseline = "baseline" in g.args
	var data = FileAccess.open(dest.path_join("motion.csv"), FileAccess.WRITE)
	data.store_line("Image,Temps,X,Z,Course,Obstacle,Visée,Inclinaison,Pas,Cap")
	for n in 240:
		drive(n)
		g._process(1. / 24.)
		var w = Vector2.ZERO if baseline else g.gun.carry.weight
		if (
			not baseline
			and (
				(n in [33, 40, 48, 171] and w.x < .85)
				or (n in [63, 74, 79] and w.y < .88)
				or (n == 99 and w.length() > .01)
				or (n == 131 and (g.ads != 1. or g.gun.visible))
			)
		):
			errors.append([n, w, g.ads])
		data.store_line(
			(
				"%d,%.4f,%.4f,%.4f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f"
				% [
					n,
					g.elapsed,
					g.pos.x,
					g.pos.z,
					w.x,
					w.y,
					g.ads,
					g.gun.rotation.z,
					g.gun.stride,
					g.yaw
				]
			)
		)
		if g.state != "play":
			errors.append([n, g.state])
		if "proof" not in g.args or n in STILLS or n in [0, 7, 44, 45, 60, 61, 125, 142]:
			await RenderingServer.frame_post_draw
		if n in STILLS:
			if root.get_texture().get_image().save_png(dest.path_join("carry-%03d.png" % n)) != OK:
				errors.append(n)
	data.close()
	if not fingers.is_empty() or g.shots != 0:
		errors.append([fingers, g.shots])
	print("CARRY 240 frames ", actions, " inputs, hp ", g.hp, " issues ", errors)
	g.finish_recording(0 if errors.is_empty() else 1)
