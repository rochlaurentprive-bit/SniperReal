extends RefCounted
var w
var steel
var walnut
var rubber
var actors = preload("res://assemblies.gd").new()
var field
const Sentry = preload("res://sentry.gd")


func _init(world):
	w = world
	actors.landscape = w.landscape
	actors.sight_cells = w.sight_cells
	actors.reeds = w.reeds
	actors.fleet = w.fleet
	actors.architecture = w.architecture
	actors.stores = w.stores
	field = preload("res://field_radio.gd").new(w)
	field.prepare(actors)
	steel = w.mat("4b5155", "metal_plate", .16, .65)
	walnut = w.mat("915137", "wood_table_worn", .29)
	rubber = w.mat("171b1c")


func group(parent, p):
	var n = Node3D.new()
	parent.add_child(n)
	n.position = p
	return n


func oval(parent, p, scale_, m):
	var n = MeshInstance3D.new()
	var me = SphereMesh.new()
	me.radial_segments = 16
	me.rings = 8
	n.mesh = me
	n.material_override = m
	parent.add_child(n)
	n.position = p
	n.scale = scale_
	return n


func tube(n, z, y, r, length_, m, r2 = -1.):
	return w.round_part(n, Vector3(0, y, z), r, length_, m, Vector3(-PI / 2, 0, 0), r2, 32)


func soldier(p, officer):
	var body = Sentry.new()
	w.add_child(body)
	body.position = p
	return actors.soldier(body, officer)


func radio(p):
	return actors.build(group(w, p), "radio", field.build)


func satchel(p):
	return actors.build(
		group(w, p), "satchel", func(): return preload("res://satchel.gd").new(self).build()
	)
