extends "check_courier.gd"
## Render the bearing provided by the map, independently predict where the
## coloured marker should be, then compare its measured position in the PNG.
const DT = 1. / 24.
const OFFSETS = [
	Vector2(-16, -20), Vector2(14, -12), Vector2(21, -28), Vector2(-19, -30), Vector2(-8, -15)
]
var samples
var out
var inputs = preload("res://check_controls.gd").new()


func examine(zone, eco):
	start(zone * 5)
	g.tips = false
	g.economy = eco
	g.quality()
	g.controls.select_device(g, true)
	g.chart.open(g)
	g.chart.cursor = g.chart.flat(g.pos) + OFFSETS[zone]
	g.chart.command(g, "place")
	g.chart.command(g, "resume")
	expect(g.chart.pins.has(g.mission), "place marker")
	var mark = Vector2(g.chart.pins[g.mission])
	var delta = mark - g.chart.flat(g.pos)
	var goal = Vector2.UP.angle_to(delta)
	var wanted = deg_to_rad([0., 68., 135., 208., 281.][zone] + (36. if eco else 0.))
	g.yaw = wanted - goal
	g.pitch = .07
	for i in 16:
		g._process(DT)
	await RenderingServer.frame_post_draw
	var pos = g.hud.buttons["reload"].get_center()
	inputs.finger(g, 6, pos, true)
	inputs.finger(g, 6, pos, false)
	for i in 17:
		g._process(DT)
	await RenderingServer.frame_post_draw
	var dial = g.gun.compass
	expect(g.touch and dial.progress == 1. and dial.personal, "touch pin")
	expect(is_equal_approx(dial.distance, delta.length()), "distance")
	var face = dial.global_transform * Vector3(0, .081, .099)
	var right = dial.global_basis * Vector3(sin(dial.CANT), 0, -cos(dial.CANT))
	var up = dial.global_basis * Vector3(-cos(dial.CANT), 0, -sin(dial.CANT))
	var center = g.cam.unproject_position(face)
	var spot = face + .027 * .414 * (up * cos(wanted) + right * sin(wanted))
	var pixel = g.cam.unproject_position(spot)
	var file = "%02d-%s.png" % [g.mission + 1, "eco" if eco else "normal"]
	expect(root.get_texture().get_image().save_png(out.path_join(file)) == OK, "PNG")
	samples.store_csv_line(
		PackedStringArray(
			[
				file,
				str(roundi(rad_to_deg(dial.heading)) % 360),
				str(roundi(rad_to_deg(goal)) % 360),
				str(roundi(rad_to_deg(wanted))),
				str(roundi(delta.length())),
				str(center.x),
				str(center.y),
				str(pixel.x),
				str(pixel.y)
			]
		)
	)
	g.chart.erase(g)
	g._process(DT)
	expect(not dial.personal and dial.progress == 1., "return to objective")


func run():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	out = OS.get_environment("CAPTURE_DIR")
	if not g.exercise or not DirAccess.dir_exists_absolute(out):
		quit(2)
		return
	samples = FileAccess.open(out.path_join("directions.csv"), FileAccess.WRITE)
	samples.store_line("Vue,Cap,Azimut,Écart,Distance,CentreX,CentreY,PrévuX,PrévuY")
	for zone in 5:
		for eco in [false, true]:
			await examine(zone, eco)
	samples.close()
	print("BEARINGS ", checks, " issues ", issues)
	await g.finish_recording(int(not issues.is_empty()))
