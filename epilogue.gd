extends RefCounted
## Two moving cameras in the completed level. The simulation and campaign time
## stay frozen. The save is written before the first frame of this sequence.
const FRAME = preload("res://art/liaison.res")
const CUT = 2.75
const DURATION = 6.75
const NEWS = [
	"Le clocher s’est tu. Les parachutistes ont franchi les haies.",
	"Le courrier de Bayeux est arrivé. Les codes sont en lieu sûr.",
	"Le canal treize est libre. Notre opérateur a repris l’antenne.",
	"Les cartes ont rejoint le convoi. Le chemin est balisé.",
	"Le registre est à Londres. Les premiers camions roulent vers le sud.",
	"Les réserves sont arrivées. Le vignoble est aux mains des éclaireurs.",
	"La colonne a franchi le hameau avant la relève de la garde.",
	"Notre opérateur a conservé le dernier télégramme.",
	"Les premiers hommes sont sortis des vignes. La vallée est libre.",
	"Les deux relais se taisent. Les équipes du Var remontent vers le nord.",
	"Les éclaireurs ont quitté la lisière. Personne ne les a suivis.",
	"Le registre a disparu. Notre agent a pu quitter la ferme.",
	"Le col est coupé du réseau. La seconde antenne ne répond plus.",
	"La scierie nous a remis ses plans. Les guides connaissent le passage.",
	"Les documents sont passés de main en main jusqu’aux lignes alliées.",
	"Les estafettes ont pris la piste avant que la neige efface les traces.",
	"Le carnet retrouvé dans la vallée donne les noms de nos disparus.",
	"Le message a été copié. La station a cessé d’émettre.",
	"Les deux postes sont tombés. Le plan des barrages est arrivé.",
	"Les ordres sont déchiffrés. La route du Rhin se dessine enfin.",
	"Les équipes du génie ont reçu les codes de la rive ouest.",
	"La liaison de secours est coupée. Les deux rives restent silencieuses.",
	"Le convoi a laissé sa feuille de route. Nous savons où il va.",
	"Les deux moitiés du plan sont réunies. Le pont est encore debout.",
	"La première colonne a franchi le Rhin au lever du jour."
]
var active = false
var formation
var aircraft = []
var rotors = []
var motors = []
var coda = []
var center
var axis
var mirror
var postroom
var signal_shot
var wake


func begin(g):
	clear()
	active = true
	center = g.world.floor_at(g.World.SITES[g.site()])
	var heading = Vector3(center.x, 0, center.z)
	if heading.length() < 1.:
		heading = Vector3(-.32, 0, -1.)
	mirror = 1. if g.zone % 2 == 0 else -1.
	axis = Basis.looking_at(
		heading.normalized().rotated(Vector3.UP, [.16, -.22, .27, -.14, .21][g.zone])
	)
	formation = g.model.group(g.world, center)
	formation.basis = axis
	spawn_pair(formation, aircraft, rotors)
	if not g.economy:
		wake = preload("res://wing_wake.gd").new()
		formation.add_child(wake)
	if g.courier.solved and is_instance_valid(g.courier.body):
		var insert = preload("res://beacon.gd").new()
		if insert.begin(g, center):
			signal_shot = insert
	if g.dispatch.sent:
		postroom = preload("res://postroom.gd").new()
		postroom.build(g, g.mission)
	if g.music_on and not g.testing:
		coda.append(g.sound("coda_" + g.audio.solo, -8.))
		if g.courier.solved:
			coda.append(g.sound("coda_courrier", -15.))
	for i in 2:
		var engine = g.sound("passage" if i == 0 else "ailier", -40., center)
		if engine:
			engine.unit_size = 23.
			motors.append(engine)
	sample(g, 0.)


func clear():
	active = false
	if postroom:
		postroom.clear()
		postroom = null
	if signal_shot:
		signal_shot.close()
		signal_shot = null
	wake = null
	if is_instance_valid(formation):
		formation.free()
	formation = null
	aircraft.clear()
	rotors.clear()
	for motor in motors + coda:
		if is_instance_valid(motor):
			motor.stop()
			motor.queue_free()
	motors.clear()
	coda.clear()


func sample(g, t):
	# Bank into the second shot. Offset the second pilot's turn and climb.
	var climb = smoothstep(3.1, 6.65, t)
	var roll = mirror * (.125 * sin(t * 1.46 - .4) - .49 * sin(PI * climb))
	var pos = Vector3(-mirror * 8. * climb, 36. + 2.3 * sin(.8 * t) + climb * 7., 128. - 25. * t)
	var lead = aircraft[0]
	lead.position = pos
	lead.rotation = Vector3(.068 * cos(.8 * t) + .103 * climb, mirror * .159 * climb, roll)
	var wing = aircraft[1]
	var separation = smoothstep(1.2, 5.65, t)
	wing.position = (
		pos
		+ Vector3(
			mirror * (13.9 + 4.1 * separation), -.64 + 3.3 * separation, 30. - 57. * separation
		)
	)
	wing.rotation = Vector3(
		.06 + .08 * separation,
		-mirror * .19 * separation,
		roll * .55 + mirror * .54 * sin(PI * separation)
	)
	for i in 2:
		rotors[i].material_override.set_shader_parameter("spin", t * (56. + i * 2.5) + i)
		if motors.size() > i and is_instance_valid(motors[i]):
			motors[i].position = aircraft[i].global_position
			motors[i].pitch_scale = .98 + i * .043 + .065 * cos(t * .85)
			motors[i].volume_db = -8. - i * 4. - 36. * smoothstep(DURATION - .78, DURATION, t)
	if signal_shot and t >= CUT and t < CUT + .36:
		for motor in motors:
			if is_instance_valid(motor):
				motor.volume_db -= 13. * (1. - smoothstep(CUT, CUT + .36, t))
	if wake:
		wake.update_tips(aircraft, t - 2.9, g.zone)
	if signal_shot and signal_shot.established:
		if t < CUT:
			signal_shot.sample(g, t)
			if g.flakes:
				g.flakes.position = g.cam.position + Vector3.UP * 8
			return
		signal_shot.close()
	if postroom and t >= CUT:
		for motor in motors:
			if is_instance_valid(motor):
				motor.volume_db -= 27. * smoothstep(CUT, CUT + .42, t)
		postroom.sample(g, t - CUT)
		return
	var eye
	var focus
	if t < CUT:
		var u = t / CUT
		eye = pos + Vector3(mirror * (-16. + 5.7 * u), 4.7 - 3.1 * u, -16. + 10.5 * u)
		focus = pos + Vector3(mirror * .25, .52 - .33 * u, -.16 - .55 * u)
		g.cam.fov = 31. + u * 6.
	else:
		var u = (t - CUT) / (DURATION - CUT)
		eye = pos + Vector3(mirror * (8. - 19. * u), 8. + 7. * u, 15. + 18. * u)
		focus = pos + Vector3(mirror * (1.2 + 4.7 * u), -1. - 3. * u, -4. - 11. * u)
		g.cam.fov = 36. + 13. * u
	g.cam.position = center + axis * eye
	g.cam.look_at(center + axis * focus)
	g.cam.rotate_object_local(Vector3.BACK, roll * .22)
	if g.flakes:
		g.flakes.position = g.cam.position + Vector3.UP * 8


func advance(g):
	if g.phase >= DURATION:
		if not postroom:
			sample(g, DURATION)
		clear()
		g.hud.buttons.clear()
	else:
		sample(g, g.phase)


static func spawn_pair(formation_node, bodies, props):
	var skin = ShaderMaterial.new()
	skin.shader = preload("res://alloy.gdshader")
	skin.set_shader_parameter("wear", preload("res://art/metal_plate.jpg"))
	for i in 2:
		var body = MeshInstance3D.new()
		body.mesh = FRAME
		body.material_override = skin
		formation_node.add_child(body)
		bodies.append(body)
		var disc = MeshInstance3D.new()
		disc.mesh = QuadMesh.new()
		disc.mesh.size = Vector2(3.36, 3.36)
		disc.material_override = ShaderMaterial.new()
		disc.material_override.shader = preload("res://propeller.gdshader")
		disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.add_child(disc)
		disc.position.z = -4.32
		props.append(disc)
