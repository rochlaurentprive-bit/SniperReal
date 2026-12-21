extends MultiMeshInstance3D
## One batch per map. Only close, on-screen soldiers receive contact shadows.
const LIMIT = 15 * 4
var count = 0


func _init():
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var plane = PlaneMesh.new()
	plane.size = Vector2.ONE
	var material = ShaderMaterial.new()
	material.shader = preload("res://contact.gdshader")
	plane.material = material
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = plane
	multimesh.instance_count = LIMIT
	multimesh.visible_instance_count = 0


func spot(body, p, axis, width, length_, strength):
	var anchor = body.gait.ground(body.get_parent(), p, axis)
	anchor.origin.y += .015
	anchor.basis = anchor.basis.scaled_local(Vector3(width, 1., length_))
	multimesh.set_instance_transform(count, anchor)
	multimesh.set_instance_color(count, Color(1., 1., 1., strength))
	count += 1


func add_figure(body, depth):
	var fade = 1. - smoothstep(9., 15., depth)
	if fade <= 0. or count + 4 > LIMIT:
		return
	var torso = body.transform * body.get_bone_pose(0)
	var pelvis = torso * Vector3(0., .84, 0.)
	var low = 1. - smoothstep(.26, .72, pelvis.y - body.position.y)
	spot(body, pelvis, body.basis.z, 1.09, 1.59, (.22 + .36 * low) * fade)
	if low > 0.:
		spot(body, torso * Vector3(0., 1.32, 0.), body.basis.z, .91, 1.36, .58 * low * fade)
	for i in 2:
		var boot = body.transform * body.get_bone_pose(11 + i)
		var p = boot * Vector3(0., 0., .05)
		var lift = smoothstep(.005, .18, p.y - body.get_parent().height(p.x, p.z))
		spot(body, p, boot.basis.z, .41 + lift * .12, .6 + lift * .12, fade * (.63 - .49 * lift))


func flush():
	multimesh.visible_instance_count = count
	count = 0
