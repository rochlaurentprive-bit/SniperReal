extends "escort_run.gd"
## Repeat the complete mission 02. At extraction, look out twice while the
## courier catches up. Switch input with a real touch, then a stick event.
var events = preload("res://check_controls.gd").new()


func drive(n):
	if n < 458 or n > 543:
		super.drive(n)
		return
	if n == 458:
		pad(JOY_BUTTON_DPAD_LEFT)
	if n == 490:
		events.finger(g, 5, Vector2(665, 365), true)
		events.finger(g, 5, Vector2(665, 365), false)
	if n == 495:
		var p = Vector2(395, 501)
		if not "dry" in g.args:
			if not g.hud.buttons.has("lean_right"):
				issues.append("missing button")
				return
			p = g.hud.buttons["lean_right"].get_center()
		else:
			g.hud.buttons["lean_right"] = Rect2(p - Vector2.ONE * 30., Vector2.ONE * 60.)
		events.finger(g, 6, p, true)
		events.finger(g, 6, p, false)
	if n == 532:
		var axis = InputEventJoypadMotion.new()
		axis.axis = JOY_AXIS_RIGHT_X
		axis.axis_value = .56
		axis.device = 3
		g._input(axis)
	if not g.touch:
		g.walk = g.controls.poll(g, 1. / 24., Vector2.ZERO, Vector2.ZERO, 0., 0., false, false)
	var l = g.controls.lean
	if n in [480, 490, 518, 532]:
		print("SWITCH ", n, " touch ", g.touch, " lean ", l.amount, " shots ", g.shots)
		if (n == 480 and l.amount > -.99) or (n == 518 and l.amount < .99):
			issues.append(["lean", n])
		if (n in [490, 532] and l.active()) or (g.touch != (n in [490, 518])) or g.shots != 3:
			issues.append(["handoff", n])
