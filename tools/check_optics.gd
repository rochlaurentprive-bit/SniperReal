extends SceneTree
## Check continuity at cartridge handover and the last visible ocular pose.
## The projected radius is in viewport heights at 54 degrees vertical FOV.
var errors = []
var transfers = 0
var peak_mm = 0.
var checks = 0


func _initialize():
	call_deferred("run")


func check(ok, reason):
	checks += 1
	if not ok and errors.size() < 10:
		errors.append(reason)


func feed(gun, count):
	var total = gun.READY + count * gun.FEED + gun.SHUT
	for i in count:
		var t = gun.READY + i * gun.FEED + gun.SEAT
		gun.ammo = 5 - count + i
		gun.pose(t, 0., 0., 0., t - .00001, total - t + .00001, total)
		check(gun.round_in.visible, "missing incoming cartridge")
		var before = gun.round_in.transform
		var wrist = gun.glove.transform
		check(gun.chamber.visible == (gun.ammo > 0), "empty magazine")
		if gun.chamber.visible:
			check(before.origin.y - gun.chamber.position.y > .011, "previous round")
		gun.ammo += 1
		gun.pose(t, 0., 0., 0., t + .00001, total - t - .00001, total)
		check(gun.chamber.visible and not gun.round_in.visible, "handover")
		var gap = before.origin.distance_to(gun.chamber.position) * 1000.
		peak_mm = maxf(peak_mm, gap)
		check(gap < .1 and before.basis.is_equal_approx(gun.chamber.basis), ["jump", gap])
		check(wrist.origin.distance_to(gun.glove.position) < .0001, "wrist")
		var depressed = gun.position.y
		gun.pose(t, 0., 0., 0., t + .2, total - t - .2, total)
		check(gun.position.y > depressed + .006, "stock")
		check(gun.chamber.position.is_equal_approx(gun.REST), "follower")
		transfers += 1


func align_sight(g, rate):
	g.ads = 0.
	g.cam.fov = 54.
	g.elapsed = 1.
	g.scope = true
	g.turn_delta = Vector2(.05, -.06)
	var gun = g.gun
	for i in ceili(rate * .6):
		g.present_weapon(1. / rate, 2.)
		check(gun.visible == (g.ads < .74), "mask")
		if gun.visible:
			check(g.cam.fov == 54., "premature zoom")
	check(absf(g.cam.fov - 54. / g.zoom) < .02, ["zoom", rate])
	g.scope = false
	for i in ceili(rate * .3):
		g.present_weapon(1. / rate, 0.)
	check(gun.visible and g.ads == 0. and g.cam.fov == 54., "return")
	gun.pose(1., .8, smoothstep(0., 1., .73999), .9, 0., 0., 0.)
	var glass = gun.transform * Vector3(0., .082, .062)
	check(Vector2(glass.x, glass.y).length() < .00001, "off axis")
	var radius = .028 / (-2. * glass.z * tan(deg_to_rad(27.)))
	check(absf(radius - .315) < .001, ["aperture", radius])


func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for zone in 5:
		g.change("menu")
		g.mission = 5 * zone
		g.setup()
		g.deploy()
		g.change("play")
		for eco in [true, false]:
			g.economy = eco
			g.quality()
			g.gun.reset()
			for count in range(1, 6):
				feed(g.gun, count)
			for power in [6, 10]:
				g.zoom = power
				for rate in [10, 24, 30, 60, 90, 120]:
					align_sight(g, rate)
	print("OPTICS ", checks, " transfers ", transfers, " max mm ", peak_mm, " errors ", errors)
	if errors.is_empty():
		await g.finish_recording()
	else:
		quit(1)
