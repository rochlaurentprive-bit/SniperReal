extends RefCounted
## Five phase-locked stems and a regional soloist. World audio keeps playing when the score is muted.
const Patrol = preload("res://patrol.gd")
const STEMS = ["veille", "guet", "urgence"]
const THEMES = ["estuaire", "lavande", "sapins", "givre", "acier"]
var boots = preload("res://footfall.gd").new()
var ear = preload("res://resonance.gd").new()
var solo = ""
var edition = 0
const AMBIENCE = [
	["cloche", "pinsons"],
	["moulin", "cigales"],
	["scierie", "corbeaux"],
	["groupe", "rafales"],
	["presse", "vapeur"]
]
const MUFFLED = &"Abri"
var score = AudioStreamSynchronized.new()
var music = AudioStreamPlayer.new()
var voices = []
var anchors = []
var levels = [-13., -60., -65., -60., -70., -72.]
var shot_dip = 0.
var handover = 0.
var refresh = 0.
var trace: FileAccess
var frame = 0


func start(g):
	if AudioServer.get_bus_index(MUFFLED) == -1:
		var index = AudioServer.bus_count
		AudioServer.add_bus()
		AudioServer.set_bus_name(index, MUFFLED)
		var wall = AudioEffectLowPassFilter.new()
		wall.cutoff_hz = 1150.
		AudioServer.add_bus_effect(index, wall)
		AudioServer.set_bus_volume_db(index, -6.)
		var safety = AudioEffectHardLimiter.new()
		safety.ceiling_db = -1.
		AudioServer.add_bus_effect(0, safety)
	boots.start(g)
	score.stream_count = STEMS.size() + 3
	score.set_sync_stream(5, preload("res://sound/affut.ogg"))
	score.set_sync_stream(4, preload("res://sound/suspens.ogg"))
	for i in STEMS.size():
		score.set_sync_stream(i, load("res://sound/" + STEMS[i] + ".ogg"))
		score.set_sync_stream_volume(i, levels[i])
	g.add_child(music)
	for i in 2:
		var voice = AudioStreamPlayer3D.new()
		g.add_child(voice)
		voice.panning_strength = 1.45
		voice.unit_size = 30. if i == 0 else 15.
		voice.max_distance = 145. if i == 0 else 91.
		voice.max_db = 0.
		voices.append(voice)
	if (
		(g.replay or g.exercise)
		and "trace" in g.args
		and not OS.get_environment("CAPTURE_DIR").is_empty()
	):
		trace = FileAccess.open(
			OS.get_environment("CAPTURE_DIR").path_join("sound.jsonl"), FileAccess.WRITE
		)
		if not trace:
			push_error("Cannot open audio trace")


func region(g):
	# Rebind all five parts at the same downbeat. Keep only this front's
	# soloist active, including after returning to a previously visited front.
	music.stop()
	handover = 0.
	solo = THEMES[g.zone]
	edition += 1
	levels = [-13., -60., -65., -60., -70., -72.]
	score.set_sync_stream(3, load("res://sound/" + solo + ".ogg"))
	for i in levels.size():
		score.set_sync_stream_volume(i, levels[i])
	music.stream = score
	if not g.testing:
		music.play()
	music.stream_paused = not g.music_on or g.state == "pause"
	anchors = [[], []]
	for i in g.World.SITES.size():
		var site = g.World.SITES[i]
		var flip = 1. if (i + g.zone) % 2 == 0 else -1.
		var local = Vector3(-flip * 32., 0., -13.)
		if g.zone == 4:
			local.z -= 12.
		if g.zone == 0:
			if i == 0:
				anchors[0].append(g.world.floor_at(site + Vector3(15, 0, -12)) + Vector3.UP * 16.)
		else:
			anchors[0].append(
				g.world.floor_at(site + local) + Vector3.UP * [0., 9., 2., 1.8, 9.][g.zone]
			)
		var grove = Vector3(flip * 15., 0., 36.)
		if g.zone == 4:
			grove = local + Vector3(12., 0., 3.)
		anchors[1].append(g.world.floor_at(site + grove) + Vector3.UP * 4.)
	for i in 2:
		var key = AMBIENCE[g.zone][i]
		var voice = voices[i]
		voice.stop()
		voice.stream = load("res://sound/" + key + ".ogg")
		voice.set_meta("clip", key)
		voice.volume_db = -60.
		if not g.testing:
			voice.play()
	refresh = 0.


func place(g):
	for i in 2:
		var voice = voices[i]
		var nearest = anchors[i][0]
		var listener = g.cam.position
		for point in anchors[i]:
			if listener.distance_squared_to(point) < listener.distance_squared_to(nearest):
				nearest = point
		voice.position = nearest
		voice.bus = &"Master" if g.clear_path(listener, nearest) else MUFFLED


func targets(g):
	var mix = base_mix(g)
	var f = ear.focus if g.state == "play" else 0.
	mix[3] -= 8. * f
	mix.append(lerpf(-70., -6., sqrt(f)))
	var pressure = boots.approach if g.state == "play" and g.patrol.status != Patrol.CONTACT else 0.
	mix[3] -= pressure * 6.
	mix.append(lerpf(-72., -13., sqrt(pressure)))
	return mix


func base_mix(g):
	if g.state == "intro":
		return [-12., -21., -36., -10.]
	if g.state == "lost":
		return [-21., -54., -61., -34.]
	if g.state != "play":
		return [-13., -60., -65., -8. if g.state == "win" else -13.]
	match g.patrol.status:
		Patrol.CONTACT:
			return [-23., -15., -10., -28.]
		Patrol.CURIOUS:
			return [-20., lerpf(-23., -13., clampf(g.patrol.level, 0., 1.)), -33., -19.]
		Patrol.SEARCH:
			return [-20., -15., -23., -18.]
	return [-17., -43., -60., -14.]


func update(g, dt):
	if g.state == "pause":
		return
	boots.update(g, dt)
	ear.update(g, dt)
	refresh -= dt
	if refresh <= 0.:
		place(g)
		refresh = .16
	var goal = targets(g)
	var dip = maxf(shot_dip * 7., g.barrage.covered * 4.) + g.ads * 3.
	# Let the departing chord breathe, then bring the regional loop back
	# under the tail. Keep its playhead moving even when the film is skipped.
	var closing = g.ending.active and not g.ending.coda.is_empty()
	var fade = 1. - smoothstep(5.45, g.ending.DURATION, g.phase) if closing else 0.
	handover = move_toward(handover, fade, dt * (2.7 if closing else 1.6))
	var music_dip = dip + 24. * handover
	for i in levels.size():
		var speed = 7. if goal[i] > levels[i] else (5. if i == 4 else 1.7)
		levels[i] = lerpf(levels[i], goal[i], 1. - exp(-speed * dt))
		score.set_sync_stream_volume(i, levels[i] - music_dip)
	for i in 2:
		var voice = voices[i]
		var db = [-11., -15.][i] - dip - (5. if g.state == "menu" else 0.)
		voice.volume_db = lerpf(voice.volume_db, db, 1. - exp(-7. * dt))
	shot_dip = maxf(0., shot_dip - dt * 1.9)


func transition(g):
	boots.transition(g)
	ear.transition(g)
	refresh = 0.
	if g.state in ["intro", "menu"]:
		shot_dip = 0.
	for voice in voices:
		voice.stream_paused = g.state == "pause"
	music.stream_paused = not g.music_on or g.state == "pause"


# Optional offline film cue sheet. No device or account information.
func log_frame(g):
	if not trace:
		return
	var events = []
	for n in g.get_children():
		if not n.has_meta("clip") or n.is_queued_for_deletion() or n.stream_paused:
			continue
		var event = [str(n.get_instance_id()), n.get_meta("clip"), n.volume_db, n.pitch_scale]
		if n is AudioStreamPlayer3D:
			var local = g.cam.to_local(n.position)
			event.append_array(
				[local.x, local.y, local.z, n.unit_size, n.max_distance, n.bus == MUFFLED]
			)
		events.append(event)
	if not music.stream_paused:
		for i in levels.size():
			var clip = (
				STEMS[i] if i < 3 else (solo if i == 3 else ("suspens" if i == 4 else "affut"))
			)
			events.append([clip + str(edition), clip, score.get_sync_stream_volume(i), 1.])
	trace.store_line(JSON.stringify([frame, g.state, g.patrol.status, events]))
	frame += 1


func finish():
	if trace:
		trace.close()
		trace = null
