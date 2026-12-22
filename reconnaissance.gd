extends RefCounted
## A liaison flight reports one sector. The last plot is a snapshot, not a
## reference to the live patrol. Only the campaign stamp survives extraction.
const LOCK = .50
const LIFETIME = 40.
const INK = Color("79291b")
const RED = Color("f98259")
const MINT = Color("9be2d3")
var required = []
var surveyed = []
var contacts = []
var reported = -100.
var sector = -1
var pass_id = -1
var focus = -1
var tracking = 0.


func begin(route):
	required.clear()
	for code in route:
		var site = int(code[1])
		if site not in required:
			required.append(site)
	surveyed.clear()
	contacts.clear()
	reported = -100.
	sector = -1
	pass_id = -1
	release()


func release():
	focus = -1
	tracking = 0.


func complete():
	return not required.is_empty() and surveyed.size() == required.size()


func fresh(g):
	return sector >= 0 and g.elapsed - reported < LIFETIME


func step(g, dt):
	var flight = g.barrage
	if (
		not g.scope
		or g.ads < .99
		or g.cam.fov > 12.
		or flight.aircraft.is_empty()
		or pass_id == flight.salvo
	):
		release()
		return
	# Allow most of the inner disc at either magnification. Keep following
	# the same fuselage when two aircraft cross the field of view.
	var limit = cos(deg_to_rad(g.cam.fov * .35))
	var camera = g.cam
	var forward = -camera.global_basis.z
	for offset in flight.aircraft.size():
		var i = (maxi(0, focus) + offset) % flight.aircraft.size()
		var point = flight.aircraft[i].position
		if camera.position.direction_to(point).dot(forward) < limit:
			continue
		if not g.clear_path(camera.position, point):
			continue
		if i != focus:
			release()
			focus = i
		tracking += dt
		if tracking + .000001 >= LOCK:
			receive(g)
		return
	release()


func receive(g):
	pass_id = g.barrage.salvo
	sector = g.barrage.sector
	if sector not in surveyed:
		surveyed.append(sector)
	reported = g.elapsed
	contacts.clear()
	for guard in g.enemies:
		if guard.alive and guard.site == sector:
			contacts.append(
				[g.chart.flat(guard.body.position), g.chart.flat(guard.body.basis.z).normalized()]
			)
	release()
	g.sound("signal", -13)


func status():
	return "RELEVÉ AÉRIEN    %d / %d" % [surveyed.size(), required.size()]


func strip(h):
	var g = h.g
	var received = fresh(g) and g.elapsed - reported < 2.6
	if g.ads < .74 and g.patrol.status != g.patrol.ROUTINE:
		return
	var approaching = g.barrage.start >= 0. and g.elapsed - g.barrage.start < 1.6
	if not received and tracking == 0.:
		if not approaching or g.scope or g.barrage.sector in surveyed:
			return
		if g.cam.is_position_behind(g.barrage.aircraft[0].position):
			return
		var p = g.cam.unproject_position(g.barrage.aircraft[0].position)
		if not Rect2(0, 0, h.w, h.h).has_point(p):
			return
	var origin = Vector2(h.c.x - 148, 82)
	var text = "Suivez un avion à la lunette   •   0,5 s"
	var tint = h.WHITE
	if received:
		text = (
			"CARTE   •   GARDES  %d     /     RELEVÉ  %d SUR %d"
			% [contacts.size(), surveyed.size(), required.size()]
		)
		tint = MINT
	elif tracking > 0.:
		text = "L I A I S O N    A I R – S O L"
		tint = h.GOLD
	h.draw_rect(Rect2(origin, Vector2(296, 40)), h.PANEL)
	h.label(text, h.c.x, origin.y + 26, 18, tint, 1)
	h.draw_rect(
		Rect2(origin.x, origin.y + 38, 296 * (tracking / LOCK if tracking > 0. else 1.), 3), tint
	)


func plot(h, frame, corners):
	var chart = h.g.chart
	for contact in contacts:
		var at = chart.screen(h, contact[0])
		if not frame.has_point(at):
			continue
		var fan = PackedVector2Array([at])
		for i in 13:
			fan.append(at + contact[1].rotated((i - 6) * .116) * chart.ratio * 16.)
		for area in Geometry2D.intersect_polygons(fan, corners):
			if area.size() > 2:
				h.draw_colored_polygon(area, Color(INK, .34))
		h.draw_circle(at, 8, h.WHITE)
		h.draw_circle(at, 6, INK)
		h.line(at, at + contact[1] * 15., INK, 3.)
