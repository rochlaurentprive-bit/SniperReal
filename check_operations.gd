extends RefCounted
const Book = preload("res://service_record.gd")


static func check_records(g, errors):
	var data = ConfigFile.new()
	data.set_value("campagne", "missions", [0, 3, 4])
	data.set_value("campagne", "next", 1)
	data.set_value("jeu", "eco", true)
	g.read_progress(data)
	if (
		g.cleared != [0, 3, 4]
		or g.mission != 1
		or not g.record.best.is_empty()
		or g.record.count() != 0
	):
		errors.append("legacy")
	g.mission = 0
	g.record.begin()
	g.record.complete(0, 48.6, 2, 1)
	if g.record.last != 1 or not g.record.new_best:
		errors.append("first award")
	g.record.begin()
	g.record.wounded = true
	g.record.complete(0, 52., 1, 0)
	if g.record.last != 2 or g.record.new_best or g.record.count() != 2:
		errors.append("separate runs")
	g.store_progress(data)
	var file = ConfigFile.new()
	if file.parse(data.encode_to_text()) != OK:
		errors.append("save syntax")
	g.record = Book.new()
	g.read_progress(file)
	if (
		g.record.count() != 2
		or not is_equal_approx(g.record.best.get(0, 0.), 48.6)
		or not file.get_value("jeu", "eco", false)
	):
		errors.append("roundtrip")
	if Book.next_open(24, [0, 1, 24]) != 2 or Book.next_open(11, range(25)) != 11:
		errors.append("next incomplete")
	var test = Book.new()
	for i in 25:
		test.begin()
		test.complete(i, 35., 0, 0)
		if test.last != 3:
			errors.append(["awards", i])
		test.begin()
		test.misses = 1
		test.wounded = true
		test.complete(i, 600., 12, 5)
		if test.last != 0 or test.best[i] != 35.:
			errors.append(["replay", i])
	if test.count() != 50:
		errors.append("total")


static func run(g):
	var errors = []
	if g.cleared.size() != 25 or g.record.best.size() != 25:
		errors.append("campaign incomplete")
	check_records(g, errors)
	var samples = 0
	for index in [3, 5, 13, 18, 23]:
		g.change("menu")
		g.mission = index
		g.setup()
		g.deploy()
		g.change("play")
		var drop = g.delivery
		var prior = drop.load_box.position.y
		g.pos = drop.position
		g.cam.position = g.pos + Vector3.UP * 1.65
		for i in 51:
			g.objectives(.1)
			var p = drop.position + drop.load_box.position
			if (
				g.stage != 0
				or drop.load_box.position.y > prior
				or p.y < g.world.height(p.x, p.z) - .02
			):
				errors.append(["descent", index, i])
				break
			for block in g.world.blocks:
				if block.grow(.75).has_point(p + Vector3.UP * .53):
					errors.append(["blocked", index, i])
					break
			prior = drop.load_box.position.y
			samples += 1
		g.change("pause")
		var at = drop.clock
		g.testing = false
		g._process(.1)
		g.testing = true
		g.change("play")
		if drop.clock != at:
			errors.append(["pause", index])
		g.objectives(.1)
		g.objectives(.1)
		if g.stage != 1 or not drop.picked or drop.load_box.visible or g.reserve != 35:
			errors.append(["pickup", index])
		g.action("restart")
		if g.delivery.clock != 0. or g.delivery.picked or g.reserve != 30 or g.stage != 0:
			errors.append(["restart", index])
	g.change("menu")
	g.mission = 2
	g.setup()
	g.deploy()
	g.change("play")
	var post = g.receiver.position
	g.pos = post + Vector3.BACK
	g.cam.position = g.pos + Vector3.UP * 1.65
	for i in 25:
		g.objectives(.1)
	if g.stage != 0 or g.hold_time < 2.4:
		errors.append("receiver early")
	g.pos += Vector3.BACK * 6.
	g.cam.position = g.pos + Vector3.UP * 1.65
	g.objectives(.1)
	if g.hold_time != 0.:
		errors.append("receiver range")
	g.pos = post + Vector3.BACK
	g.cam.position = g.pos + Vector3.UP * 1.65
	for i in 35:
		g.objectives(.1)
	if g.stage != 1 or g.goal() != "R":
		errors.append("receiver restart")
	g.change("menu")
	g.mission = 1
	g.setup()
	g.deploy()
	g.change("play")
	g.stage = g.route.size() - 1
	g.pos = g.world.floor_at(g.target())
	g.cam.position = g.pos + Vector3.UP * 1.65
	for i in 36:
		g.objectives(.1)
	for mode in [g.patrol.CONTACT, g.patrol.CURIOUS]:
		g.patrol.status = mode
		g.objectives(.1)
		if g.hold_time != 0. or g.state != "play":
			errors.append("reveal")
	g.patrol.status = g.patrol.SEARCH
	for i in 40:
		if g.state == "play":
			g.objectives(.1)
	if g.state != "win":
		errors.append("quiet exit")
	print("OPERATIONS awards 50, descent samples ", samples, " errors ", errors)
	return errors
