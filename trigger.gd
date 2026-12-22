extends RefCounted
## Optional two-stage trigger. No access to targets or enemy positions.
const TAKE_UP = .23
const BREAK = .82
const RESET = .14
const CANCEL = 94.
var owner = -1
var start = Vector2.ZERO
var travel = 0.
var pressure = 0.
var canceled = false
var pending = false
var staged = false


func reset():
	owner = -1
	travel = 0.
	pressure = 0.
	canceled = false
	pending = false
	staged = false


func ready(g):
	return (
		g.state == "play"
		and g.scope
		and g.cool <= 0.
		and g.reload_time <= 0.
		and not g.reload_pending
		and not g.lure.busy()
	)


func fine():
	return (owner >= 0 or staged) and not canceled


func begin(g, e):
	if owner >= 0 or pending or not ready(g):
		return
	owner = e.index
	start = e.position
	canceled = false
	travel = 0.


func track(g, p):
	travel = clampf((p.y - start.y) / (CANCEL * g.controls.option(5)), 0., 1.)
	if travel >= 1. or not ready(g):
		canceled = true


func release(g, e):
	if owner != e.index:
		return
	track(g, e.position)
	var fire = not e.canceled and not canceled and g.touch
	reset()
	pending = fire


func pad(g, rt):
	# Releasing LT while RT is still squeezed disarms both stages. Otherwise
	# crossing into hip fire could turn a half press into an unintended shot.
	var ctrl = g.controls
	pressure = clampf(rt, 0., 1.)
	if pressure < RESET:
		staged = false
		ctrl.armed = true
		return
	if staged and not ready(g):
		ctrl.armed = false
		staged = false
	if not ctrl.armed:
		return
	if not g.scope:
		if pressure > .44:
			ctrl.armed = false
			g.shoot()
		return
	if pressure >= TAKE_UP:
		if not ready(g):
			ctrl.armed = false
			return
		staged = true
	if staged and pressure >= BREAK:
		pending = true
		ctrl.armed = false
		staged = false


func commit(g):
	# Resolve after the final drag or stick movement has reached the camera.
	if pending:
		pending = false
		if ready(g):
			g.shoot()


func draw(h):
	var g = h.g
	if not g.scope or g.ads < .74 or (not g.touch and g.pad < 0):
		return
	var x = 24. if g.album.shown > 0. else h.w - 301.
	var y = 169.
	var amber = Color("efc17d")
	var mint = Color("9be2d3")
	var tint = Color("ff9775") if canceled else (mint if fine() else amber)
	var gain = roundi(100 * g.controls.option(8))
	var title = "VISÉE FINE    %d %%" % gain if fine() else "DÉTENTE PROGRESSIVE"
	var detail = "RT à mi-course pour affiner"
	var fraction = pressure
	if g.touch:
		detail = "Maintenir Tir pour ajuster"
		fraction = travel
		if owner >= 0:
			detail = "Relâcher pour tirer    •    ↓ Annuler"
		if canceled:
			title = "TIR ANNULÉ"
			detail = "Relever le doigt"
			fraction = 1.
	elif staged:
		detail = "RT à fond pour tirer"
	elif not g.controls.armed and pressure > RESET:
		detail = "Relâcher RT"
	h.draw_rect(Rect2(x, y, 273, 75), Color("091419e0"))
	h.draw_rect(Rect2(x, y, 3, 75), tint)
	h.label(title, x + 14, y + 24, 19, tint)
	h.label(detail, x + 14, y + 48, 16, h.WHITE)
	var bar = Vector2(x + 14., y + 60.)
	h.draw_rect(Rect2(bar, Vector2(243, 4)), Color("52605e"))
	h.draw_rect(Rect2(bar, Vector2(243 * fraction, 4)), tint)
	if not g.touch:
		for limit in [TAKE_UP, BREAK]:
			h.draw_rect(Rect2(bar + Vector2(243 * limit, -3), Vector2(2, 10)), h.WHITE)
	if fine():
		for rotation in [0., PI]:
			h.draw_arc(h.c, 47., rotation - .36, rotation + .36, 22, mint, 2., true)
