extends RefCounted
## View only delivered letters. Browsing another front doesn't load its level,
## edit the save or change the current mission / selected insertion.
const Room = preload("res://postroom.gd")
var room
var page = 0
var age = 0.


func close(g):
	if room:
		room.clear()
		room = null
		g.hud.buttons.clear()


func open(g, number):
	if g.state != "menu" or g.record.letters.is_empty():
		return
	close(g)
	page = posmod(number, g.record.letters.size())
	age = 0.
	room = Room.new()
	room.build(g, g.record.letters[page])
	room.sample(g, 0.)
	g.hud.buttons.clear()


func command(g, key):
	match key:
		"back", "letters", "album":
			close(g)
		"prev", "next":
			if g.record.letters.size() > 1:
				open(g, page + (-1 if key == "prev" else 1))
		"rewatch":
			open(g, page)
		"accept", "passage":
			var next = room.next
			if g.dispatch.allowed(g, next):
				close(g)
				g.mission = next
				g.dispatch.selected = next
				g.setup()
				g.deploy()


func tick(g, dt):
	age += dt
	room.sample(g, age)


func draw(h):
	var g = h.g
	var count = g.record.letters.size()
	var bar = roundf(.115 * h.h)
	for y in [0., h.h - bar]:
		h.draw_rect(Rect2(0, y, h.w, bar), h.INK)
	var pad = not g.touch and g.pad >= 0
	var exit_label = "" if g.touch else ("B    " if pad else "ÉCHAP    ")
	var replay_label = "" if g.touch else ("Y    " if pad else "R    ")
	h.label("DÉPÊCHES    /    %02d SUR %02d" % [page + 1, count], 42, bar * .5 + 8, 22, h.GOLD)
	h.label(
		g.Campaign.REGIONS[room.zone].to_upper() + "    /    " + g.Campaign.DATES[room.zone],
		h.c.x,
		bar * .5 + 8,
		21,
		h.WHITE,
		1
	)
	h.button("back", exit_label + "RETOUR", h.w - 250, bar * .5 - 28, 208, 56)
	var y = h.h - bar * .5
	if count > 1:
		h.button("prev", "‹", 42, y - 28, 83, 56)
		h.button("next", "›", 140, y - 28, 83, 56)
	h.button("rewatch", replay_label + "REVOIR", 244 if count > 1 else 42, y - 28, 174, 56)
	h.label(g.Campaign.NAMES[room.next], h.c.x + 10, y + 8, 22, h.WHITE, 1)
	var launch = "" if g.touch else ("A    " if pad else "ENTRÉE    ")
	h.button(
		"passage",
		launch + "DÉPART BIS   •   %02d" % (room.next + 1),
		h.w - 378,
		y - 28,
		336,
		56,
		true
	)
