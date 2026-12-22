extends SceneTree
## Isolate the opaque airframe in a 512-pixel viewport. Each pair uses
## exactly the same camera. Sample at the four upper transition thresholds.
var view
var cam
var body


func _initialize():
	call_deferred("run")


func silhouette(mesh):
	body.mesh = mesh
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var img = view.get_texture().get_image()
	img.convert(Image.FORMAT_L8)
	return img.get_data()


func run():
	var dir = OS.get_environment("CAPTURE_DIR")
	if not dir.is_absolute_path() or not DirAccess.dir_exists_absolute(dir):
		quit(2)
		return
	var log = FileAccess.open(dir.path_join("Contours.csv"), FileAccess.WRITE)
	log.store_csv_line(
		[
			"Envergure px",
			"Angle",
			"Pixels modèle fin",
			"Pixels modèle réduit",
			"Intersection",
			"Union",
			"Recouvrement %"
		]
	)
	view = SubViewport.new()
	view.size = Vector2i(512, 512)
	view.own_world_3d = true
	root.add_child(view)
	cam = Camera3D.new()
	cam.environment = Environment.new()
	cam.environment.background_mode = Environment.BG_COLOR
	cam.environment.background_color = Color.BLACK
	cam.fov = 12.
	view.add_child(cam)
	body = MeshInstance3D.new()
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	body.material_override = mat
	view.add_child(body)
	var full = load("res://art/liaison.res")
	var medium = load("res://art/liaison_mid.res")
	var far = load("res://art/liaison_far.res")
	var minimum = 100.
	var count = 0
	for px in [125, 156, 315, 403]:
		var radius = 256. * 12.4 / tan(deg_to_rad(cam.fov) * .5) / px
		var angle = 0
		for eye in [
			Vector3(0, 0, -1),
			Vector3(-1, 0, 0),
			Vector3(-1, -.21, -.5),
			Vector3(1, .2, 1),
			Vector3(0, -1, .03),
			Vector3(.4, 1, -.2),
			Vector3(.25, -.22, 1),
			Vector3(-.4, .03, -1)
		]:
			cam.position = eye.normalized() * radius
			cam.look_at(Vector3.ZERO)
			var a = await silhouette(full if px > 200 else medium)
			var b = await silhouette(medium if px > 200 else far)
			var total_a = 0
			var total_b = 0
			var common = 0
			for i in a.size():
				if a[i] >= 128:
					total_a += 1
					if b[i] >= 128:
						common += 1
				if b[i] >= 128:
					total_b += 1
			var union = total_a + total_b - common
			if common < 50 or union > 190000:
				quit(1)
				return
			var overlap = 100. * common / union
			minimum = minf(overlap, minimum)
			log.store_csv_line([px, angle, total_a, total_b, common, union, "%.2f" % overlap])
			angle += 1
			count += 1
	log.close()
	print("OUTLINE ", count, " pairs min IoU ", minimum)
	quit(0 if count == 32 and minimum >= 85. else 1)
