extends RefCounted
## The region owns the wind phase. Do not use shader TIME, which runs in pause.
const CLOUDS = preload("res://art/relief/stratus.png")
const DECK = [
	Vector4(420, 1. / 3550., .53, .29),
	Vector4(880, 1. / 5210., .68, .25),
	Vector4(335, 1. / 3250., .50, .26),
	Vector4(580, 1. / 4270., .45, .20),
	Vector4(410, 1. / 4180., .56, .29)
]
const WIND = [
	Vector2(11., 3.), Vector2(-14., 7.), Vector2(6., -4.), Vector2(-9., -3.), Vector2(14., 2.)
]
const ORIGIN = [
	Vector2(.87, .30), Vector2(.20, .85), Vector2(.38, .61), Vector2(.68, .27), Vector2(.24, .33)
]
var offset = Vector2.ZERO
var gust_phase = 0.
var seconds = 0.
var region = 0
var solar = Vector3.UP
var panorama
var alignment = Vector2.ZERO
var material = ShaderMaterial.new()
var simple = false


func reset():
	offset = ORIGIN[region]
	seconds = 0.
	gust_phase = 0.


func configure(world):
	region = world.zone
	reset()
	solar = world.sun.transform.basis.z.normalized()
	var profile = world.scenery.LIGHTS[region]
	panorama = load("res://art/" + world.SKIES[region] + "_puresky.jpg")
	var yaw = atan2(solar.x, -solar.z) - deg_to_rad(profile[8].x)
	material.shader = preload("res://vault.gdshader")
	apply(material)
	material.set_shader_parameter("panorama", panorama)
	alignment = Vector2(yaw, deg_to_rad(profile[8].y - profile[0]))
	material.set_shader_parameter("alignment", alignment)
	material.set_shader_parameter("horizon", Color(profile[6]))
	material.set_shader_parameter("warm", Color(profile[2]))
	material.set_shader_parameter(
		"shadow_tone", Color(["515570", "5b7097", "505965", "434e61", "533d52"][region])
	)
	material.set_shader_parameter("glow", [.83, .61, .49, .33, 1.08][region])
	world.sky.sky_material = material
	update(0., Vector3.ZERO)


func apply(target):
	target.set_shader_parameter("solar", solar)
	target.set_shader_parameter("cloud_map", CLOUDS)
	target.set_shader_parameter("deck", DECK[region])


func quality(eco):
	simple = eco
	material.set_shader_parameter("economy", eco)


func update(dt, eye):
	if not simple:
		seconds = fposmod(seconds + dt, 256.)
		gust_phase = fposmod(gust_phase + dt * (.67 + WIND[region].length() * .042), TAU)
		offset = (offset + WIND[region] * DECK[region].y * dt).posmod(1.)
	RenderingServer.global_shader_parameter_set(
		"front_motion", Vector4(offset.x, offset.y, eye.x, eye.z)
	)
	RenderingServer.global_shader_parameter_set("front_height", eye.y)
	var dir = WIND[region].normalized()
	var power = minf(1.25, WIND[region].length() / 12.)
	RenderingServer.global_shader_parameter_set(
		"front_wind", Vector4(dir.x, dir.y, gust_phase, 0. if simple else power)
	)
