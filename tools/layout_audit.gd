extends SceneTree


## Compare serialized collision volumes across builds, independently of the renderer.
func _initialize():
	call_deferred("run")


func run():
	var folder = OS.get_environment("CAPTURE_DIR")
	if folder.is_empty():
		quit(2)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	var file = FileAccess.open(folder.path_join("layout.bin"), FileAccess.WRITE)
	for zone in 5:
		g.change("menu")
		g.mission = zone * 5
		g.setup()
		file.store_var(g.world.blocks)
		print("LAYOUT ", zone, " ", g.world.blocks.size())
	file.close()
	await g.finish_recording()
