extends Node3D
const PARTS = {
	"barrel": preload("res://art/weapon/barrel.res"),
	"support": preload("res://art/weapon/support.res"),
	"grip": preload("res://art/weapon/grip.res"),
	"cuff": preload("res://art/weapon/cuff.res"),
	"action": preload("res://art/weapon/action.res"),
	"round": preload("res://art/weapon/round.res"),
	"spent": preload("res://art/weapon/spent.res"),
}
const LIGHT = {
	"barrel": preload("res://art/weapon/eco_barrel.res"),
	"support": preload("res://art/weapon/eco_support.res"),
	"grip": preload("res://art/weapon/eco_grip.res"),
	"cuff": preload("res://art/weapon/eco_cuff.res"),
	"action": preload("res://art/weapon/eco_action.res"),
	"round": preload("res://art/weapon/eco_round.res"),
	"spent": preload("res://art/weapon/eco_spent.res"),
}
const CYCLE = 1.16
const READY = .67
const FEED = .68
const SEAT = .43
const SHUT = .64
const PINCH = Vector3(-.004, -.018, -.020)
const LEVER = Vector3(.087, -.019, 0)
var action
var glove
var sleeve
var round_in
var spent
var direction = Vector2.ZERO
var stride = 0.
var pace = 0.
var offset = Vector2.ZERO
var flash

var paint = ShaderMaterial.new()
var chamber
var ammo = 5
var launch = Transform3D.IDENTITY
var launched = false
var gesture = Vector4.ZERO
var plume = MeshInstance3D.new()
var vapour = ShaderMaterial.new()
var ignition = -1.


func quality(economy):
	# Switch without replacing the moving nodes or restarting an animation.
	for n in get_children():
		if n.has_meta("part"):
			var key = n.get_meta("part")
			n.mesh = LIGHT[key] if economy else PARTS[key]
	paint.set_shader_parameter("simple", economy)
	vapour.set_shader_parameter("simple", economy)


func make_plume():
	var surface = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for layer in range(4, -1, -1):
		for p in [
			Vector2(-1, -1),
			Vector2(-1, 1),
			Vector2(1, 1),
			Vector2(-1, -1),
			Vector2(1, 1),
			Vector2(1, -1)
		]:
			surface.set_uv(p * .5 + Vector2.ONE * .5)
			surface.add_vertex(Vector3(p.x, p.y, layer))
	plume.mesh = surface.commit()
	vapour.shader = preload("res://smoke.gdshader")
	vapour.set_shader_parameter("field", preload("res://art/weapon/patina.res"))
	plume.material_override = vapour
	plume.custom_aabb = AABB(Vector3(-1, -1, -1.2), Vector3(2, 2, 1.7))
	plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plume.top_level = true
	add_child(plume)


func fumes(t):
	if t <= 0.:
		ignition = -1.
		plume.hide()
		return
	if ignition < 0.:
		ignition = t
		plume.global_transform = (
			global_transform * Transform3D(Basis.IDENTITY, Vector3(0, 0, -.985))
		)
	var age = t - ignition
	plume.visible = age < .96
	if plume.visible:
		vapour.set_shader_parameter("age", age)


func attach(part):
	var n = MeshInstance3D.new()
	n.set_meta("part", part)
	n.mesh = PARTS[part]
	n.material_override = paint
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Reserve room for the extended fingertips in the vertex shader.
	if part == "grip":
		n.extra_cull_margin = .078
	add_child(n)
	return n


func _init(model):
	paint.shader = preload("res://lens.gdshader")
	paint.set_shader_parameter("grain", preload("res://art/weapon/patina.res"))
	paint.set_shader_parameter("steel", preload("res://art/metal_plate.jpg"))
	paint.set_shader_parameter("sky_map", model.w.sky.sky_material.panorama)
	paint.set_shader_parameter("sky_angle", model.w.atmosphere.sky_rotation.y)
	attach("barrel")
	attach("support")
	action = attach("action")
	glove = attach("grip")
	sleeve = attach("cuff")
	round_in = attach("round")
	chamber = attach("round")
	spent = attach("spent")
	spent.top_level = true
	make_plume()
	flash = OmniLight3D.new()
	flash.position = Vector3(0, 0, -1.)
	flash.omni_range = 2.2
	flash.light_color = Color("ffb46b")
	add_child(flash)
	reset()


func reset():
	direction = Vector2.ZERO
	stride = 0.
	pace = 0.
	offset = Vector2.ZERO
	pose(0., 0., 0., 0., 0., 0., 0.)


func follow(dt, delta, speed):
	stride = fmod(stride + dt * speed * PI / 1.64, TAU)
	pace = lerpf(pace, speed / 3.65, 1. - exp(-dt * 11.))
	direction = direction.lerp(delta.limit_length(.1), 1. - exp(-dt * 15.))
	offset = Vector2(sin(stride) * .008, cos(2. * stride) * .005) * pace + direction * .16


# In both sequences the hand reaches the knob before the bolt starts
# rotating. Fall back to the stock only after the action has closed.
func pose(clock, kick, ads, cool, loading, remaining, total):
	var t = CYCLE - cool if cool > 0. else 0.
	var f = loading if total > 0. else t
	var tail = remaining if total > 0. else cool
	var cycle = smoothstep(.07, .35, f) * smoothstep(0., .29, tail)
	var raise_handle = smoothstep(.29, .44, f) * smoothstep(.20, .36, tail)
	var pull = smoothstep(.42, .57, f) * smoothstep(.35, .50, tail)
	var reach = smoothstep(.10, .29, f) * smoothstep(.045, .20, tail)
	var load_pose = cycle if total > 0. else 0.
	var bob = Vector3(offset.x + sin(clock * 1.9) * .002, offset.y + sin(clock * 2.5) * .002, 0)
	var base = Vector3(.055, -.168, -.384) + bob + Vector3(0, .008, .045) * kick
	var turn = Vector3(.064 + .095 * kick, .081, -.107 + offset.x * 2. + .039 * kick)
	base = base.lerp(Vector3(-.052, -.131, -.416) + bob, cycle)
	turn = turn.lerp(Vector3(.052, -.136, .23), cycle)
	base = base.lerp(Vector3(-.094, -.122, -.493) + bob, load_pose)
	turn = turn.lerp(Vector3(.026, -.63, .48), load_pose)
	position = base.lerp(Vector3(0, -.082, -.119), ads)
	rotation = turn.lerp(Vector3.ZERO, ads)
	action.rotation.z = raise_handle * .79
	action.position = Vector3(0, 0, -.033 + .094 * pull)
	var home = Vector3(.034, -.055, .038)
	var knob = action.position + action.basis * LEVER
	var palm = home.lerp(knob, reach)
	palm += Vector3(.051, .041, .02) * sin(PI * reach)
	var rot = Vector3(.12, .53, -1.02).lerp(Vector3(.33, .51, -.56), reach)
	# Fingers open on approach, close around the knob, then pinch
	# the rim of the incoming round during each individual feed.
	var spread = sin(PI * reach)
	var pinch = 0.
	var thumb = spread
	round_in.visible = false
	if total > 0.:
		var lift = smoothstep(.57, READY + .05, f) * smoothstep(.46, SHUT + .02, tail)
		var loop = fmod(maxf(f - READY, 0.), FEED)
		var place = smoothstep(.055, .36, loop) * (1. - smoothstep(SEAT, .66, loop))
		var high = Vector3(.222, -.247, .075)
		var seat = smoothstep(.33, SEAT, loop)
		var release = smoothstep(.398, .49, loop) * (1. - smoothstep(.505, .626, loop))
		pinch = lift * (1. - release)
		spread = maxf(spread, lift * release * .92 + sin(PI * lift) * .81)
		thumb = maxf(thumb, spread)
		var port = Vector3(.015 - .009 * seat, .022 - .018 * seat, -.135)
		var feed = high.lerp(port, place) + Vector3(.041, .082, 0) * sin(PI * place)
		var angle = (
			Vector3(.403 + .08 * seat, 1.49, -.045) + Vector3(.14, -.35, -.19) * (1. - place)
		)
		var grasp = Basis.from_euler(angle) * PINCH
		palm = palm.lerp(feed - grasp, lift) + Vector3(.065, .045, .032) * sin(PI * lift)
		rot = rot.lerp(angle, lift)
		round_in.visible = f >= READY + .06 and tail > SHUT and loop > .06 and loop < SEAT
		round_in.position = feed
		round_in.rotation = Vector3(.15, .38, -.15) * (1. - place)
	gesture = Vector4(spread, pinch, thumb, 1. - reach)
	paint.set_shader_parameter("flex", gesture)
	# The next cartridge is visible only through the open receiver.
	chamber.visible = ammo > 0 and pull > .31
	chamber.position = Vector3(0., -.009 + .01 * pull, -.132 - .097 * (1. - pull))
	glove.position = palm
	glove.rotation = rot
	sleeve.position = palm + glove.basis * Vector3(0, .003, .103)
	sleeve.basis = basis.inverse() * Basis.from_euler(Vector3(.58, .91, -.45))
	var age = t - .52
	spent.visible = age >= 0. and age < .42
	if spent.visible:
		# Capture the receiver's transform once. Looking away after
		# release must not steer the case or rotate gravity.
		if not launched:
			launch = global_transform
			launched = true
		var displacement = Vector3(.028, .02, -.127) + Vector3(1.43, 1.02, .26) * age
		spent.global_position = launch * displacement + Vector3.DOWN * (4.905 * age * age)
		spent.global_basis = launch.basis * Basis(Vector3(.45, .86, .21).normalized(), age * 23.)
	else:
		launched = false
	fumes(t)
	flash.visible = kick > .74
	flash.light_energy = 6. * smoothstep(.74, 1., kick)
