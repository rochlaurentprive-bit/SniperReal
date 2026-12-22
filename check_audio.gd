extends RefCounted
## Exercise the same mixer in the source project and the exported main pack.


static func run(g):
	var errors = []
	var a = g.audio
	for i in 4:
		var stem = a.score.get_sync_stream(i)
		if not stem.loop or absf(stem.get_length() - 48.) > .001:
			errors.append(["stem", i, stem.get_length()])
	var original_status = g.patrol.status
	var original_level = g.patrol.level
	var original_ads = g.ads
	g.ads = 0.
	for hz in [24, 30, 60, 90]:
		for mode in [g.Patrol.ROUTINE, g.Patrol.CURIOUS, g.Patrol.CONTACT, g.Patrol.SEARCH]:
			g.patrol.status = mode
			g.patrol.level = .8
			var expected = a.targets(g)
			for i in hz * 3:
				a.update(g, 1. / hz)
			for i in 4:
				if absf(a.score.get_sync_stream_volume(i) - expected[i]) > .5:
					errors.append(["convergence", hz, mode, i])
		var before = a.score.get_sync_stream_volume(1)
		a.shot_dip = 1.
		a.update(g, 1. / hz)
		if before - a.score.get_sync_stream_volume(1) < 6.8:
			errors.append(["headroom", hz])
		var previous = a.levels.duplicate()
		g.change("pause")
		a.update(g, 1.)
		if a.levels != previous:
			errors.append(["pause", hz])
		g.change("play")
	g.patrol.status = original_status
	g.patrol.level = original_level
	g.ads = original_ads
	a.shot_dip = 0.
	print("SCORE 4 stems, 4 rates, 4 patrol states, errors ", errors)
	return errors


static func region(g):
	var errors = []
	var a = g.audio
	a.place(g)
	var solo = a.score.get_sync_stream(3)
	if (
		not solo.loop
		or absf(solo.get_length() - 48.) > .001
		or solo != load("res://sound/" + a.THEMES[g.zone] + ".ogg")
	):
		errors.append(["regional score", g.zone])
	for i in 2:
		var voice = a.voices[i]
		if (
			voice.get_meta("clip") != a.AMBIENCE[g.zone][i]
			or not voice.stream.loop
			or absf(voice.stream.get_length() - 12.) > .001
		):
			errors.append(["ambience", g.zone, i])
		for anchor in a.anchors[i]:
			if (
				g.cam.position.distance_to(voice.position)
				> g.cam.position.distance_to(anchor) + .001
			):
				errors.append(["anchor", g.zone, i])
	print("AMBIENCE ", g.zone, " ", a.AMBIENCE[g.zone], " errors ", errors)
	return errors
