extends SceneTree


## Store one compressed CPU image per region. No GPU or third-party loader required.
func _initialize():
	var base = OS.get_environment("CAPTURE_DIR")
	for region in 5:
		var data = FileAccess.get_file_as_bytes(base.path_join("light%d.bin" % region))
		if data.size() != 384 * 384 * 24:
			quit(2)
			return
		var image = Image.create_from_data(384, 384 * 24, false, Image.FORMAT_R8, data)
		var path = "res://art/relief/light_%d.res" % region
		if (
			ResourceSaver.save(image, path, ResourceSaver.FLAG_COMPRESS) != OK
			or load(path).get_data() != data
		):
			quit(3)
			return
		print("VOLUME ", region, " ", data.size())
	quit(0)
