extends RefCounted
## One local irradiance volume. XZ slices are stacked from valley floor to sky.
const SIZE = 384
const LEVELS = 24
const POWER = [.39, .185, .52, .34, .45]
var screen: MeshInstance3D
var paint: ShaderMaterial
var motes: MultiMeshInstance3D
var flecks: ShaderMaterial
var volume: ImageTexture3D
var region = -1
var focus = 0.


func make(world):
	region = world.zone
	if DisplayServer.get_name() == "headless":
		return
	var triangle = ArrayMesh.new()
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array(
		[Vector3(-1, -1, 0), Vector3(3, -1, 0), Vector3(-1, 3, 0)]
	)
	triangle.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	screen = MeshInstance3D.new()
	screen.mesh = triangle
	screen.visible = false
	screen.ignore_occlusion_culling = true
	screen.custom_aabb = AABB(Vector3(-512, -256, -512), Vector3(1024, 512, 1024))
	screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	paint = ShaderMaterial.new()
	paint.shader = preload("res://valley_light.gdshader")
	paint.render_priority = -90
	world.weather.apply(paint)
	paint.set_shader_parameter("mist", preload("res://art/relief/haze.png"))
	paint.set_shader_parameter("day", world.sun.light_color)
	paint.set_shader_parameter(
		"shade", Color(["314359", "677693", "293948", "253453", "362638"][region])
	)
	paint.set_shader_parameter("strength", POWER[region])
	screen.material_override = paint
	world.add_child(screen)
	make_air(world)


func make_air(world):
	var batch = MultiMesh.new()
	batch.mesh = QuadMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_custom_data = true
	batch.instance_count = [480, 540, 198, 330, 450][region]
	var rng = RandomNumberGenerator.new()
	rng.seed = 27413 + region
	for i in batch.instance_count:
		batch.set_instance_transform(i, Transform3D.IDENTITY)
		batch.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	motes = MultiMeshInstance3D.new()
	motes.multimesh = batch
	motes.custom_aabb = screen.custom_aabb
	motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	motes.visible = false
	flecks = ShaderMaterial.new()
	flecks.shader = preload("res://airborne.gdshader")
	flecks.render_priority = 2
	flecks.set_shader_parameter("kind", region)
	flecks.set_shader_parameter(
		"colour", Color(["ffeab1", "ffe4ac", "d99352", "edf9ff", "aea195"][region])
	)
	flecks.set_shader_parameter("size_m", [.028, .024, .152, .032, .042][region])
	var wind = world.weather.WIND[region]
	flecks.set_shader_parameter(
		"flow", Vector3(wind.x * .083, [-.13, -.28, -1.06, -.54, .64][region], wind.y * .083)
	)
	motes.material_override = flecks
	world.add_child(motes)


func update(seconds):
	if flecks and motes.visible:
		flecks.set_shader_parameter("seconds", seconds)


func quality(eco):
	if not screen:
		return
	screen.visible = false
	motes.visible = false
	if eco:
		flecks.set_shader_parameter("irradiance", null)
		paint.set_shader_parameter("irradiance", null)
		volume = null
		return
	if not volume:
		var sheet = load("res://art/relief/light_%d.res" % region)
		var slices: Array[Image] = []
		for i in LEVELS:
			slices.append(sheet.get_region(Rect2i(0, i * SIZE, SIZE, SIZE)))
		var tex = ImageTexture3D.new()
		if tex.create(Image.FORMAT_R8, SIZE, SIZE, LEVELS, false, slices) != OK:
			return
		volume = tex
		paint.set_shader_parameter("irradiance", volume)
		flecks.set_shader_parameter("irradiance", volume)
	motes.visible = true
	screen.visible = true


func set_focus(value):
	focus = value
	if paint:
		paint.set_shader_parameter("focus", focus)
		flecks.set_shader_parameter("focus", focus)
