extends RefCounted
## Drive the actual gameplay clocks at fixed and handset-like frame intervals.
## Run from the campaign suite, so packed builds exercise the same code.


static func run(g):
	var errors = []
	var cases = 0
	g.change("play")
	g.cam.position = g.pos + Vector3.UP * 1.65
	g.cam.look_at(g.cam.position + Vector3(1, 1, 0))
	for dt in [1. / 60., 1. / 30., 1. / 24., .1]:
		for initial in 6:
			for stock in [0, 1, 3, 30]:
				g.mag = initial
				g.reserve = stock
				g.action("reload")
				var count = mini(5 - initial, stock)
				var expected = (
					0. if count == 0 else g.Rifle.READY + g.Rifle.FEED * count + g.Rifle.SHUT
				)
				if not is_equal_approx(g.reload_time, expected):
					errors.append(["duration", initial, stock])
				var steps = 0
				var shown = 0
				var was_visible = false
				while g.reload_time > 0. and steps < 400:
					var prev = g.mag
					g.advance_weapon(dt)
					g.present_weapon(dt, 0.)
					steps += 1
					if g.gun.round_in.visible and not was_visible:
						shown += 1
					was_visible = g.gun.round_in.visible
					if (
						g.mag + g.reserve != initial + stock
						or g.mag - prev not in [0, 1]
						or g.gun.spent.visible
					):
						errors.append(["accounting", dt, initial, stock, steps])
						break
					if g.reload_time > 0.:
						g.action("fire")
						g.action("scope")
						g.reload_gun()  # Automatic requests stay idempotent.
						if g.scope or g.cool > 0.:
							errors.append(["interlock", steps])
							break
				if (
					g.mag != initial + count
					or shown != count
					or g.reload_time > 0.
					or g.gun.round_in.visible
				):
					errors.append(["feed", dt, initial, stock, shown, g.mag])
				cases += 1
		g.mag = 5
		g.reserve = 30
		g.action("fire")
		g.action("fire")
		g.action("reload")
		if g.mag != 4 or not g.reload_pending or g.reload_time > 0.:
			errors.append("cycle lock")
		var ejections = 0
		var seen = false
		var pulled = false
		for i in ceili(3.5 / dt):
			g.advance_weapon(dt)
			g.present_weapon(dt, 0.)
			if g.gun.spent.visible and not seen:
				ejections += 1
			seen = g.gun.spent.visible
			if g.gun.action.position.z > .055 and g.cool > 0.:
				pulled = true
				var grip = g.gun.action.transform * g.Rifle.LEVER
				if not grip.is_equal_approx(g.gun.glove.position):
					errors.append("hand")
		if (
			ejections != 1
			or not pulled
			or g.mag != 5
			or g.reserve != 29
			or g.reload_pending
			or g.gun.spent.visible
		):
			errors.append(["cycle", dt, ejections])
		g.action("scope")
		for i in ceili(.65 / dt):
			g.present_weapon(dt, 0.)
		if g.gun.visible or abs(g.cam.fov - 54. / g.zoom) > .02:
			errors.append(["aim", dt])
		g.action("scope")
		for i in ceili(.35 / dt):
			g.present_weapon(dt, 0.)
		if not g.gun.visible or g.cam.fov != 54. or g.ads > 0.:
			errors.append(["lower", dt])
	g.mag = 1
	g.action("reload")
	for i in 13:
		g.advance_weapon(.1)
	g.change("pause")
	g.change("play")
	if g.mag != 2 or g.reload_time <= 0.:
		errors.append("resume")
	g.action("restart")
	if (
		g.mag != 5
		or g.reserve != 30
		or g.reload_time > 0.
		or g.reload_pending
		or g.gun.spent.visible
		or g.gun.round_in.visible
	):
		errors.append("reset")
	print("WEAPON reload cases ", cases, " errors ", errors)
	return errors
