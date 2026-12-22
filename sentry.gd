extends Skeleton3D
## Joint frames are in body space. The mesh stores each vertex in its own
## joint's coordinates, so all inverse bind matrices are identity.
const JOINTS = [
	"Chest",
	"Head",
	"ThighR",
	"ShinR",
	"ThighL",
	"ShinL",
	"ArmR",
	"SleeveR",
	"ArmL",
	"SleeveL",
	"Stock",
	"BootR",
	"BootL"
]
const OFFICER = [preload("res://art/officer_near.res"), preload("res://art/officer_far.res")]
const GUARD = [preload("res://art/guard_near.res"), preload("res://art/guard_far.res")]
const HANDS = [Vector3(-.012, -.029, .261), Vector3(.012, -.032, .538)]
var gait = preload("res://gait.gd").new()
var onset: Array[Transform3D] = []
var pace = 0.
var raised = 0.
var recoil = 0.
var offset = 0.
var unarmed = false
var beacon_pose = -1.
var scrambling = false
var tuck = 0.
var brace = 0.
var inspecting = false
var signalling = false
var crouching = false
var signal_arm = 0.
var squat = 0.
var glance = 0.
var flash
var muzzle = Vector3.ZERO


func attach(instance):
	var binding = Skin.new()
	for name_ in JOINTS:
		add_bone(name_)
		binding.add_bind(get_bone_count() - 1, Transform3D.IDENTITY)
	instance.skin = binding
	instance.skeleton = NodePath("..")

	flash = MeshInstance3D.new()
	flash.mesh = SphereMesh.new()
	flash.mesh.radial_segments = 6
	flash.mesh.rings = 3
	flash.mesh.radius = .042
	flash.mesh.height = .19
	var fire = StandardMaterial3D.new()
	fire.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fire.albedo_color = Color("ffdc88")
	flash.material_override = fire
	flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(flash)
	reset_pose(0.)


func reset_pose(seed_):
	onset.clear()
	scrambling = false
	tuck = 0.
	brace = 0.
	inspecting = false
	signalling = false
	crouching = false
	signal_arm = 0.
	squat = 0.
	glance = 0.
	get_child(0).custom_aabb = AABB(Vector3(-.68, -.16, -.72), Vector3(2., 2.16, 2.12))
	gait.reset(self)
	pace = 0.
	raised = 0.
	recoil = 0.
	offset = seed_ * 1.73
	animate(0., 0., 0., false, 0.)


func link(index, start, end, length_):
	var y = (start - end).normalized()
	var x = y.cross(Vector3.BACK)
	if x.length_squared() < .001:
		x = Vector3.RIGHT
	x = x.normalized()
	var basis_ = Basis(x, (start - end) / length_, x.cross(y))
	set_bone_pose(index, Transform3D(basis_, start))


func drop_height():
	return .39 * smoothstep(0., 1., squat) + .105 * absf(brace)


func animate(dt, time, _stride, walking, alert, elevation = 0.):
	pace = move_toward(pace, 1. if walking else 0., dt * 6.)
	raised = move_toward(raised, alert, dt * 2.6)
	glance = move_toward(glance, 1. if inspecting else 0., dt * 3.)
	signal_arm = move_toward(signal_arm, 1. if signalling else 0., dt * 3.6)
	squat = move_toward(squat, 1. if crouching else 0., dt * 2.25)
	var low = smoothstep(0., 1., squat)
	var wave = smoothstep(0., 1., signal_arm)
	var breathing = sin(2.55 * time + offset)
	gait.step(self, dt, walking, raised)
	var sway = gait.weight_shift
	var rise = minf(gait.pelvis(self), (.022 * absf(sway) - .035) * pace - .048 * raised)
	rise -= .327 * low
	var turn = -.082 * sway + .022 * sin(time * 1.83 + offset)
	var chest = (
		Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, .042 * pace + .086 * raised + .401 * low)
	)
	# Twist away from the passing round, chin down, left hand up.
	var duck = absf(brace)
	tuck = move_toward(tuck, float(scrambling), dt * 6.)
	if tuck > 0.:
		chest *= Basis(Vector3.RIGHT, .14 * tuck * pace)
	if duck > 0.:
		rise -= .088 * duck
		chest = Basis(Vector3.FORWARD, .32 * brace) * Basis(Vector3.RIGHT, .22 * duck) * chest
	var pivot = Vector3(0, .87, 0)
	var trunk = Transform3D(
		chest, pivot - chest * pivot + Vector3(.019 * sway, rise + .004 * breathing, 0)
	)
	set_bone_pose(0, trunk)
	var scan = (.41 * sin(time * 1.32 + offset) + .12 * sin(time * 2.3 + offset)) * (1. - raised)
	var head = (
		Basis(Vector3.UP, scan)
		* Basis(
			Vector3.RIGHT, .034 * breathing + .06 * raised + .44 * glance + .63 * low + .28 * duck
		)
	)
	set_bone_pose(
		1, Transform3D(head, trunk * Vector3(-.049 * raised, 1.448 - .029 * raised, .028))
	)
	var gun_basis = Basis(Vector3.UP, lerpf(1.12, .032, raised) - .057 * sway)
	gun_basis *= Basis(
		Vector3.RIGHT, lerpf(.26 + .027 * breathing, -elevation, raised) - .054 * recoil
	)
	var rest = Vector3(-.274, 1.275 + .017 * breathing, .157)
	var butt = rest.lerp(Vector3(-.112, 1.445, .047), raised)
	butt += Vector3(.019 * sway, rise - .081 * low, -.041 * recoil + .17 * low)
	# Keep the butt near the right shoulder as the left hand signals.
	gun_basis = Basis(Vector3.UP, -1.10 * low) * gun_basis
	gun_basis *= Basis(Vector3.RIGHT, .17 * wave + .23 * low)
	# Carry low across the chest while breaking cover. The right hand
	# retains the stock even as the other hand shields the head.
	var lower = maxf(duck, tuck)
	if lower > 0.:
		var angle = (
			Basis(Vector3.UP, .79 - .53 * duck)
			* Basis(Vector3.RIGHT, .32 + .23 * duck + .08 * sway)
		)
		var sling = Vector3(-.235 + .035 * sway, 1.16 + rise - .105 * duck, .183 + .11 * low)
		gun_basis = gun_basis.slerp(angle, lower)
		butt = butt.lerp(sling, lower)
	var weapon = Transform3D(gun_basis, butt)
	set_bone_pose(10, weapon)
	muzzle = weapon * Vector3(0, .047, 1.055)
	flash.visible = recoil > .73
	flash.transform = Transform3D(
		gun_basis * Basis(Vector3.RIGHT, PI / 2.), muzzle + gun_basis.z * .074
	)
	recoil = maxf(0., recoil - dt * 7.)
	for i in 2:
		var side = 2. * i - 1.
		var hip = trunk * Vector3(side * .101, .834, 0.)
		var sole = transform.affine_inverse() * gait.feet[i]
		leg(i, hip, sole, Vector3(.15 * side, 0., 1.))
		# Solve both arms from the stock. Keep each hand anchored through recoil.
		var shoulder = trunk * Vector3(side * .208, 1.345, .009)
		var wrist = weapon * HANDS[i]
		if unarmed:
			# Free arm swing, forward pocket and a low brace when waiting.
			var swing = side * sway * pace
			wrist = shoulder + Vector3(side * .078, -.558 + .065 * absf(swing), .08 + .225 * swing)
			wrist = wrist.lerp(Vector3(side * .196, .48, .41), low)
		if i == 1 and low > 0.:
			# Support the bent torso over the forward knee, barrel to the side.
			wrist = wrist.lerp(Vector3(.165, .477, .415), low)
		if i == 1 and duck > 0.:
			var helmet = trunk * Vector3(.137, 1.661, .114)
			wrist = wrist.lerp(helmet, duck)
		if i == 1 and wave > 0.:
			wrist = wrist.lerp(shoulder + Vector3(.237, .49, .127), wave)
		if i == 1 and beacon_pose >= 0.:
			# Lift in an outward arc, with a small wrist drift after extension.
			wrist += Vector3(.21, .035, .22) * sin(PI * wave)
			wrist += (
				Vector3(.043 * sin(beacon_pose * 3.), -.026, .056 * cos(beacon_pose * 3.3)) * wave
			)
		var reach = wrist - shoulder
		var pole = Vector3(side * (.38 + .68 * raised), -1., -.26)
		if i == 1:
			pole = pole.lerp(Vector3(1., -.34, .23), wave)
		var axis = reach.normalized()
		var bend = (pole - axis * axis.dot(pole)).normalized()
		var extra = sqrt(maxf(.002, .312 * .312 - reach.length_squared() * .25))
		var elbow = shoulder.lerp(wrist, .53) + bend * extra
		link(6 + i * 2, shoulder, elbow, .31)
		link(7 + i * 2, elbow, wrist, .281)


# Two-link solution in the hip-to-ankle plane. The independent boot frame
# remains tangent to the terrain throughout the support phase.
func leg(i, hip, sole, pole):
	var ankle = sole * gait.ANKLE
	var axis = ankle - hip
	var gap = maxf(.001, axis.length())
	axis /= gap
	var bend = pole - axis * pole.dot(axis)
	if bend.length_squared() < .00001:
		bend = axis.cross(Vector3.RIGHT)
	var span = (.412 * .412 - .395 * .395 + gap * gap) / (2. * gap)
	var height = sqrt(maxf(.0006, .412 * .412 - span * span))
	var knee = hip + axis * span + bend.normalized() * height
	link(2 + i * 2, hip, knee, .424)
	link(3 + i * 2, knee, ankle, .333)
	set_bone_pose(11 + i, sole)


func floor_frame(delta):
	var world_frame = gait.ground(get_parent(), transform * delta, basis.z)
	return transform.affine_inverse() * world_frame


func collapse(t):
	# Retain the incoming stride and recoil. Knees fold first, then the
	# torso tips forward while the loose rifle settles on its own plane.
	if onset.is_empty():
		get_child(0).custom_aabb = AABB(Vector3(-1.1, -.56, -1.1), Vector3(2.5, 2.56, 2.56))
		for j in JOINTS.size():
			onset.append(get_bone_pose(j))
	flash.hide()
	recoil = 0.
	var side = 1. if sin(offset) >= 0. else -1.
	var fold = smoothstep(0., .52, t)
	var tip = smoothstep(.27, .87, t)
	var release = smoothstep(.19, .75, t)
	var settle = sin(PI * smoothstep(.84, 1., t))
	var floor_ = floor_frame(Vector3(0., 0., .28))
	var pelvis = Vector3(0, .834, 0)
	var anchor = (onset[0] * pelvis).lerp(Vector3(.056 * side, .48, -.18), fold)
	anchor = anchor.lerp(floor_ * Vector3(.09 * side, .165 + .018 * settle, -.14), tip)
	var tilt = Basis(Vector3.RIGHT, .49 * fold + 1.08 * tip)
	var roll = Basis(Vector3.UP, side * .21 * tip) * Basis(Vector3.FORWARD, side * .11 * fold)
	var frame = onset[0].basis.slerp(Basis.IDENTITY, fold)
	frame = Basis.IDENTITY.slerp(floor_.basis, tip) * roll * tilt * frame
	var trunk = Transform3D(frame, anchor - frame * pelvis)
	set_bone_pose(0, trunk)
	var head_pos = onset[1].origin.lerp(trunk * Vector3(0, 1.437, -.03), fold)
	var head_basis = (
		frame * Basis(Vector3.UP, side * 1.19 * tip) * Basis(Vector3.RIGHT, .24 * (fold - tip))
	)
	set_bone_pose(1, Transform3D(onset[1].basis.slerp(head_basis, fold), head_pos))
	var field = floor_frame(Vector3(-.55 * side, 0., .79))
	var loose = (
		field
		* Transform3D(Basis(Vector3.UP, side * 1.38) * Basis(Vector3.BACK, 1.44), Vector3.UP * .078)
	)
	var gun = onset[10].interpolate_with(loose, release)
	gun.origin.y += .045 * sin(PI * smoothstep(.75, .94, t))
	set_bone_pose(10, gun)
	for i in 2:
		var sign_ = i * 2. - 1.
		var sole = onset[11 + i]
		var end = floor_frame(Vector3(sign_ * .224, 0., -.56 + side * sign_ * .059))
		end = (
			end
			* Transform3D(
				Basis(Vector3.RIGHT, 1.34) * Basis(Vector3.UP, sign_ * .29), Vector3.UP * .174
			)
		)
		sole = sole.interpolate_with(end, smoothstep(.18, .89, t))
		leg(
			i,
			trunk * Vector3(sign_ * .101, .834, 0.),
			sole,
			Vector3(sign_ * (.19 + .62 * tip), -tip * .16, 1. - .91 * tip)
		)
		var shoulder = trunk * Vector3(sign_ * .208, 1.345, .009)
		var end_hand = floor_frame(Vector3(sign_ * .467, 0., .60 + sign_ * side * .14))
		var hand = (onset[10] * HANDS[i]).lerp(end_hand * Vector3.UP * .094, release)
		var elbow = onset[7 + i * 2].origin.lerp(
			end_hand * Vector3(0., .13, -.27), smoothstep(.07, .84, t)
		)
		link(6 + i * 2, shoulder, elbow, .31)
		link(7 + i * 2, elbow, hand, .281)
