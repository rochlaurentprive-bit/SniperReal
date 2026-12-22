extends SceneTree
## Isolate the vegetation shaders from moving clouds, particles and the HUD.
## Same meshes, materials, viewport and angle for all four states per region.
var issues = []
var directory
var eye = Vector3(0, 4., 14.)


class Stand:
	extends Node3D
	var zone = 0

	func floor_at(p):
		return Vector3(p.x, 0., p.z)


func _initialize():
	call_deferred("run")


func sample(zone, name):
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var picture = root.get_texture().get_image()
	if picture.save_png(directory.path_join("%d-%s.png" % [zone, name])) != OK:
		issues.append([zone, "save"])
	return picture.get_data()


func run():
	directory = OS.get_environment("CAPTURE_DIR")
	if not DirAccess.dir_exists_absolute(directory) or DisplayServer.get_name() == "headless":
		quit(2)
		return
	var cam = Camera3D.new()
	root.add_child(cam)
	cam.position = eye
	cam.fov = 38.
	var sun = DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation_degrees = Vector3(-32., -34., 0.)
	sun.light_energy = 2.
	var weather = load("res://weather.gd").new()
	for zone in 5:
		var stand = Stand.new()
		root.add_child(stand)
		stand.zone = zone
		var grove = load("res://grove.gd").new()
		var file = [
			"tree_small_02",
			"pine_tree_01_solo",
			"fir_tree_01_solo",
			"fir_tree_01_solo",
			"tree_small_02"
		][zone]
		var m = StandardMaterial3D.new()
		m.albedo_texture = load("res://art/" + file + ".png")
		m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		m.alpha_scissor_threshold = .43
		var mult = MultiMesh.new()
		mult.transform_format = MultiMesh.TRANSFORM_3D
		mult.mesh = QuadMesh.new()
		mult.instance_count = 3
		var trees = []
		for i in 3:
			var h = 7. + .45 * i
			var t = Transform3D(
				Basis.from_scale(Vector3.ONE * h), Vector3((i - 1) * 5., h * .46, 0)
			)
			mult.set_instance_transform(i, t)
			trees.append(t)
		var crowns = MultiMeshInstance3D.new()
		crowns.multimesh = mult
		crowns.material_override = grove.paint(m, zone)
		stand.add_child(crowns)
		grove.register(trees, "small" in file, stand)
		grove.finish(stand)
		grove.detail(eye, false)
		weather.region = zone
		weather.reset()
		weather.simple = false
		weather.update(0., eye)
		var first = await sample(zone, "start")
		weather.update(.87, eye)
		var gust = await sample(zone, "gust")
		weather.update(0., eye)
		var frozen = await sample(zone, "pause")
		weather.simple = true
		weather.update(.87, eye)
		var eco = await sample(zone, "eco")
		weather.update(5., eye)
		var steady = await sample(zone, "steady")
		if first == gust or gust != frozen or eco != steady:
			issues.append([zone, "motion"])
		stand.free()
	print("GUST 25 frames issues ", issues)
	quit(0 if issues.is_empty() else 1)
