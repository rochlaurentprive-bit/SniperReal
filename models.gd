extends RefCounted
var w
var steel
var walnut
var rubber
var fabric


func _init(world):
	w = world
	steel = w.mat("4b5155", "metal_plate", .16, .65)
	walnut = w.mat("915137", "wood_table_worn", .29)
	rubber = w.mat("171b1c")
	fabric = w.mat("444638", "damaged_plaster", .45)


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
	var n = group(w, p)
	var tunic = w.mat("525b51" if not officer else "404945", "damaged_plaster", .48)
	var boots = w.mat("302720")
	var skin = w.mat("c59370")
	for a in [-1, 1]:
		var leg = group(n, Vector3(a * .105, .9, 0))
		w.round_part(leg, Vector3(0, -.21, 0), .094, .49, tunic, Vector3.ZERO, .111)
		w.round_part(leg, Vector3(0, -.605, 0), .069, .38, boots, Vector3.ZERO, .09)
		oval(leg, Vector3(0, -.835, .057), Vector3(.177, .159, .32), boots)
	w.round_part(n, Vector3.UP * 1.164, .234, .61, tunic, Vector3.ZERO, .253).scale.z = .65
	w.round_part(n, Vector3.UP * 1.02, .246, .071, boots).scale.z = .72
	w.box(n, Vector3(0, 1.22, -.2), Vector3(.36, .44, .17), fabric)
	for a in [-1, 1]:
		w.round_part(n, Vector3(a * .253, 1.273, .064), .087, .39, tunic, Vector3(-.44, 0, a * .12))
		w.round_part(
			n, Vector3(a * .219, 1.164, .219), .074, .304, tunic, Vector3(1.134, 0, a * .4)
		)
		oval(n, Vector3(a * .17, 1.236, .341), Vector3(.126, .15, .123), skin)
		w.box(n, Vector3(a * .118, 1.084, .178), Vector3(.152, .136, .07), boots)
		w.box(
			n,
			Vector3(a * .164, 1.313, .136),
			Vector3(.04, .373, .035),
			boots,
			Vector3(0, 0, a * -.26)
		)
	oval(n, Vector3(0, 1.595, .012), Vector3(.26, .368, .289), skin)
	oval(n, Vector3(0, 1.569, .154), Vector3(.041, .062, .047), skin)
	for a in [-1, 1]:
		w.box(n, Vector3(.051 * a, 1.623, .147), Vector3(.047, .018, .017), boots)
		w.box(
			n, Vector3(.117 * a, 1.54, .077), Vector3(.016, .16, .017), boots, Vector3(-.43, 0, 0)
		)
	oval(n, Vector3.UP * 1.732, Vector3(.359, .258, .388), iron_hat())
	w.round_part(n, Vector3.UP * 1.688, .204, .039, iron_hat(), Vector3.ZERO, .182, 20)
	if officer:
		w.round_part(n, Vector3.UP * 1.721, .183, .034, w.mat("ac8a4b"))
	w.box(n, Vector3(0, 1.245, .34), Vector3(.83, .087, .067), walnut, Vector3(0, 0, .24))
	w.box(n, Vector3(.462, 1.38, .34), Vector3(.423, .034, .034), steel, Vector3(0, 0, .24))
	return n


func iron_hat():
	return w.mat("3f4941", "metal_plate", .28, .22)


func radio(p):
	var n = group(w, p)
	w.box(n, Vector3.UP * .45, Vector3(1.34, .9, .64), walnut)
	w.box(n, Vector3.UP * 1.205, Vector3(.96, .62, .55), w.iron)
	w.box(n, Vector3(0, 1.22, .28), Vector3(.85, .51, .04), steel)
	for i in 6:
		w.box(n, Vector3(-.2, .996 + i * .075, .311), Vector3(.35, .03, .05), rubber)
	for i in 2:
		w.round_part(
			n, Vector3(.11 + i * .19, 1.1, .327), .074, .087, rubber, Vector3(PI / 2, 0, 0)
		)
	w.box(n, Vector3(.215, 1.354, .318), Vector3(.33, .145, .05), w.mat("ffd58c"))
	w.round_part(n, Vector3(-.4, 2.4, 0), .017, 2, steel)
	return n
