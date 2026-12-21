extends RefCounted
## A single forward submission per house. Geometry depends on the silhouette
## and number of storeys, materials on light switches and camera distance.
const Builder = preload("res://joinery.gd")
const FINISH = preload("res://joinery.gdshader")
const WOOD = preload("res://art/wood_table_worn.jpg")
const STUCCO = preload("res://art/damaged_plaster.jpg")
var houses = []
var shapes = {}
var finishes = {}
var economy = false


func material(w, lamps, simple):
	var key = lamps + int(simple) * 4
	if not finishes.has(key):
		var paint = ShaderMaterial.new()
		paint.shader = FINISH
		paint.set_shader_parameter("boards", WOOD)
		paint.set_shader_parameter("stucco", STUCCO)
		paint.set_shader_parameter("sky_map", w.sky.sky_material.panorama)
		paint.set_shader_parameter("sky_angle", w.atmosphere.sky_rotation.y)
		paint.set_shader_parameter("region", float(w.zone))
		paint.set_shader_parameter("lit", Vector2(lamps & 1, (lamps >> 1) & 1))
		paint.set_shader_parameter("simple", simple)
		paint.set_shader_parameter(
			"paint", Color(["596c62", "589696", "8c4035", "50656c", "75614d"][w.zone])
		)
		finishes[key] = paint
	return finishes[key]


func place(w, p, floors, church, lights):
	var key = floors + int(church) * 4
	if not shapes.has(key):
		shapes[key] = {
			"near": Builder.new().build(w.zone, floors, church, false),
			"far": Builder.new().build(w.zone, floors, church, true),
			"query": null,
		}
	var shape = shapes[key]
	var node = MeshInstance3D.new()
	node.mesh = shape.far
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.material_override = material(w, lights, true)
	node.position = p
	w.add_child(node)
	houses.append(
		{
			"node": node,
			"shape": shape,
			"up": Vector3.UP * (1.6 * floors),
			"full": material(w, lights, false),
			"simple": node.material_override,
			"lights": lights,
			"mask": 0
		}
	)


func detail(frame, scale_, aspect):
	for house in houses:
		var node = house.node
		var pos = frame * (node.position + house.up)
		var depth = maxf(-pos.z, 0.) * scale_
		var visible = pos.z < 8. and absf(pos.x) < depth * aspect + 9. and absf(pos.y) < depth + 9.
		var detailed = node.mesh == house.shape.near
		var threshold = (9. if economy else 16.) + (2.5 if detailed else 0.)
		var close = visible and depth < threshold
		if detailed != close:
			node.mesh = house.shape.near if close else house.shape.far
			node.material_override = house.full if close else house.simple


func build_query(shape):
	var arrays = shape.near.surface_get_arrays(0)
	var idx = arrays[Mesh.ARRAY_INDEX]
	var tags = arrays[Mesh.ARRAY_TEX_UV2]
	var types = PackedByteArray()
	var rooms = PackedByteArray()
	var faces = shape.near.get_faces()
	shape.panes = {}
	for i in range(0, idx.size(), 3):
		var tag = roundi(tags[idx[i]].x)
		types.append(tag & 15)
		rooms.append(tag >> 4)
		if (tag & 15) == Builder.GLASS:
			# Each pane has two triangles with a common first vertex.
			# The gable triangle makes parity an unreliable guide.
			if i >= 3 and idx[i - 3] == idx[i]:
				shape.panes[i / 3] = shape.panes[i / 3 - 1]
			else:
				shape.panes[i / 3] = faces.slice(i, i + 6)
	shape.rooms = rooms
	shape.types = types
	shape.query = TriangleMesh.new()
	shape.query.create_from_faces(faces)


func trace(w, a, b):
	var result = {}
	for entry in houses:
		var p = entry.node.position
		var shape = entry.shape
		if shape.near.get_aabb().intersects_segment(a - p, b - p) == null:
			continue
		if not shape.query:
			build_query(shape)
		var hit = shape.query.intersect_segment(a - p, b - p)
		if hit.is_empty():
			continue
		var face = hit.face_index
		var kind = shape.types[face]
		var fx = w.impacts
		b = hit.position + p
		result = {"normal": hit.normal, "point": b, "kind": fx.WOOD}
		match kind:
			Builder.IRON:
				result.kind = fx.STEEL
			Builder.MASONRY, Builder.GABLE:
				result.kind = fx.STONE
			Builder.GLASS:
				result.kind = fx.GLASS
				result.house = entry
				result.room = shape.rooms[face] - 1
				result.pane = Transform3D(Basis.IDENTITY, p) * shape.panes[face]
	return result


# Materials are shared until the first hit. Keep each window's bit stable
# across both LODs, independently of the transient pool of fracture decals.
func blackout(w, hit):
	if w.zone < 3 or not hit.has("house"):
		return
	var h = hit.house
	var bit = 1 << hit.room
	if h.mask & bit:
		return
	if h.mask == 0:
		h.full = h.full.duplicate()
		h.simple = h.simple.duplicate()
		h.node.material_override = h.full if h.node.mesh == h.shape.near else h.simple
	h.mask |= bit
	for paint in [h.full, h.simple]:
		paint.set_shader_parameter("dark_rooms", h.mask)


func reset(w):
	for h in houses:
		if h.mask:
			h.mask = 0
			h.full = material(w, h.lights, false)
			h.simple = material(w, h.lights, true)
			h.node.material_override = h.full if h.node.mesh == h.shape.near else h.simple
