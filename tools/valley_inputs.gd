extends "check_courier.gd"


## Offline bake inputs, before runtime visibility and density changes.
func run():
	var folder = OS.get_environment("CAPTURE_DIR")
	if not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	for z in 5:
		var w = preload("res://world.gd").new()
		root.add_child(w)
		w.make(z)
		var light = w.weather.solar
		var boxes = []
		for box in w.blocks:
			if box.size.y > 1.:
				var p = box.position
				var q = box.end
				boxes.append([p.x, p.y, p.z, q.x, q.y, q.z])
		var forest = []
		for bin in w.grove.bins.values():
			for item in bin:
				var t = item[0]
				var p = t.origin
				var h = t.basis.y.length()
				forest.append([p.x, p.y, p.z, h, t.basis.x.length()])
		var meta = FileAccess.open(folder.path_join("region%d.json" % z), FileAccess.WRITE)
		meta.store_string(
			JSON.stringify({"sun": [light.x, light.y, light.z], "forest": forest, "blocks": boxes})
		)
		meta.close()
		var height = FileAccess.open(folder.path_join("heights%d.bin" % z), FileAccess.WRITE)
		var row = PackedFloat32Array()
		row.resize(256)
		for j in 256:
			for i in 256:
				row[i] = w.height(i * 2. - 255., j * 2. - 255.)
			height.store_buffer(row.to_byte_array())
		height.close()
		print(z, " canopy ", forest.size(), " structures ", boxes.size(), " source ", light)
		w.queue_free()
		await process_frame
	quit(0)
