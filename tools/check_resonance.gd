extends SceneTree
## Exercise simulated scope/hold, mute and reversible pauses at four tick rates.
var errors = []
var checks = 0
var g
var heard = 0
var walls = 0


func _initialize():
	call_deferred("run")


func verify(value, where):
	checks += 1
	if not value and errors.size() < 15:
		errors.append([g.mission, where])


func start():
	g.deploy()
	g.change("play")


func count_cue(ear, clip):
	var n = 0
	for voice in ear.voices:
		if is_instance_valid(voice) and voice.get_meta("clip") == clip:
			n += 1
	return n


func breathing(hz):
	start()
	var a = g.audio
	var ear = a.ear
	var step = 1. / hz
	g.scope = true
	g.steady = true
	g.ads = 1.
	g.breath = 1.
	var low = 0
	var high = 0
	for j in hz * 5:
		g.breath = 1. - float(j) / (hz * 5)
		a.update(g, step)
		if ear.pulse == 1.:
			heard += 1
			if j < 2 * hz:
				low += 1
			if j >= 3 * hz:
				high += 1
		verify(ear.rate >= 62. and ear.rate <= 106., "range")
		if j == hz * 2:
			verify(a.score.get_sync_stream_volume(4) > -10., "focus")
			g.change("pause")
			var old = [ear.phase, ear.focus, ear.pulse]
			a.update(g, .25)
			verify([ear.phase, ear.focus, ear.pulse] == old, "pause")
			for v in ear.voices:
				verify(v.stream_paused, "pause voice")
			g.change("play")
			g.scope = true
			g.steady = true
			g.ads = 1.
	verify(low >= 2 and high >= 3, [hz, low, high])
	g.breath = 0.
	for j in hz * 2:
		a.update(g, step)
	verify(count_cue(ear, "reprise") == 1, "recovery once")
	verify(a.score.get_sync_stream_volume(4) < -65., "resolve")
	g.change("menu")
	verify(ear.voices.is_empty() and ear.focus == 0., "clear")


func returns():
	start()
	var ear = g.audio.ear
	ear.reflect(g)
	verify(ear.echoes.size() <= 2, "limit")
	var original = ear.echoes.duplicate()
	walls += original.size()
	g.change("pause")
	g.audio.update(g, .2)
	verify(ear.echoes == original, "delay frozen")
	g.change("play")
	for j in 39:
		g.elapsed = float(j) / 60.
		g.audio.update(g, 1. / 60.)
		var due = 0
		for info in original:
			if g.elapsed >= 2. * info[2] / 343.:
				due += 1
		verify(count_cue(ear, "facade") == due, ["delay", j])
	for voice in ear.voices:
		verify(voice is AudioStreamPlayer3D and voice.unit_size == 38., "spatial")
		verify(g.clear_path(g.cam.position, voice.position), "path")
	g.change("menu")
	verify(ear.voices.is_empty() and ear.echoes.is_empty(), "no carry")


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise:
		quit(2)
		return
	for i in 25:
		g.mission = i
		g.setup()
		var a = g.audio
		var track = a.score.get_sync_stream(4)
		verify(track.loop and absf(track.get_length() - 48.) < .001, "loop")
		if i % 5 == 0:
			for hz in [24, 30, 60, 90]:
				breathing(hz)
			start()
			g.music_on = false
			a.transition(g)
			g.scope = true
			g.steady = true
			a.update(g, .04)
			verify(a.music.stream_paused and count_cue(a.ear, "pouls") == 1, "mute")
			g.music_on = true
			for j in 60:
				g.steady = j % 2 == 0
				a.update(g, 1. / 60.)
			verify(
				count_cue(a.ear, "pouls") <= 2 and count_cue(a.ear, "reprise") == 0, "rapid inputs"
			)
			g.change("menu")
		returns()
		await process_frame
	verify(walls > 0, "no walls")
	print("RESONANCE ", checks, " checks ", heard, " beats ", walls, " walls errors ", errors)
	await g.finish_recording(0 if errors.is_empty() else 1)
