extends SceneTree


## Bake terrain data outside the game. Capture batches before renderer submission.
class Survey:
	extends "res://world.gd"
	var trees = []

	func batch(mesh, m, transforms, shadows = true):
		if mesh is QuadMesh and shadows:
			for t in transforms:
				if t.basis.y.length() > 3.:
					trees.append(
						[
							t.origin.x,
							t.origin.z,
							t.basis.y.length(),
							not "tree_small" in m.albedo_texture.resource_path
						]
					)


func _initialize():
	run.call_deferred()


func run():
	var dest = OS.get_environment("CAPTURE_DIR")
	if not dest.is_absolute_path() or not DirAccess.dir_exists_absolute(dest):
		quit(2)
		return
	for zone in 5:
		var world = Survey.new()
		root.add_child(world)
		world.make(zone)
		var buildings = []
		for b in world.blocks:
			buildings.append([b.position.x, b.position.z, b.size.x, b.size.z, b.size.y])
		var terrain = []
		for y in 391:
			var row = []
			for x in 391:
				row.append(snappedf(world.height(x - 195, y - 195), .001))
			terrain.append(row)
		var bends = []
		for i in 391:
			bends.append(world.bend(i - 195))
		var file = FileAccess.open(dest.path_join("zone%d.json" % zone), FileAccess.WRITE)
		file.store_string(JSON.stringify([buildings, world.trees, terrain, bends]))
		file.close()
		print(zone, " buildings ", buildings.size(), " trees ", world.trees.size())
		world.free()
		await process_frame
	quit()
