extends RefCounted
## Meshes are baked once per region. The carrier faces -Z.
var m
var w
var models = {}
var crate
var lid
var bird
var head
var wings = []
var folded
var feet
var plate


func _init(model):
	m = model
	w = m.w


func part(parent, key, build):
	if not models.has(key):
		var src = Node3D.new()
		build.call(src)
		models[key] = m.actors.bake(src)[0]
		src.free()
	var obj = MeshInstance3D.new()
	obj.mesh = models[key]
	parent.add_child(obj)
	return obj


func create(parent):
	crate = part(parent, "basket", basket)
	lid = part(crate, "lid", hatch)
	lid.position = Vector3(0, .964, -.275)
	bird = m.group(parent, Vector3.ZERO)
	part(bird, "body", body)
	head = part(bird, "head", face)
	head.position = Vector3(0, .103, -.121)
	folded = part(bird, "folded", coverts)
	feet = part(bird, "feet", claws)
	for side in [-1., 1.]:
		var wing = part(bird, "wing" + str(side), func(n): spread(n, side))
		wing.position = Vector3(side * .042, .038, 0)
		wings.append(wing)
	plate = Label3D.new()
	plate.pixel_size = .0024
	plate.font_size = 25
	plate.outline_size = 0
	plate.modulate = Color("342317")
	plate.position = Vector3(0, .368, .312)
	crate.add_child(plate)


func basket(n):
	var wood = w.mat("c48c54", "wood_table_worn", .27)
	var slat = w.mat("ad7540", "wood_table_worn", .15)
	var band = w.mat("443e30", "metal_plate", .13, .35)
	var cloth = w.mat("d0aa79", "wood_table_worn", .17)
	var white = w.mat("f6e5bb")
	var brick = w.mat("ab3220")
	for j in 6:
		w.box(n, Vector3(0, .008 + j * .09, 0), Vector3(.718, .084, .524), wood if j % 2 else slat)
	for s in [-1., 1.]:
		for t in [-1., 1.]:
			w.box(n, Vector3(s * .343, .239, t * .272), Vector3(.074, .62, .045), wood)
			w.box(n, Vector3(s * .377, .734, t * .249), Vector3(.044, .477, .044), slat)
			for y in [.052, .441, .922]:
				m.oval(n, Vector3(s * .346, y, t * .295), Vector3(.017, .017, .014), band)
		w.box(n, Vector3(s * .253, .26, 0), Vector3(.045, .545, .541), band)
		for y in [.086, .492, .929]:
			w.box(n, Vector3(0, y, s * .282), Vector3(.794, .071, .034), wood)
		for i in 8:
			w.box(n, Vector3(s * .375, .746, (i - 3.5) * .058), Vector3(.011, .41, .011), cloth)
	for i in 13:
		for s in [-1., 1.]:
			w.box(n, Vector3((i - 6) * .055, .73, s * .261), Vector3(.011, .458, .011), cloth)
	w.box(n, Vector3(0, .51, 0), Vector3(.81, .041, .586), slat)
	for s in [-1., 1.]:
		w.box(n, Vector3(s * .38, .94, 0), Vector3(.053, .045, .56), wood)
	w.box(n, Vector3(0, .367, .288), Vector3(.394, .096, .025), white)
	w.box(n, Vector3(0, .207, .286), Vector3(.30, .147, .019), brick)
	for j in [-1., 1.]:
		w.box(
			n,
			Vector3(j * .066, .216, .303),
			Vector3(.156, .035, .01),
			white,
			Vector3(0, 0, j * .49)
		)
	w.box(n, Vector3(.303, .536, .309), Vector3(.066, .234, .021), brick)
	w.box(n, Vector3(.303, .535, .321), Vector3(.071, .054, .009), white)


func hatch(n):
	for k in 6:
		w.box(
			n,
			Vector3(0, .018, .052 + .094 * k),
			Vector3(.812, .03, .089),
			w.mat("b3804a", "wood_table_worn", .16)
		)
	for s in [-1., 1.]:
		w.box(n, Vector3(s * .258, .043, .285), Vector3(.043, .02, .574), m.steel)
	w.box(n, Vector3(0, -.018, .59), Vector3(.054, .115, .024), m.steel)
	m.oval(
		n,
		Vector3(0, -.036, .606),
		Vector3(.036, .03, .023),
		w.mat("ca983a", "metal_plate", .15, .45)
	)


func body(n):
	m.oval(n, Vector3.ZERO, Vector3(.161, .165, .301), w.mat("a3a7af")).rotation.x = .24
	m.oval(n, Vector3(0, .046, -.097), Vector3(.124, .166, .13), w.mat("4c566b"))
	m.oval(n, Vector3(0, .072, -.11), Vector3(.117, .105, .122), w.mat("386664", "", 1., .24))
	for j in range(-4, 5):
		var p = m.oval(n, Vector3(j * .012, .003, .168), Vector3(.029, .016, .176), w.mat("454757"))
		p.rotation = Vector3(.17, j * .056, 0)


func face(n):
	m.oval(n, Vector3(0, .023, -.004), Vector3(.095, .101, .111), w.mat("616c82"))
	for s in [-1., 1.]:
		m.oval(n, Vector3(s * .044, .035, -.015), Vector3(.012, .019, .019), w.mat("f4b55b"))
		m.oval(n, Vector3(s * .049, .035, -.015), Vector3(.007, .012, .012), w.mat("10101c"))
	w.round_part(
		n, Vector3(0, .017, -.073), .016, .058, w.mat("57484a"), Vector3(-1.74, 0, 0), .002
	)
	m.oval(n, Vector3(0, .029, -.054), Vector3(.025, .017, .027), w.mat("f9f7e6"))


func claws(n):
	for s in [-1., 1.]:
		var leg = Vector3(s * .036, -.074, -.026)
		w.round_part(n, leg, .006, .077, w.mat("a85849"))
		for j in [-1., 0., 1.]:
			m.oval(n, leg + Vector3(j * .01, -.036, -.019), Vector3(.006, .008, .057), w.mat("bb6659")).rotation.y = (
				-j * .46
			)
	w.round_part(n, Vector3(.036, -.087, -.026), .012, .032, w.mat("c6672a"))


func coverts(n):
	for s in [-1., 1.]:
		m.oval(n, Vector3(s * .065, .012, .056), Vector3(.063, .126, .278), w.mat("89919f")).rotation.x = .22
		for j in 6:
			m.oval(n, Vector3(s * .077, .046 - j * .013, .117), Vector3(.024, .019, .19), w.mat("474956" if j < 2 else "798593")).rotation.x = .23
		for j in 2:
			m.oval(n, Vector3(s * .097, .011, .028 + j * .03), Vector3(.009, .105, .016), w.mat("30323c")).rotation.x = -.46


func spread(n, s):
	var silver = w.mat("a6afbb")
	var black = w.mat("4b5061")
	for i in 11:
		var f = float(i) / 10.
		var a = Vector3(s * (.068 + .125 * f), 0, -.021 * f)
		var b = Vector3(s * (.093 + .283 * f), -.024 * f * f, .185 - .245 * f * f)
		var p = m.oval(
			n,
			(a + b) * .5,
			Vector3(.054, .012, a.distance_to(b) * 1.25),
			black if i > 6 else silver
		)
		p.rotation.y = atan2(b.x - a.x, b.z - a.z)
	m.oval(n, Vector3(s * .122, .005, 0), Vector3(.306, .042, .161), w.mat("878f9e"))
	for j in 2:
		m.oval(n, Vector3(s * (.136 + .044 * j), .022, .026), Vector3(.023, .015, .125), black).rotation.y = (
			-s * .31
		)
