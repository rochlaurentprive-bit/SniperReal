extends RefCounted
## Keep one pair of shared meshes per rigid part. Animated legs pivot independently.
## The detailed mesh retains the materials and the distant mesh has one surface.
var landscape
var sight_cells
var reeds
var fleet
var architecture
var stores
var contacts
var library = {}
var actors = []
var paint = StandardMaterial3D.new()


func _init():
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.roughness = .9


func soldier(parent, officer, civilian = []):
	if not is_instance_valid(contacts):
		contacts = preload("res://contact.gd").new()
		parent.get_parent().add_child(contacts)
	var kind = "officer" if officer else "guard"
	if not civilian.is_empty():
		kind = "courier"
		library[kind] = [[Transform3D.IDENTITY, civilian]]
	elif not library.has(kind):
		library[kind] = [[Transform3D.IDENTITY, parent.OFFICER if officer else parent.GUARD]]
	instantiate(parent, kind)
	var instance = parent.get_child(0)
	parent.attach(instance)
	var caster = instance.get_child(0)
	caster.skeleton = NodePath("../..")
	caster.skin = instance.skin
	return parent


func build(parent, kind, construct):
	if not library.has(kind):
		var source = construct.call()
		var pieces = []
		for node in source.get_children():
			if not node is MeshInstance3D:
				pieces.append([node.transform, bake(node)])
		pieces.append([Transform3D.IDENTITY, bake(source)])
		library[kind] = pieces
		source.free()
	return instantiate(parent, kind)


func instantiate(parent, kind):
	var nodes = []
	for piece in library[kind]:
		var node = MeshInstance3D.new()
		parent.add_child(node)
		node.transform = piece[0]
		node.mesh = piece[1][0]
		# Use the same shadow shape at every magnification. The detailed
		# receiver has eight finishes, while its silhouette needs one pass.
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var caster = MeshInstance3D.new()
		caster.mesh = piece[1][1]
		caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		node.add_child(caster)
		nodes.append(node)
	actors.append({"root": parent, "nodes": nodes, "parts": library[kind], "near": true})
	return parent


func detail(camera):
	# Project depth onto the image plane. At 720p change around 43 pixels
	# for a 1.8 m character. Two thresholds prevent oscillation near a boundary.
	var scale_ = tan(deg_to_rad(camera.fov) * .5)
	var frame = camera.global_transform.affine_inverse()
	var size = camera.get_viewport().get_visible_rect().size
	var aspect = size.x / maxf(1., size.y)
	if sight_cells:
		sight_cells.detail(frame, scale_, aspect)
	if reeds:
		reeds.detail(camera.global_position, scale_)
	if landscape:
		landscape.detail(camera, scale_)
	if fleet:
		fleet.detail(frame, scale_, aspect)
	if stores:
		stores.detail(frame, scale_, aspect)
	if architecture:
		architecture.detail(frame, scale_, aspect)
	for i in range(actors.size() - 1, -1, -1):
		var actor = actors[i]
		if not is_instance_valid(actor.root):
			actors.remove_at(i)
			continue
		var view = frame * (actor.root.global_position + Vector3.UP)
		var depth = maxf(0., -view.z) * scale_
		# Retain a full figure of padding. Off-screen shadow casters keep
		# their silhouettes without drawing every jacket button at 10x.
		var margin = 2.3 if actor.near else 1.8
		var near_view = (
			depth < (16. if actor.near else 13.)
			and view.z < margin
			and absf(view.x) < depth * aspect + margin
			and absf(view.y) < depth + margin
		)
		if near_view and actor.root is Skeleton3D and actor.root.is_visible_in_tree():
			contacts.add_figure(actor.root, depth)
		if near_view == actor.near:
			continue
		actor.near = near_view
		for j in actor.nodes.size():
			actor.nodes[j].mesh = actor.parts[j][1][0 if near_view else 1]

	if is_instance_valid(contacts):
		contacts.flush()


func bake(root):
	var groups = {}
	var flat = surface()
	for part in root.get_children():
		if not part is MeshInstance3D:
			continue
		var material = part.material_override
		if not groups.has(material):
			groups[material] = surface()
		append(groups[material], part.mesh, part.transform, Color.WHITE)
		if part.has_meta("detail_only"):
			continue
		var simple = part.mesh
		if simple is SphereMesh:
			simple = simple.duplicate()
			simple.rings = 3
			simple.radial_segments = 8
		elif simple is CylinderMesh:
			simple = simple.duplicate()
			simple.rings = 0
			simple.radial_segments = 8
		var tint = material.albedo_color
		if material.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
			tint = Color("e1af65")
		elif material.albedo_texture:
			tint = tint.darkened(.29)
		append(flat, simple, part.transform, tint)
	var full = ArrayMesh.new()
	for material in groups:
		finish(full, groups[material], material)
	var small = ArrayMesh.new()
	finish(small, flat, paint)
	return [full, small]


func surface():
	return [
		PackedVector3Array(),
		PackedVector3Array(),
		PackedVector2Array(),
		PackedColorArray(),
		PackedInt32Array()
	]


func append(out, mesh, transform, color):
	var data = mesh.surface_get_arrays(0)
	var positions = data[Mesh.ARRAY_VERTEX]
	var normals = data[Mesh.ARRAY_NORMAL]
	var offset = out[0].size()
	# Boots and helmets use non-uniform scale. Transform their normals separately.
	var normal_matrix = transform.basis.inverse().transposed()
	for i in positions.size():
		out[0].append(transform * positions[i])
		out[1].append((normal_matrix * normals[i]).normalized())
		out[3].append(color)
	out[2].append_array(data[Mesh.ARRAY_TEX_UV])
	for index in data[Mesh.ARRAY_INDEX]:
		out[4].append(index + offset)


func finish(mesh, data, material):
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = data[0]
	arrays[Mesh.ARRAY_NORMAL] = data[1]
	if material == paint:
		arrays[Mesh.ARRAY_COLOR] = data[3]
	else:
		arrays[Mesh.ARRAY_TEX_UV] = data[2]
	arrays[Mesh.ARRAY_INDEX] = data[4]
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(mesh.get_surface_count() - 1, material)
