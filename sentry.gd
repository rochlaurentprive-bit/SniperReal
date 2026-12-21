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
	"Stock"
]
const OFFICER = [preload("res://art/officer_near.res"), preload("res://art/officer_far.res")]
const GUARD = [preload("res://art/guard_near.res"), preload("res://art/guard_far.res")]
const HANDS = [Vector3(-.012, -.029, .261), Vector3(.012, -.032, .538)]
var pace = 0.
var raised = 0.
var recoil = 0.
var offset = 0.
var flash
var muzzle = Vector3.ZERO


func attach(instance):
	var binding = Skin.new()
	for name_ in JOINTS:
		add_bone(name_)
		binding.add_bind(get_bone_count() - 1, Transform3D.IDENTITY)
	instance.skin = binding
	instance.skeleton = NodePath("..")
	instance.custom_aabb = AABB(Vector3(-.68, -.16, -.72), Vector3(2., 2.16, 2.12))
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


func animate(dt, time, stride, walking, alert, elevation = 0.):
	pace = move_toward(pace, 1. if walking else 0., dt * 6.)
	raised = move_toward(raised, alert, dt * 2.6)
	var breathing = sin(2.55 * time + offset)
	var sway = sin(stride) * pace
	var rise = (.013 * cos(stride * 2.) - .021) * pace - .048 * raised
	var turn = -.082 * sway + .022 * sin(time * 1.83 + offset)
	var chest = Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, .042 * pace + .086 * raised)
	var pivot = Vector3(0, .87, 0)
	var trunk = Transform3D(
		chest, pivot - chest * pivot + Vector3(.019 * sway, rise + .004 * breathing, 0)
	)
	set_bone_pose(0, trunk)
	var scan = (.41 * sin(time * 1.32 + offset) + .12 * sin(time * 2.3 + offset)) * (1. - raised)
	var head = Basis(Vector3.UP, scan) * Basis(Vector3.RIGHT, .034 * breathing + .06 * raised)
	set_bone_pose(
		1, Transform3D(head, trunk * Vector3(-.049 * raised, 1.448 - .029 * raised, .028))
	)
	var gun_basis = Basis(Vector3.UP, lerpf(1.12, .032, raised) - .057 * sway)
	gun_basis *= Basis(
		Vector3.RIGHT, lerpf(.26 + .027 * breathing, -elevation, raised) - .054 * recoil
	)
	var rest = Vector3(-.274, 1.275 + .017 * breathing, .157)
	var butt = rest.lerp(Vector3(-.112, 1.445, .047), raised)
	butt += Vector3(.019 * sway, rise, -.041 * recoil)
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
		var cycle = stride + PI * i
		var hip = Vector3(side * .101 + .019 * sway, .834 + rise, 0)
		var lift = maxf(0., -sin(cycle)) * pace
		var foot_z = lerpf(side * (.075 + .115 * raised), cos(cycle) * .325, pace)
		var ankle = Vector3(side * (.114 + .047 * raised), .081 + lift * .118, foot_z)
		var knee = (
			hip.lerp(ankle, .53) + Vector3(side * .018, .006, .038 + .097 * lift + .052 * raised)
		)
		link(2 + i * 2, hip, knee, .424)
		link(3 + i * 2, knee, ankle + (ankle - knee).normalized() * .081, .418)
		# Solve both arms from the stock. Keep each hand anchored through recoil.
		var shoulder = trunk * Vector3(side * .208, 1.345, .009)
		var wrist = weapon * HANDS[i]
		var reach = wrist - shoulder
		var pole = Vector3(side * (.38 + .68 * raised), -1., -.26)
		var axis = reach.normalized()
		var bend = (pole - axis * axis.dot(pole)).normalized()
		var extra = sqrt(maxf(.002, .312 * .312 - reach.length_squared() * .25))
		var elbow = shoulder.lerp(wrist, .53) + bend * extra
		link(6 + i * 2, shoulder, elbow, .31)
		link(7 + i * 2, elbow, wrist, .281)
