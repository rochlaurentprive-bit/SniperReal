extends Node3D
const Campaign = preload("res://campaign.gd")
const World = preload("res://world.gd")
const Models = preload("res://models.gd")
const HUD = preload("res://hud.gd")
const SAVE = "user://campagne.cfg"
var world
var model
var gun
const Cinema = preload("res://cinema.gd")
var cinema = Cinema.new()
var mail = preload("res://post_album.gd").new()
var ending = preload("res://epilogue.gd").new()
const Rifle = preload("res://rifle.gd")
var ads = 0.
var turn_delta = Vector2.ZERO
var reload_pending = false
var reload_total = 0.
var feed_count = 0
var inserted = 0
var cam = Camera3D.new()
var album = preload("res://archive.gd").new()
var hud
var lure = preload("res://diversion.gd").new()
var audio = preload("res://soundscape.gd").new()
var clips = {}
var state = "menu"
var mission = 0
var zone = -1
var flakes
var trailer = false
var cleared = []
var recon = preload("res://reconnaissance.gd").new()
var courier = preload("res://courier.gd").new()
var record = preload("res://service_record.gd").new()
var delivery
var receiver
var hold_time = 0.
var signal_player
var write_failed = false
var conf = ConfigFile.new()
var route
var stage = 0
var enemies = []
var radios = {}
var bags = {}
var spawn
var pos
var yaw = 0.0
var pitch = 0.0
var scope = false
var crouch = false
var sprint = false
var steady = false
var breath = 1.0
var zoom = 6
var elapsed = 0.0
var phase = 0.0
var clock = 0.0
var mag = 5
var reserve = 30
var reload_time = 0.0
var cool = 0.0
var kick = 0.0
var hp = 100.0
const Patrol = preload("res://patrol.gd")
var patrol = Patrol.new()
var hit = 0.0
var pain = 0.0
var scan = 0.0
var foot = 0.0
var barrage = preload("res://barrage.gd").new()
var shots = 0
var downs = 0
var left_id = -1
var right_id = -1
var origin = Vector2.ZERO
var walk = Vector2.ZERO
var pad = -1
var dispatch = preload("res://dispatch.gd").new()
var chart = preload("res://chart.gd").new()
var controls = preload("res://controls.gd").new()
var touch = false
var replay = false
var demo = 0.
var took_shot = false
var notify = ""
var ttl = 0.0
var args = OS.get_cmdline_user_args()
var testing = false
var exercise = "exercise" in args
var music_on = true
var tips = true
var sensitivity:
	get:
		return controls.option(0)
var economy = false


func _ready():
	Engine.max_fps = 60
	add_child(cam)
	lure.setup(self)
	cam.near = .025
	cam.far = 1800
	testing = "test" in args
	trailer = "trailer" in args
	replay = "film" in args or trailer
	if (
		not exercise
		and not testing
		and not replay
		and not "stills" in args
		and conf.load(SAVE) == OK
	):
		read_progress(conf)
		music_on = conf.get_value("jeu", "musique", true)
		controls.read(conf)
		economy = conf.get_value("jeu", "eco", false)
	if args.size() > 1:
		mission = clampi(int(args[1]), 0, 24)
	touch = (
		(OS.has_feature("mobile") or "touch" in args) and Input.get_connected_joypads().is_empty()
	)
	Input.joy_connection_changed.connect(controller)
	if not Input.get_connected_joypads().is_empty():
		pad = Input.get_connected_joypads()[0]
	if not exercise and not replay and not testing and not "stills" in args:
		album.load_roll()
	hud = HUD.new()
	hud.g = self
	add_child(hud)
	for n in [
		"cachet",
		"plumes",
		"beacon",
		"pouls",
		"reprise",
		"facade",
		"passage",
		"ailier",
		"coda_estuaire",
		"coda_lavande",
		"coda_sapins",
		"coda_givre",
		"coda_acier",
		"coda_courrier",
		"shutter",
		"swing",
		"sangle",
		"manche",
		"prise",
		"gravel",
		"clack",
		"transport",
		"kit",
		"whistle",
		"arc",
		"impact_wood",
		"impact_steel",
		"impact_glass",
		"impact_stone",
		"impact_snow",
		"impact_soil",
		"landing",
		"signal",
		"shot",
		"bolt",
		"lift",
		"detent",
		"seat",
		"latch",
		"step",
		"salve",
		"revers",
		"hit",
		"air"
	]:
		clips[n] = load("res://sound/" + n + ".ogg")
	audio.start(self)
	sound("air", -23)
	setup()
	if replay or testing:
		deploy()
	if testing:
		call_deferred("check_campaign")
	if "stills" in args:
		call_deferred("capture")


func controller(device, on):
	if on:
		if pad < 0:
			pad = device
			if state != "play":
				controls.select_device(self, false, device)
		return
	if device != pad:
		return
	chart.axis = Vector2.ZERO
	var active = not touch
	pad = -1
	for id in Input.get_connected_joypads():
		if id != device:
			pad = id
			break
	if active:
		controls.reset_input(self)
		touch = pad < 0 and (OS.has_feature("mobile") or "touch" in args)
		if state == "play":
			change("pause")


func sound(key, vol, at = null):
	var s
	if testing:
		return null
	if at == null:
		s = AudioStreamPlayer.new()
	else:
		s = AudioStreamPlayer3D.new()
		s.position = at
		s.unit_size = 18
		s.max_distance = 225
		s.panning_strength = 1.4
		s.max_db = 0.
		if key == "whistle":
			s.max_distance = 86.
		if key == "step":
			s.max_distance = 38.
			s.unit_size = 7.
		if (
			key in ["step", "shot", "gravel", "clack", "whistle"]
			and not clear_path(cam.position, at)
		):
			s.bus = audio.MUFFLED
	s.set_meta("clip", key)
	add_child(s)
	s.stream = clips[key]
	s.volume_db = vol
	s.finished.connect(s.queue_free)
	if not testing:
		s.play()
	return s


func read_progress(data):
	cleared = data.get_value("campagne", "missions", []).duplicate()
	mission = clampi(data.get_value("campagne", "next", 0), 0, 24)
	record.read(data)
	chart.read(data)


func store_progress(data):
	data.set_value("campagne", "missions", cleared.duplicate())
	data.set_value(
		"campagne", "next", record.next_open(mission, cleared) if mission in cleared else mission
	)
	record.write(data)
	chart.write(data)


func save():
	if exercise or replay or testing or "stills" in args:
		return
	store_progress(conf)
	conf.set_value("jeu", "musique", music_on)
	controls.write(conf)
	conf.set_value("jeu", "eco", economy)
	write_failed = conf.save(SAVE) != OK


func change(next):
	mail.close(self)
	dispatch.transition(next)
	chart.close(self)
	recon.release()
	ending.clear()
	album.reset()
	if state == "intro":
		if next == "play":
			cinema.sample(self, Cinema.DURATION)
		cinema.clear()
	hud.buttons.clear()
	state = next
	lure.stone.visible = next == "play" and lure.age >= 0.
	if model:
		for remains in model.field.ruins:
			remains.pause_audio(next != "play")
	if is_instance_valid(delivery) and is_instance_valid(delivery.engine):
		delivery.engine.stream_paused = next != "play"
	if is_instance_valid(signal_player):
		signal_player.stream_paused = next != "play"
	phase = 0
	controls.editing = false
	controls.reset_input(self)
	ads = 0.
	turn_delta = Vector2.ZERO
	if next == "play":
		cam.fov = 54.
	elif next == "menu":
		pain = 0.
	if not OS.has_feature("mobile") and not exercise and not replay and not testing:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if next == "play" else Input.MOUSE_MODE_VISIBLE
	if gun:
		gun.visible = next == "play"
		world.focus(0.)
		if next == "play" and elapsed == 0.:
			present_weapon(0., 0.)
	if next == "win":
		pain = 0.
		ending.begin(self)
	audio.transition(self)
	barrage.transition(self)


func quality():
	world.sun.shadow_enabled = not economy
	world.weather.quality(economy)
	world.valley.quality(economy)
	world.reeds.quality(economy)
	world.sight_cells.quality(economy)
	world.fleet.economy = economy
	world.stores.economy = economy
	world.architecture.economy = economy
	if is_instance_valid(gun):
		gun.quality(economy)
	for lamp in get_tree().get_nodes_in_group("scenery_lights"):
		lamp.visible = not economy
	world.surface.set_shader_parameter("economy", economy)
	world.relief.material.set_shader_parameter("economy", economy)
	Engine.max_fps = 30 if economy else 60
	for vegetation in world.foliage:
		vegetation.multimesh.visible_instance_count = (
			int(vegetation.multimesh.instance_count * .58) if economy else -1
		)


func setup():
	audio.boots.clear()
	dispatch.reset()
	courier.reset()
	barrage.stop()
	ending.clear()
	album.reset()
	lure.reset()
	if model:
		model.field.reset()
	if is_instance_valid(delivery):
		delivery.quiet()
		delivery.free()
		delivery = null
	if is_instance_valid(receiver):
		receiver.free()
		receiver = null
	if is_instance_valid(signal_player):
		signal_player.stop()
		signal_player.queue_free()
		signal_player = null
	if world and zone == int(mission / 5):
		for e in enemies:
			e.alive = true
			e.body.position = e.start
			e.body.rotation = Vector3.ZERO
			e.fall = 0.
			e.body.reset_pose(e.rank + 3 * e.site)
		for r in radios.values():
			r.show()
		for b in bags.values():
			b.show()
		set_route()
		return
	if world:
		remove_child(world)
		world.queue_free()
		cam.remove_child(gun)
		gun.queue_free()
	zone = int(mission / 5)
	patrol = Patrol.new()
	world = World.new()
	add_child(world)
	world.make(zone)
	audio.region(self)
	quality()
	flakes = world.snow(cam) if zone == 3 else null
	model = Models.new(world)
	gun = Rifle.new(model)
	gun.quality(economy)
	cam.add_child(gun)
	gun.visible = false
	enemies.clear()
	bags.clear()
	radios.clear()
	for i in 5:
		var b = World.SITES[i]
		var point = world.floor_at(b + Vector3(2.64, 0, 3))
		radios[i] = model.radio(point)
		bags[i] = model.satchel(world.floor_at(b + Vector3(-2.2, 0, -5)))
		for j in 3:
			var start = world.floor_at(
				b + [Vector3(0, 0, 7), Vector3(-2, 0, 14), Vector3(3.1, 0, -9)][j]
			)
			var soldier = model.soldier(start, j == 0)
			(
				enemies
				. append(
					{
						"body": soldier,
						"site": i,
						"rank": j,
						"start": start,
						"alive": true,
						"fall": 0.0,
					}
				)
			)
	set_route()


func set_route():
	route = Campaign.ROUTES[mission].split(" ")
	stage = 0
	var approach = [
		Vector3(0, 0, 58),
		Vector3(-46, 0, 4),
		Vector3(1, 0, -64),
		Vector3(0, 0, 68),
		Vector3(42, 0, -2)
	][mission % 5]
	dispatch.plan(self, World.SITES[int(route[0][1])], approach)
	pos = spawn
	for step in route:
		var center = World.SITES[int(step[1])]
		if step[0] == "A":
			delivery = preload("res://airlift.gd").new(model, center)
			world.add_child(delivery)
			delivery.hide()
		if step[0] == "H":
			receiver = model.radio(world.floor_at(center + Vector3(-2.45, 0, 1.8)))
			receiver.rotation.y = .51
			world.box(receiver, Vector3(0, 1.537, 0), Vector3(.92, .034, .47), world.mat("ebbf58"))
	briefing_camera()


func briefing_camera():
	if state == "intro":
		for e in enemies:
			if e.site == site():
				e.body.animate(0., phase, 0., false, 0.)
		cinema.sample(self, phase)
		return
	var center = World.SITES[int(route[0][1])]
	var forward = Vector3(spawn.x - center.x, 0, spawn.z - center.z).normalized()
	var right = forward.cross(Vector3.UP)
	var shift = [14., -9., 1.8, 2., -10.][zone] if mission % 5 == 0 else 2.
	var altitude = [18., 18., 16., 15., 22.][zone]
	var start = world.floor_at(center + forward * 39. + right * (shift + sin(clock * .1) * 1.2))
	cam.position = start + Vector3.UP * altitude
	cam.look_at(world.floor_at(center) + Vector3(1., 4.7, 0))
	cam.fov = 43.


func deploy():
	if state != "menu":
		setup()
	hp = 100
	world.weather.reset()
	world.reeds.reset()
	world.impacts.reset()
	world.architecture.reset(world)
	record.begin()
	recon.begin(route)
	chart.deploy(self)
	hold_time = 0.
	foot = 0.
	lure.reset()
	patrol.reset(enemies)
	courier.deploy(self)
	dispatch.deploy(self)
	if record.support(zone):
		lure.stock = 4
	kick = 0
	ttl = 0
	hit = 0
	pain = 0
	elapsed = 0
	mag = 5
	reserve = 30
	reload_time = 0
	reload_pending = false
	reload_total = 0.
	feed_count = 0
	inserted = 0
	gun.reset()
	cool = 0
	shots = 0
	downs = 0
	breath = 1
	scan = 0
	zoom = 6
	crouch = false
	var delta = target() - (pos + Vector3.UP * 1.65)
	yaw = atan2(-delta.x, -delta.z)
	pitch = atan2(delta.y, Vector2(delta.x, delta.z).length())
	if goal() == "A":
		pitch += .06
		yaw -= .135
	if zone == 3 and mission % 5 == 0 and dispatch.selected != mission:
		yaw = 0.
		pitch = atan2(world.height(pos.x, pos.z - 51) + 1.3 - pos.y - 1.65, 51)
	change("intro")
	cinema.begin(self)
	briefing_camera()


func goal():
	return route[stage][0]


func site():
	return int(route[stage][1])


func target():
	var i = site()
	match goal():
		"A":
			return delivery.position + delivery.load_box.position + Vector3.UP * .6
		"H":
			return receiver.position + Vector3.UP * 1.25
		"R":
			return radios[i].position + Vector3.UP * 1.21
		"D":
			return bags[i].position + Vector3.UP * .45
		"E", "X":
			return (
				world.floor_at(World.SITES[i] + Vector3(-34 if site() % 2 == 0 else 34, 0, 36))
				+ Vector3.UP * .45
			)
		"V":
			return world.floor_at(World.SITES[i]) + Vector3.UP * 1.35
		"P":
			for e in enemies:
				if e.site == i and e.rank > 0 and e.alive:
					return e.body.position + Vector3.UP * 1.28
	return enemies[3 * i].body.position + Vector3.UP * 1.34


func msg(s):
	notify = s
	ttl = 2.1


func objective_time():
	return 3.4 if goal() == "H" else 4.


func objectives(dt):
	if delivery and delivery.clock < delivery.LAND + 1.81:
		delivery.show()
		delivery.advance(self, dt)
	var dist = cam.position.distance_to(target())
	var done = false
	match goal():
		"A":
			done = delivery.landed and dist < 2.65
			if done:
				delivery.collect()
				reserve = 35
				sound("seat", -6)
		"H", "X":
			var valid = dist < 3.6
			if goal() == "H":
				valid = valid and clear_path(cam.position, target())
				if (
					valid
					and (hold_time == 0. or int((hold_time + dt) / .92) > int(hold_time / .92))
					and hold_time + dt < objective_time()
				):
					signal_player = sound("signal", -9, receiver.position + Vector3.UP)
			else:
				valid = valid and patrol.status not in [patrol.CONTACT, patrol.CURIOUS]
			hold_time = hold_time + dt if valid else 0.
			done = hold_time >= objective_time()
		"S":
			done = not enemies[3 * site()].alive
		"P":
			done = not enemies[3 * site() + 1].alive and not enemies[3 * site() + 2].alive
		"R":
			done = not radios[site()].visible
		"D", "E":
			done = dist < 3.6
			if done and goal() == "D":
				bags[site()].hide()
		"V":
			if (
				scope
				and ads >= .74
				and cam.is_position_in_frustum(target())
				and clear_path(cam.position, target())
			):
				scan += dt
			else:
				scan = 0
			done = scan > 1.3
	if not done:
		courier.at_exit = false
		return
	if stage + 1 == route.size() and not courier.finish(self):
		hold_time = objective_time() if goal() == "X" else 0.
		return
	scan = 0
	hold_time = 0.
	var message = {"A": "Colis récupéré   •   Réserve 35", "H": "Message intercepté"}.get(
		goal(), "Objectif atteint"
	)
	if stage + 1 == route.size():
		if mission not in cleared:
			cleared.append(mission)
		dispatch.finish(self)
		record.complete(mission, elapsed, shots, patrol.contacts, recon.complete())
		save()
		change("win")
	else:
		stage += 1
		msg(message)
		sound("bolt", -18)


func clear_path(a, b):
	for block in world.blocks:
		if block.intersects_segment(a, b) != null:
			return false
	var l = a.distance_to(b)
	for j in range(2, int(l), 3):
		var p = a.lerp(b, j / l)
		if p.y < world.height(p.x, p.z) - .05:
			return false
	return true


func move_player(dir, amount):
	for offset in [Vector3(dir.x, 0, 0), Vector3(0, 0, dir.z)]:
		var p = pos + offset * amount
		if abs(p.x) > 195 or abs(p.z) > 195:
			continue
		var ok = true
		for block in world.blocks:
			if block.grow(.33).has_point(p + Vector3.UP * .64):
				ok = false
				break
		if ok:
			pos = world.floor_at(p)


# Only an explicit second press shortens a reload. Empty-trigger reloads and
# repeated internal requests cannot queue a shot or cancel the next feed.
func current_feed():
	var elapsed_ = reload_total - reload_time
	return clampi(1 + floori((elapsed_ - Rifle.READY) / Rifle.FEED), 1, maxi(1, feed_count))


func reload_button():
	if state != "play":
		return
	if reload_pending:
		reload_pending = false
	elif reload_time > 0.:
		var last = current_feed()
		if last < feed_count:
			# Keep the current hand phase, including the interval after seating
			# a round and before the next reach starts. Only drop future loops.
			var elapsed_ = reload_total - reload_time
			feed_count = last
			reload_total = Rifle.READY + Rifle.FEED * last + Rifle.SHUT
			reload_time = reload_total - elapsed_
	elif mag == 5:
		if not scope and not lure.busy() and cool <= 0. and not controls.lean.active():
			gun.compass.toggle()
	else:
		reload_gun()


func reload_gun():
	if mag >= 5 or reload_time > 0 or lure.busy():
		return
	if reserve <= 0:
		msg("Retournez au départ pour vous ravitailler")
		return
	controls.trigger.reset()
	controls.armed = false
	controls.magnifier.reset()
	scope = false
	steady = false
	reload_pending = cool > 0.
	if reload_pending:
		return
	inserted = 0
	feed_count = mini(5 - mag, reserve)
	reload_total = Rifle.READY + Rifle.FEED * feed_count + Rifle.SHUT
	reload_time = reload_total


func advance_weapon(dt):
	if cool > 0.:
		var before = Rifle.CYCLE - cool
		cool = maxf(0., cool - dt)
		if before < .37 and Rifle.CYCLE - cool >= .37:
			sound("bolt", -4)
		if cool == 0. and reload_pending:
			reload_pending = false
			reload_gun()
	kick = maxf(0, kick - dt * 3.4)
	if reload_time > 0.:
		var before = reload_time
		reload_time = maxf(0., reload_time - dt)
		var t = reload_total - reload_time
		if reload_total - before < .32 and t >= .32:
			sound("lift", -8)
		while inserted < feed_count and t >= Rifle.READY + inserted * Rifle.FEED + Rifle.SEAT:
			inserted += 1
			mag += 1
			reserve -= 1
			sound("seat", -7)
		if before > .42 and reload_time <= .42:
			sound("latch", -6)
		if reload_time == 0.:
			reload_total = 0.
			feed_count = 0


func present_weapon(dt, speed):
	ads = move_toward(ads, 1. if scope else 0., dt / .23)
	var blend = smoothstep(0., 1., ads)
	cam.fov = (
		lerpf(cam.fov, 54. / zoom if scope else 54., 1. - exp(-dt * 22.)) if ads > .74 else 54.
	)
	world.focus(smoothstep(0., 1., (54. - cam.fov) / 45.))
	gun.visible = ads < .74
	gun.follow(dt, turn_delta, speed)
	gun.compass.advance(self, dt, speed)
	turn_delta = Vector2.ZERO
	gun.ammo = mag
	gun.pose(clock, kick, blend, cool, reload_total - reload_time, reload_time, reload_total)
	var lift = 1. - smoothstep(0., .38, elapsed)
	gun.position.y -= .31 * lift
	gun.rotation.x -= .26 * lift


func aim(delta):
	if state != "play":
		return
	var optical = tan(deg_to_rad(cam.fov) * .5) / tan(deg_to_rad(27.))
	var scale_ = optical * sensitivity * lerpf(1., controls.option(1), ads)
	if controls.option(3):
		delta.y = -delta.y
	turn_delta += delta * scale_
	yaw -= delta.x * scale_
	pitch = clampf(pitch - delta.y * scale_, -1.32, 1.32)


func shoot():
	if state != "play" or cool > 0 or reload_time > 0 or lure.busy():
		return
	if courier.obstructs(cam):
		msg("Agent dans la ligne de mire")
		return
	if mag <= 0:
		reload_gun()
		return
	mag -= 1
	shots += 1
	world.reeds.reveal()
	cool = Rifle.CYCLE
	kick = 1
	var damped = barrage.covered > 0.
	if damped:
		barrage.masked_shots += 1
	patrol.noise(self, pos, 33. if damped else 98., 8.)
	audio.shot_dip = 1.
	sound("shot", -2)
	audio.ear.reflect(self)
	if (
		controls.option(7)
		and pad >= 0
		and not touch
		and not exercise
		and not replay
		and not testing
	):
		Input.start_joy_vibration(pad, .42, .8, .17)
	var a = cam.position
	var ray = -cam.global_basis.z
	var end = a + ray * 310
	var nearest = 311.
	var target_obj = null
	for e in enemies:
		if not e.alive:
			continue
		var p = e.body.position
		var pt = (
			AABB(p + Vector3(-.32, 0, -.25), Vector3(.64, 1.87 - e.body.drop_height(), .5))
			. intersects_segment(a, end)
		)
		if pt != null and a.distance_to(pt) < nearest:
			nearest = a.distance_to(pt)
			target_obj = e
	for r in radios.values():
		if not r.visible:
			continue
		var pt = (
			AABB(r.position + Vector3(-.55, .8, -.4), Vector3(1.1, .84, .8))
			. intersects_segment(a, end)
		)
		if pt != null and a.distance_to(pt) < nearest:
			nearest = a.distance_to(pt)
			target_obj = r
	if target_obj != null and clear_path(a, a + ray * nearest):
		hit = .33
		if target_obj is Dictionary:
			target_obj.alive = false
			downs += 1
		else:
			target_obj.hide()
			if not testing:
				model.field.destroy(self, target_obj)
		sound("hit", -10)
	else:
		record.misses += 1
		var surface = world.impacts.trace(world, a, ray)
		Patrol.Disperse.passing(patrol, self, a, surface.point if surface else end)
		if not testing:
			if surface:
				msg("Impact  ·  " + world.impacts.LABELS[surface.kind])
				ttl = .94
				world.impacts.play(self, surface)
			else:
				msg("Tir manqué")


func action(a):
	if mail.room:
		mail.command(self, a)
		return
	if chart.active:
		chart.command(self, a)
		return
	if ending.active:
		if a in ["accept", "back"]:
			phase = ending.DURATION
			ending.advance(self)
			hud.queue_redraw()
		return
	if album.page >= 0:
		album.browse(a)
		hud.buttons.clear()
		return
	if a == "album" and state in ["menu", "pause", "win"] and not controls.editing:
		album.page = mission
		hud.buttons.clear()
		return
	if a == "rewatch" and state == "win":
		hud.buttons.clear()
		phase = 0.
		ending.begin(self)
		return
	if a == "photo" and state == "play":
		album.pending = true
		return
	if a == "controls" or (controls.editing and a == "back"):
		controls.editing = not controls.editing
		hud.buttons.clear()
		return
	if controls.editing:
		if a.begins_with("opt_"):
			controls.adjust(self, int(a.get_slice("_", 1)), int(a.get_slice("_", 2)))
		elif a == "defaults":
			controls.values = controls.DEFAULTS.duplicate()
			save()
		return
	match a:
		"letters":
			mail.open(self, record.letters.find(mission))
		"passage":
			if state == "menu":
				dispatch.toggle(self)
			elif state == "win" and cleared.size() < 25:
				var next = record.next_open(mission, cleared)
				if dispatch.allowed(self, next):
					dispatch.selected = next
					action("accept")
		"lean_left", "lean_right":
			controls.lean.toggle(self, -1 if a == "lean_left" else 1)
		"escort":
			courier.command(self)
		"map":
			if state in ["pause", "play"]:
				chart.open(self)
		"prev", "next", "west", "east":
			mission = posmod(mission + {"prev": -1, "next": 1, "west": -5, "east": 5}[a], 25)
			setup()
		"back":
			if state == "play":
				change("pause")
			elif state == "pause" or state == "intro":
				change("play")
			elif state != "menu":
				action("menu")
		"menu":
			change("menu")
			setup()
		"accept":
			if state == "menu":
				deploy()
			elif state in ["pause", "intro"]:
				change("play")
			elif state == "win":
				mission = record.next_open(mission, cleared)
				change("menu")
				setup()
				if cleared.size() < 25:
					deploy()
			else:
				deploy()
		"restart":
			deploy()
		"eco":
			economy = not economy
			quality()
			save()
		"sens":
			controls.adjust(self, 0, 1)
		"music":
			music_on = not music_on
			audio.music.stream_paused = not music_on
			save()
		"tips":
			tips = not tips
		"zoom":
			zoom = 10 if zoom < 8. else 6
		"reload":
			reload_button()
		"fire":
			shoot()
		"scope":
			if reload_time <= 0 and not reload_pending:
				scope = not scope
				if not scope:
					controls.magnifier.reset()
					controls.trigger.reset()
					steady = false
		"crouch":
			crouch = not crouch
		"hold":
			steady = not steady
		"run":
			sprint = not sprint


func _notification(what):
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		action("back")
	if (
		what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]
		and state == "play"
		and not (testing or replay or exercise)
	):
		change("pause")


func _input(e):
	if replay or not hud:
		return
	if chart.active:
		chart.handle(self, e)
		return
	if e is InputEventJoypadMotion:
		controls.use_pad(self, e)
		return
	if e is InputEventJoypadButton and e.pressed:
		controls.use_pad(self, e)
	if state == "play" and not controls.editing:
		if e is InputEventJoypadButton and e.button_index == JOY_BUTTON_RIGHT_STICK:
			controls.magnifier.button(self, e)
			return
		if e is InputEventKey and e.keycode == KEY_G and not e.echo:
			if e.pressed:
				lure.begin(self, lure.KEYBOARD)
			else:
				lure.release(self, lure.KEYBOARD)
			return
		if e is InputEventJoypadButton and e.button_index == JOY_BUTTON_RIGHT_SHOULDER:
			if e.pressed:
				lure.begin(self, lure.GAMEPAD)
			elif e.device == pad:
				lure.release(self, lure.GAMEPAD)
			return
	if controls.editing:
		if (
			(e is InputEventJoypadButton and e.pressed)
			or (e is InputEventKey and e.pressed and not e.echo)
		):
			controls.navigate(self, e)
		elif (e is InputEventScreenTouch or e is InputEventMouseButton) and e.pressed:
			hud.tap(e.position)
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_P:
			action("photo" if state == "play" else "album")
			return
		if album.page >= 0:
			action(
				(
					{
						KEY_LEFT: "prev",
						KEY_RIGHT: "next",
						KEY_UP: "west",
						KEY_DOWN: "east",
						KEY_ESCAPE: "back",
						KEY_ENTER: "back"
					}
					. get(e.keycode, "")
				)
			)
			return
		if state in ["win", "menu"] and e.keycode == KEY_F:
			action("passage")
			return
		if state in ["pause", "menu"] and e.keycode == KEY_K:
			action("controls")
			return
		var binding = {
			KEY_ESCAPE: "back",
			KEY_ENTER: "accept",
			KEY_SPACE: "accept",
			KEY_LEFT: "prev",
			KEY_RIGHT: "next",
			KEY_UP: "west",
			KEY_DOWN: "east",
			KEY_M: "music",
			KEY_R: "rewatch" if mail.room else "letters"
		}
		if state != "menu":
			binding = {KEY_ESCAPE: "back", KEY_SPACE: "accept", KEY_ENTER: "accept"}
		if state == "play":
			binding = {
				KEY_ESCAPE: "back",
				KEY_R: "reload",
				KEY_C: "crouch",
				KEY_F: "zoom",
				KEY_TAB: "tips",
				KEY_LEFT: "lean_left",
				KEY_RIGHT: "lean_right",
				KEY_E: "escort"
			}
		if state == "win":
			binding[KEY_R] = "rewatch"
		if state in ["pause", "play"]:
			binding[KEY_M] = "map"
		if e.keycode in binding:
			action(binding[e.keycode])
	elif e is InputEventJoypadButton and e.pressed:
		if album.page >= 0:
			action(
				(
					{
						JOY_BUTTON_DPAD_LEFT: "prev",
						JOY_BUTTON_DPAD_RIGHT: "next",
						JOY_BUTTON_DPAD_UP: "west",
						JOY_BUTTON_DPAD_DOWN: "east",
						JOY_BUTTON_B: "back",
						JOY_BUTTON_A: "back",
						JOY_BUTTON_BACK: "back",
						JOY_BUTTON_START: "back"
					}
					. get(e.button_index, "")
				)
			)
			return
		if e.button_index == JOY_BUTTON_BACK and state in ["pause", "menu", "win"]:
			action("album")
			return
		var binding = {
			JOY_BUTTON_A: "accept",
			JOY_BUTTON_B: "back",
			JOY_BUTTON_START: "back",
			JOY_BUTTON_DPAD_RIGHT: "next",
			JOY_BUTTON_DPAD_LEFT: "prev",
			JOY_BUTTON_DPAD_UP: "west",
			JOY_BUTTON_DPAD_DOWN: "east",
			JOY_BUTTON_Y: "music"
		}
		if state == "play":
			binding = {
				JOY_BUTTON_START: "back",
				JOY_BUTTON_A: "photo",
				JOY_BUTTON_X: "reload",
				JOY_BUTTON_B: "crouch",
				JOY_BUTTON_DPAD_LEFT: "lean_left",
				JOY_BUTTON_DPAD_RIGHT: "lean_right",
				JOY_BUTTON_DPAD_DOWN: "escort",
				JOY_BUTTON_Y: "zoom",
				JOY_BUTTON_BACK: "tips"
			}
		elif state == "pause":
			binding = {
				JOY_BUTTON_A: "accept",
				JOY_BUTTON_B: "back",
				JOY_BUTTON_START: "back",
				JOY_BUTTON_X: "menu",
				JOY_BUTTON_RIGHT_SHOULDER: "controls",
				JOY_BUTTON_Y: "restart"
			}
		elif state == "menu":
			binding[JOY_BUTTON_LEFT_STICK] = "letters"
			if mail.room:
				binding[JOY_BUTTON_Y] = "rewatch"
			binding[JOY_BUTTON_X] = "controls"
			binding[JOY_BUTTON_LEFT_SHOULDER] = "eco"
			binding[JOY_BUTTON_RIGHT_SHOULDER] = "sens"
		elif state != "menu":
			binding = {JOY_BUTTON_A: "accept", JOY_BUTTON_B: "back", JOY_BUTTON_START: "accept"}
		if state == "win":
			binding[JOY_BUTTON_Y] = "rewatch"
			binding[JOY_BUTTON_X] = "restart" if cleared.size() == 25 else "menu"
		if state in ["menu", "win"]:
			binding[JOY_BUTTON_RIGHT_STICK] = "passage"
		if state in ["pause", "play"]:
			binding[JOY_BUTTON_DPAD_UP] = "map"
		if e.button_index in binding:
			action(binding[e.button_index])
	elif e is InputEventMouseMotion and state == "play":
		aim(e.relative * .0022)
	elif e is InputEventMouseButton and e.pressed:
		if state != "play":
			hud.tap(e.position)
		elif e.button_index == 1:
			shoot()
		elif e.button_index == 2:
			action("scope")
		else:
			action("zoom")
	elif e is InputEventScreenTouch:
		controls.finger(self, e)
	elif e is InputEventScreenDrag:
		controls.drag(self, e)


func _process(dt):
	if testing:
		return
	tick(dt)
	barrage.detail(self)
	world.weather.update(
		dt if state in ["play", "intro"] and not chart.active else 0., cam.position
	)
	if state == "play" and not economy:
		world.relief.material.set_shader_parameter("travel", elapsed)
	world.valley.update(world.weather.seconds)
	world.grove.detail(cam.position, economy)
	model.actors.detail(cam)
	audio.update(self, minf(dt, .1))
	audio.log_frame(self)


func tick(dt):
	clock += dt
	phase += dt
	for sails in world.mills:
		sails.rotation.z -= dt * .36
	if flakes:
		flakes.position = cam.position + Vector3.UP * 8
	if replay:
		director(dt)
		if not is_processing():
			return
	hud.queue_redraw()
	if chart.active:
		chart.tick(self, dt)
		return
	if mail.room:
		mail.tick(self, dt)
		return
	if ending.active:
		ending.advance(self)
		return
	if state in ["menu", "intro"]:
		briefing_camera()
		if flakes:
			flakes.position = cam.position + Vector3.UP * 8
		if state == "intro" and phase >= Cinema.DURATION:
			change("play")
		return
	if state != "play":
		return
	dt = minf(dt, .1)
	elapsed += dt
	ttl -= dt
	hit -= dt
	pain -= dt
	barrage.step(self, dt)
	for remains in model.field.ruins:
		remains.step(dt)
	advance_weapon(dt)
	if reserve < 5 and pos.distance_to(spawn) < 4:
		reserve = 30
	var v = walk
	if not replay:
		v += (Vector2(
			(
				int(Input.is_key_pressed(KEY_D))
				- int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_Q))
			),
			(
				int(Input.is_key_pressed(KEY_S))
				- int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_Z))
			)
		))
		if not touch and pad >= 0 and pad in Input.get_connected_joypads():
			v += controls.sample(self, dt)
		elif not touch and pad < 0:
			steady = Input.is_key_pressed(KEY_SHIFT)
			sprint = Input.is_key_pressed(KEY_CTRL)
	var speed = 1.6 if crouch or scope or controls.lean.side != 0 else (6.6 if sprint else 3.65)
	v = v.limit_length()
	var moving = v.length()
	var old_pos = pos
	move_player(Vector3(v.x, 0, v.y).rotated(Vector3.UP, yaw), speed * dt)
	chart.guide(self)
	var actual_speed = old_pos.distance_to(pos) / maxf(.0001, dt)
	audio.boots.player(self, old_pos.distance_to(pos), actual_speed)
	foot -= dt * actual_speed
	if foot <= 0 and actual_speed > .1:
		foot = 1.64
		patrol.noise(self, pos, 2. if crouch else (21. if actual_speed > 5. else 7.), 3.8)
	var held = steady and scope and breath > 0
	breath = clampf(breath + dt * (-.2 if steady and scope else .12), 0, 1)
	var sway = (.00023 if held else .0024) * (1 + moving)
	cam.position = (
		pos + Vector3.UP * ((1.07 if crouch else 1.65) + sin(elapsed * speed * 2) * .028 * moving)
	)
	cam.rotation = Vector3(
		pitch + kick * kick * .054 + sin(clock * 2.5) * sway, yaw + sin(clock * 1.4) * sway, 0
	)
	controls.lean.advance(self, dt)
	controls.trigger.commit(self)
	var local_velocity = (pos - old_pos).rotated(Vector3.UP, -yaw) / maxf(dt, .0001)
	var busy = cool > 0. or reload_time > 0. or lure.busy()
	var close = gun.carry.proximity(cam.transform, world.blocks) if not scope and not busy else 0.
	if courier.distance < 8. and courier.obstructs(cam):
		close = 1.
	gun.carry.advance(
		dt, Vector2(local_velocity.x, local_velocity.z), sprint and not crouch, close, scope, busy
	)
	present_weapon(dt, actual_speed)
	lure.tick(self, dt)
	world.reeds.advance(self, dt, actual_speed)
	patrol.step(self, dt, actual_speed)
	if hp < 100.:
		record.wounded = true
	if state == "play":
		recon.step(self, dt)
		courier.step(self, dt)
		dispatch.tick(self, dt, actual_speed)
		objectives(dt)
		album.tick(self, dt)


func finish_recording(exit_code = 0):
	set_process(false)
	audio.finish()
	for n in get_children():
		if n is AudioStreamPlayer or n is AudioStreamPlayer3D:
			n.stop()
			n.stream = null
			n.queue_free()
	# Allow the mixer to retire queued voices before quitting offline recording.
	for i in 12:
		# A fixed-fps simulation can finish these frames before the dummy
		# driver mixes a single buffer. Yield wall time only without a display.
		if DisplayServer.get_name() == "headless":
			OS.delay_msec(10)
		await get_tree().process_frame
	get_tree().quit(exit_code)


func director(dt):
	if trailer:
		if phase >= Cinema.REVEAL:
			if mission >= 20:
				finish_recording()
				return
			mission += 5
			change("menu")
			setup()
			deploy()
		return
	if state == "intro":
		return
	# The film cues are relative to control being handed to the player.
	demo += dt
	if mission == 5:
		if demo > 10.5:
			finish_recording()
			return
		if state == "play":
			var vec = target() - cam.position
			if stage == 0:
				var look = vec + Vector3.UP * lerpf(2.5, .05, smoothstep(2., 5.6, elapsed))
				yaw = lerp_angle(
					yaw,
					atan2(-look.x, -look.z) - .16 * (1. - smoothstep(2.5, 5.2, elapsed)),
					dt * 3.2
				)
				pitch = lerpf(pitch, atan2(look.y, Vector2(look.x, look.z).length()), dt * 3.5)
				walk = Vector2(0, -1) if elapsed > 1.64 else Vector2.ZERO
			else:
				walk = Vector2.ZERO
				yaw = lerp_angle(yaw, atan2(-vec.x, -vec.z), dt * 4.)
				pitch = lerpf(pitch, atan2(vec.y, Vector2(vec.x, vec.z).length()), dt * 4.)
				crouch = true
				if elapsed > 7.34:
					scope = true
					steady = true
			if elapsed > 9.5:
				print("AIRLIFT picked ", delivery.picked, " stage ", stage, " health ", hp)
				finish_recording()
		return
	if mission == 0:
		# Exercise the same scope, shot and one-round reload used by players.
		walk = Vector2(0, -1) if demo > 0.12 and demo < 1.41 else Vector2.ZERO
		scope = demo >= 1.55 and demo < 3.42
		steady = scope
		if scope and not took_shot:
			var vec = target() - (pos + Vector3.UP * 1.65)
			yaw = lerp_angle(yaw, atan2(-vec.x, -vec.z), dt * 4.)
			pitch = lerpf(pitch, atan2(vec.y, Vector2(vec.x, vec.z).length()), dt * 4.)
			if demo > 3.26:
				action("fire")
				took_shot = true
		if "cover" in args:
			if demo > 4.64 and demo < 5.41:
				sprint = true
				walk = Vector2(1, 0)
			elif demo >= 5.41:
				sprint = false
				crouch = true
				yaw = lerp_angle(yaw, .23, dt * 1.65)
				if demo > 5.85 and demo < 6.05 and reload_time == 0.:
					action("reload")
			if int(demo * 4) != int((demo - dt) * 4):
				print("COVER ", snappedf(demo, .01), " mode ", patrol.status, " ", pos, " hp ", hp)
			if demo > 8.5:
				print(
					"CONTACTS ", patrol.contacts, " SEARCH ", patrol.search_time, " stage ", stage
				)
				finish_recording()
			return
		if demo > 4.77 and demo < 5.0 and reload_time == 0:
			action("reload")
		if demo > 6.88:
			yaw = lerp_angle(yaw, .84, dt * 1.8)
			walk = Vector2(0, -1)
		if demo > 8.4:
			print("FILM stage ", stage, " shots ", shots, " mag ", mag, " reserve ", reserve)
			finish_recording()
		return
	if mission == 20:
		# Record the scouting objective using the regular movement, zoom
		# and breathing systems. Neither the objective nor the AI is bypassed.
		if demo > 0.15 and demo < 2.7:
			walk = Vector2(0, -1)
			yaw = sin((demo - 0.15) * 2.46) * .16
		else:
			walk = Vector2.ZERO
		scope = demo >= 2.7 and demo < 5.6
		steady = scope
		if scope and stage == 0:
			var direction = target() - cam.position
			yaw = lerp_angle(yaw, atan2(-direction.x, -direction.z), dt * 6.)
			pitch = lerpf(
				pitch, atan2(direction.y, Vector2(direction.x, direction.z).length()), dt * 6.
			)
		if demo >= 5.6:
			walk = Vector2(.22, -1)
			yaw = lerp_angle(yaw, -.28, dt * 1.55)
		if demo > 8.1:
			finish_recording()
		return
	if mission == 15:
		if demo > 0.15 and demo < 1.75:
			walk = Vector2(0, -1)
		else:
			walk = Vector2.ZERO
		if demo > 1.75 and demo < 5.78:
			scope = true
			steady = true
			if not took_shot:
				var vec = target() - (pos + Vector3.UP * 1.65)
				yaw = lerp_angle(yaw, atan2(-vec.x, -vec.z), dt * 3.1)
				pitch = lerpf(pitch, atan2(vec.y, Vector2(vec.x, vec.z).length()), dt * 3.1)
				if demo > 4.04:
					shoot()
					took_shot = true
		elif demo > 5.78:
			scope = false
			if demo < 6.2 and reload_time <= 0:
				reload_gun()
			walk = Vector2(0, -1)
		if demo > 8.5:
			print("RADIO stage ", stage, " shots ", shots, " mag ", mag, " health ", hp)
			finish_recording()
		return
	if demo > 0.9 and demo < 4.0:
		scope = true
		steady = true
		if demo > 2.95 and not took_shot:
			shoot()
			took_shot = true
	elif demo >= 4.0:
		scope = false
		yaw = lerp_angle(yaw, .99, dt * 1.9)
		walk = Vector2(0, -1)
	if demo > 7.5:
		finish_recording()


func capture():
	for state_ in ["menu", "play", "scope", "pause"]:
		if state_ == "play":
			deploy()
			change("play")
		if state_ == "scope":
			scope = true
			ads = 1.
			cam.fov = 9
		if state_ == "pause":
			change("pause")
		for i in 4:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(
			OS.get_environment("CAPTURE_DIR") + "/" + str(mission) + "-" + state_ + ".png"
		)
	finish_recording()


func check_campaign():
	var failures = input_test()
	failures.append_array(preload("res://check_controls.gd").new().run(self))
	print("INPUT ERRORS ", failures)
	failures.append_array(preload("res://check_weapon.gd").run(self))
	failures.append_array(preload("res://check_patrol.gd").run(self))
	var grid
	var paths = 0
	for n in 25:
		mission = n
		if n > 0:
			setup()
			deploy()
		change("play")
		cam.fov = 9
		ads = 1.
		scope = true
		if n == 0:
			failures.append_array(preload("res://check_audio.gd").run(self))
		if n % 5 == 0:
			failures.append_array(preload("res://check_audio.gd").region(self))
			grid = navigation_grid()
			var density = world.atmosphere.fog_density
			world.focus(1.)
			if world.atmosphere.fog_density >= density:
				failures.append(["zoom", zone])
			world.focus(0.)
			if not is_equal_approx(world.atmosphere.fog_density, density):
				failures.append(["reset", zone])
			var masks = world.surface.get_shader_parameter("contact")
			if not masks or masks.get_width() != 1024:
				failures.append(["contact", zone])
			for eco in [true, false]:
				economy = eco
				quality()
				if (
					world.sun.shadow_enabled == economy
					or world.surface.get_shader_parameter("economy") != eco
				):
					failures.append(["lighting", zone, eco])
			if goal() == "V" and not clear_path(spawn + Vector3.UP * 1.65, target()):
				failures.append(["view", zone])
		var last = cell(spawn)
		var actions = 0
		while state == "play" and actions < 14:
			actions += 1
			if goal() == "A":
				for tick in 54:
					objectives(.1)
				if stage != 0 or not delivery.landed:
					failures.append(["drop", n])
			var t = target()
			var old = stage
			var order = goal()
			var start = world.floor_at(t + Vector3(0, 0, 10))
			if order in ["D", "E", "X", "A", "H"]:
				start = world.floor_at(t + Vector3.BACK)
			var next = cell(start)
			if grid.get_id_path(last, next).is_empty():
				failures.append(["path", n + 1, stage, last, next])
			paths += 1
			last = next
			pos = start
			cam.position = pos + Vector3.UP * 1.65
			cam.look_at(t)
			if order in ["S", "R", "P"]:
				cool = 0
				if mag <= 0:
					mag = 5
				shoot()
			if order in ["X", "H"]:
				for tick in 43:
					objectives(.1)
					if stage != old or state != "play":
						break
			else:
				objectives(1.4)
			if order != "P" and stage == old and state == "play":
				break
		if state != "win":
			failures.append([mission + 1, stage, goal()])
		print("TEST ", n + 1, " ", state, " ", actions, " actions")
		change("menu")
		await get_tree().process_frame
	failures.append_array(preload("res://check_operations.gd").run(self))
	print("PATHS ", paths)
	print("FAILURES ", failures)
	get_tree().quit(0 if failures.is_empty() else 1)


# Shared one-metre occupancy map, expanded by the actor radius.
func navigation_grid(margin = .35):
	var grid = AStarGrid2D.new()
	grid.region = Rect2i(-195, -195, 391, 391)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	for b in world.blocks:
		var low = Vector2i(floori(b.position.x - margin), floori(b.position.z - margin))
		var high = Vector2i(ceili(b.end.x + margin), ceili(b.end.z + margin))
		for x in range(low.x, high.x + 1):
			for z in range(low.y, high.y + 1):
				var v = Vector3(x, world.height(x, z) + .64, z)
				if b.grow(margin).has_point(v) and grid.is_in_bounds(x, z):
					grid.set_point_solid(Vector2i(x, z))
	return grid


func cell(point):
	return Vector2i(roundi(point.x), roundi(point.z))


func input_test():
	var errors = []
	var event = InputEventJoypadButton.new()
	event.pressed = true
	change("menu")
	for pair in [
		[JOY_BUTTON_A, "intro"],
		[JOY_BUTTON_A, "play"],
		[JOY_BUTTON_START, "pause"],
		[JOY_BUTTON_A, "play"]
	]:
		event.button_index = pair[0]
		_input(event)
		if state != pair[1]:
			errors.append(pair)
	event.button_index = JOY_BUTTON_B
	_input(event)
	if not crouch:
		errors.append("B")
	event.button_index = JOY_BUTTON_Y
	_input(event)
	if zoom != 10:
		errors.append("Y")
	mag = 2
	event.button_index = JOY_BUTTON_X
	_input(event)
	if reload_time <= 0:
		errors.append("X")
	var finger = InputEventScreenTouch.new()
	finger.pressed = true
	finger.position = Vector2(120, 320)
	_input(finger)
	var drag = InputEventScreenDrag.new()
	drag.position = Vector2(120, 237)
	_input(drag)
	if walk.y > -.95:
		errors.append("touch stick")
	finger.pressed = false
	_input(finger)
	if walk.length() > 0:
		errors.append("touch release")
	change("menu")
	setup()
	deploy()
	return errors
