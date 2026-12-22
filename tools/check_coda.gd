extends "check_courier.gd"
## Check the actual two emitters and the musical handover, without waiting
## for the host audio device. The rendered PCM check lives in departures.py.
var passes = 0
var rescues = 0
var ordinary = 0


func inspect_flight(rate):
	var b = g.barrage
	var crossings = [-1., -1.]
	for n in range(1, 5 * rate):
		g.elapsed = float(n) / rate
		b.step(g, 1. / rate)
		if not b.root:
			continue
		for i in 2:
			var motor = b.engine if i == 0 else b.wing_engine
			expect(motor.position.is_equal_approx(b.aircraft[i].global_position), "position")
			expect(motor.get_meta("clip") == ("passage" if i == 0 else "ailier"), "voice")
			expect(motor.pitch_scale >= .86 and motor.pitch_scale < 1.18, "pitch")
			if motor.pitch_scale < 1. and crossings[i] < 0.:
				crossings[i] = g.elapsed
		if n == rate:
			g.change("pause")
			for motor in [b.engine, b.wing_engine]:
				expect(motor.stream_paused or motor.has_meta("pending"), "paused")
			g.change("play")
			for motor in [b.engine, b.wing_engine]:
				expect(not motor.stream_paused and not motor.has_meta("pending"), "resumed")
	expect(crossings[0] > 0. and crossings[1] > crossings[0] + .35, ["crossing", crossings])
	passes += 1


func inspect_cue(rate, rescue):
	var end = g.ending
	expect(end.active and end.motors.size() == 2, "film")
	expect(end.coda.size() == (2 if rescue else 1), "parts")
	var tracks = end.coda.duplicate()
	for j in tracks.size():
		var clip = tracks[j]
		var expected = "coda_" + (g.audio.THEMES[g.zone] if j == 0 else "courrier")
		expect(clip.get_meta("clip") == expected, "score")
		expect(
			not clip.stream.loop and absf(clip.stream.get_length() - end.DURATION) < .001,
			"duration"
		)
	for n in range(1, 8 * rate):
		g._process(1. / rate)
		if n == rate:
			expect(g.audio.handover >= .999, "fade out")
			expect(g.audio.score.get_sync_stream_volume(3) < -31., "headroom")
	expect(g.audio.handover == 0. and end.coda.is_empty() and not end.active, "report")
	for track in tracks:
		expect(not is_instance_valid(track) or track.is_queued_for_deletion(), "retire")
	g.action("rewatch")
	expect(end.coda.size() == tracks.size(), "replay")
	g._process(.1)
	g.action("accept")
	expect(end.coda.is_empty() and end.motors.is_empty(), "skip")
	g.action("music")
	g.action("rewatch")
	expect(end.active and end.coda.is_empty() and end.motors.size() == 2, "music off")
	g.action("back")
	g.action("music")
	expect(g.music_on and not g.audio.music.stream_paused, "resume music")


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for m in 25:
		var rate = [12, 24, 30, 60, 90][(m + m / 5) % 5]
		g.economy = m % 2 == 1
		var c = start(m)
		inspect_flight(rate)
		g.stage = g.route.size() - 1
		place(g.target())
		var rescue = m % 5 == 1
		if rescue:
			c.body.position = g.world.floor_at(g.target() + Vector3.BACK * 4.)
			c.mode = c.FOLLOW
			rescues += 1
		else:
			ordinary += 1
		g.objectives(4.1)
		expect(not g.barrage.wing_engine and not g.barrage.engine, "stop flight")
		inspect_cue(rate, rescue)
		await process_frame
	print(
		"CODA ",
		checks,
		" checks, ",
		passes,
		" pairs, ",
		ordinary,
		" solo, ",
		rescues,
		" rescues, issues ",
		issues
	)
	await g.finish_recording(0 if issues.is_empty() else 1)
