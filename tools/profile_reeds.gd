extends "check_courier.gd"
## Freeze the world only through the actual tactical chart.
var folder


func save_view(key):
	g.hud.queue_redraw()
	await RenderingServer.frame_post_draw
	var image = root.get_texture().get_image()
	expect(
		(
			image.get_size() == Vector2i(1280, 720)
			and image.save_png(folder.path_join(key + ".png")) == OK
		),
		"capture"
	)


func run():
	folder = OS.get_environment("CAPTURE_DIR")
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.exercise or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var csv = FileAccess.open(folder.path_join("beds.csv"), FileAccess.WRITE)
	csv.store_line("Région,Poste,Îlot,X,Z,Distance guidée (m)")
	var last_only = "last" in g.args
	for zone in range(4 if last_only else 0, 5):
		start(zone * 5)
		var c = g.chart
		var r = g.world.reeds
		for k in r.beds.size():
			var p = r.beds[k]
			expect(c.rebuild(g, c.flat(p)), "route")
			csv.store_csv_line(
				[
					g.Campaign.REGIONS[zone],
					str(k / 4 + 1),
					str(1 + k % 4),
					str(p.x),
					str(p.z),
					str(roundi(c.length_m(g)))
				]
			)
		c.pins.clear()
		c.path.clear()
		for eco in [false, true]:
			g.deploy()
			g.change("play")
			g.economy = eco
			g.quality()
			g.tips = false
			g.controls.select_device(g, false, 3)
			var key = "%d-%s-" % [zone, "eco" if eco else "normal"]
			g.crouch = true
			g.yaw = -.135
			g.pitch = -.111
			var offset = Vector3(2.25, 0, 2.4) if zone == 4 else Vector3.BACK * 4.5
			place(r.beds[0] + offset)
			if zone == 4:
				g.yaw = .22
				g.pitch = -.17
			expect(
				g.world.blocks.all(
					func(b): return not b.grow(.27).has_point(g.pos + Vector3.UP * .64)
				),
				"clear approach"
			)
			for n in 14:
				g._process(1. / 24.)
			await save_view(key + "approche")
			place(r.beds[0])
			g.yaw = -.135
			g.pitch = -.05
			for n in 25:
				g._process(1. / 24.)
			expect(r.concealed and not r.seen, "hidden")
			await save_view(key + "abri")
			if eco:
				continue
			var elapsed = g.elapsed
			g.action("map")
			expect(c.active and root.disable_3d, "map")
			c.command(g, "plus")
			c.command(g, "plus")
			c.move_cursor(c.flat(r.beds[1]))
			expect(c.ratio == 4. and c.grass_at(g, c.cursor), "select")
			c.command(g, "place")
			expect(c.pins.has(g.mission) and c.path.size() > 1, "place")
			await save_view(key + "carte")
			c.command(g, "erase")
			c.command(g, "resume")
			expect(not root.disable_3d and g.elapsed == elapsed and r.concealed, "resume")
		print("ZONE ", zone, " checks ", checks, " issues ", issues)
	csv.close()
	print("VIEWS ", 5 if last_only else 25, ", checks ", checks, " issues ", issues)
	await g.finish_recording(0 if issues.is_empty() else 1)
