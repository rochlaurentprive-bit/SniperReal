extends Node3D
const Armory = preload("res://armory.gd")
const CYCLE = 1.16
const READY = .67
const FEED = .68
const SEAT = .43
const SHUT = .64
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


func _init(model):
	var build = Armory.new(model)
	build.barrel(self)
	action = model.group(self, Vector3.ZERO)
	build.action(action)
	var support = model.group(self, Vector3.ZERO)
	build.support(support)
	glove = model.group(self, Vector3.ZERO)
	build.grip(glove)
	sleeve = model.group(self, Vector3.ZERO)
	build.cuff(sleeve)
	round_in = model.group(self, Vector3.ZERO)
	build.cartridge(round_in, true)
	spent = model.group(self, Vector3.ZERO)
	build.cartridge(spent, false)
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
	var base = Vector3(.128, -.178, -.367) + bob + Vector3(0, .008, .045) * kick
	var turn = Vector3(.064 + .095 * kick, .138, -.075 + offset.x * 2.)
	base = base.lerp(Vector3(-.031, -.144, -.406) + bob, cycle)
	turn = turn.lerp(Vector3(.052, -.136, .23), cycle)
	base = base.lerp(Vector3(-.074, -.148, -.492) + bob, load_pose)
	turn = turn.lerp(Vector3(.026, -.65, .39), load_pose)
	position = base.lerp(Vector3(0, -.082, -.119), ads)
	rotation = turn.lerp(Vector3.ZERO, ads)
	action.rotation.z = raise_handle * .79
	action.position = Vector3(0, 0, -.033 + .094 * pull)
	var home = Vector3(.034, -.055, .038)
	var knob = action.position + action.basis * LEVER
	var palm = home.lerp(knob, reach)
	palm += Vector3(.051, .041, .02) * sin(PI * reach)
	var rot = Vector3(.12, .53, -1.02).lerp(Vector3(.33, .51, -.56), reach)
	round_in.visible = false
	if total > 0.:
		var lift = smoothstep(.57, READY + .05, f) * smoothstep(.46, SHUT + .02, tail)
		var loop = fmod(maxf(f - READY, 0.), FEED)
		var place = smoothstep(.055, .36, loop) * (1. - smoothstep(SEAT, .66, loop))
		var high = Vector3(.236, -.275, .043)
		var port = Vector3(.044, .020, -.131)
		var feed = high.lerp(port, place) + Vector3(.041, .082, 0) * sin(PI * place)
		palm = palm.lerp(feed, lift) + Vector3(.065, .045, .032) * sin(PI * lift)
		rot = rot.lerp(Vector3(.54, 1.34, -.64), lift)
		round_in.visible = f >= READY + .06 and tail > SHUT and loop > .06 and loop < SEAT
		round_in.position = feed + Vector3(-.038, -.007 - .016 * smoothstep(.36, SEAT, loop), 0)
		round_in.rotation = Vector3(.15, .38, -.15) * (1. - place)
	glove.position = palm
	glove.rotation = rot
	sleeve.position = palm + glove.basis * Vector3(0, .003, .103)
	sleeve.basis = basis.inverse() * Basis.from_euler(Vector3(.58, .91, -.45))
	var age = t - .52
	spent.visible = age >= 0. and age < .42
	if spent.visible:
		spent.position = Vector3(
			.026 + age * 1.46, .018 + age * .98 - 4.905 * age * age, -.127 + age * .2
		)
		spent.rotation = Vector3(age * 9., age * 21., age * 4.)
	flash.visible = kick > .74
	flash.light_energy = 6. * smoothstep(.74, 1., kick)
