extends "res://shapes.gd"

const CAST := [
	preload("res://models/cast/granny.glb"),
	preload("res://models/cast/walker.glb"),
	preload("res://models/cast/runner.glb"),
	preload("res://models/cast/brute.glb"),
	preload("res://models/cast/gardener.glb"),
	preload("res://models/cast/big_joe.glb"),
	preload("res://models/cast/undertaker.glb"),
	preload("res://models/cast/spitter.glb"),
	preload("res://models/cast/disco.glb"),
	preload("res://models/cast/exploder.glb"),
	preload("res://models/cast/armored.glb"),
	preload("res://models/cast/dog.glb"),
	preload("res://models/cast/golden.glb"),
	preload("res://models/cast/foreman.glb"),
	preload("res://models/cast/clown.glb"),
	preload("res://models/cast/screamer.glb"),
	preload("res://models/cast/burrower.glb"),
	preload("res://models/cast/medic.glb"),
	preload("res://models/cast/mime.glb"),
	preload("res://models/cast/ringmaster.glb"),
	preload("res://models/cast/conductor.glb"),
	preload("res://models/cast/firefighter.glb"),
	preload("res://models/cast/spider.glb"),
	preload("res://models/cast/magician.glb"),
	preload("res://models/cast/thief.glb"),
	preload("res://models/cast/necromancer.glb"),
	preload("res://models/cast/surfer.glb"),
	preload("res://models/cast/lifeguard.glb"),
	preload("res://models/cast/captain.glb"),
	preload("res://models/cast/security_guard.glb"),
	preload("res://models/cast/shopaholic.glb"),
	preload("res://models/cast/mascot.glb"),
]
const SILHOUETTE = preload("res://silhouette.tres")
const REVEAL = preload("res://silhouette_reveal.tres")
const DOG = 11
const CONDUCTOR = 20
const FIREFIGHTER = 21
const SPIDER = 22
const MAGICIAN = 23
const THIEF = 24
const NECROMANCER = 25
const SURFER = 26
const LIFEGUARD = 27
const CAPTAIN = 28
const SECURITY_GUARD = 29
const SHOPAHOLIC = 30
const MASCOT = 31
const PASSENGER_KIT = {
	"PassengerHat": "Body/Chest/Head",
	"Suitcase": "Body/Chest/SleeveR/HandR",
}
const FLINCH_TIME = 0.42
const LAND_TIME = 0.59
const DOWN_TIME = 1.48
const PROPS = [&"Preserver", &"Sherbet", &"Honeycomb", &"Blueberry", &"Pepper", &"Lime", &"Cherry", &"Melon", &"Fizz"]

# The ground shadow stays still under the animated, squashable model.
func actor(parent, kind: int, costume: PackedScene = null) -> Node3D:
	var root: Node3D = group(parent)
	root.scale *= [1.0, 0.96, 0.80, 1.22, 1.75, 1.82, 1.65, 0.92, 0.99, 1.03, 1.09, 0.81, 0.92, 1.8,
		0.94, 0.93, 0.89, 0.97, 0.96, 1.86, 1.9, 1.02, 0.83, 0.9, 0.89, 1.05, 0.94, 1.04, 1.94,
		1.06, 0.94, 1.72][kind]
	var shadow = shade(root, Vector3(0,0.038,0), 1.055, 0.88)
	shadow.name = "FootShadow"
	if kind == DOG:
		shadow.scale.z = 1.72
	if kind == SPIDER:
		shadow.scale = Vector3(1.65, 1, 1.96)
	if kind == 0:
		hoop(root, Vector3(0,0.043,0), 0.69, 0.018, "+ffbb48").name = "FootRing"
	var body: Node3D = (costume if costume else CAST[kind]).instantiate()
	if kind == CONDUCTOR:
		for item in PASSENGER_KIT:
			body.get_node(item).free()
	body.name = "Body"
	root.add_child(body)
	root.set_meta("kind", kind)
	for part in body.find_children("*", "MeshInstance3D", true, false):
		for i in part.mesh.get_surface_count():
			var dye: StandardMaterial3D = part.mesh.surface_get_material(i)
			dye.vertex_color_use_as_albedo = true
			dye.vertex_color_is_srgb = false
			if kind != 0:
				# Mark every pixel a zombie covers, for Granny's silhouette.
				dye.stencil_mode = BaseMaterial3D.STENCIL_MODE_CUSTOM
				dye.stencil_flags = BaseMaterial3D.STENCIL_FLAG_WRITE
				dye.stencil_reference = 2
			if part.name in PROPS:
				var enamel: StandardMaterial3D = dye.duplicate()
				enamel.metallic = 0.24
				enamel.roughness = 0.3
				part.material_override = enamel
	if kind == 0:
		_closed_eyes(body.get_node("Chest/Head"))
		# Blender exports siblings alphabetically; the shop uses the original slot order.
		var grip := body.get_node("Chest/Grip")
		for i in PROPS.size():
			grip.move_child(grip.get_node(NodePath(PROPS[i])), i)
		outline(body)
		equip(root, 1)
	pose(root, 0.0, 0.0, 0.0, 0.0)
	return root

# Let Granny show through zombies that cover her. Include anything worn, or her
# own hat would count as hiding her head.
func outline(node: Node3D):
	for part in node.find_children("*", "MeshInstance3D", true, false):
		if part.name not in PROPS:
			part.material_overlay = SILHOUETTE
			continue
		# Props keep their overlay for upgrade finishes.
		var copy := MeshInstance3D.new()
		copy.name = "Silhouette"
		copy.mesh = part.mesh
		copy.material_override = SILHOUETTE
		copy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.add_child(copy)

# Every part shares one paint, so a single switch covers outfits and gear too.
func show_silhouette(enabled: bool):
	SILHOUETTE.set_next_pass(REVEAL if enabled else null)

# The kit shares the boss GLB, but each accessory follows a Walker joint.
func dress_passenger(node: Node3D):
	node.set_meta("passenger",true)
	var costume = CAST[CONDUCTOR].instantiate()
	for item in PASSENGER_KIT:
		var part = costume.get_node(item)
		part.owner = null
		costume.remove_child(part)
		node.get_node(PASSENGER_KIT[item]).add_child(part)
		var dye = part.mesh.surface_get_material(0)
		dye.vertex_color_use_as_albedo = true
		dye.vertex_color_is_srgb = false
	costume.free()

func equip(actor: Node3D, slot: int) -> MeshInstance3D:
	var grip = actor.get_node("Body/Chest/Grip")
	var selected = PROPS[(slot-1) % PROPS.size()]
	for item in grip.get_children():
		item.visible = item.name == selected
	actor.set_meta("prop", selected)
	return grip.get_node(NodePath(selected))

func saw_pose(actor: Node3D, time: float):
	var chest = actor.get_node("Body/Chest")
	var grip = chest.get_node("Grip")
	var sweep = sin(time*13.0)
	chest.rotation.y += sweep*0.24
	grip.rotation += Vector3(0.038*sin(time*122.0),0.14+sweep*0.23,-0.5+0.15*sweep)
	grip.position.z += 0.1+0.021*sin(time*99.0)

func muzzle(actor: Node3D) -> Vector3:
	var prop = actor.get_node("Body/Chest/Grip").get_node(NodePath(actor.get_meta("prop")))
	return prop.to_global(Vector3(0, 0.018, 0.97))

static func attack_reach(phase: float, distance: float) -> float:
	var reach = 1.0-smoothstep(0.84,1.92,distance)
	return reach*(0.62+0.38*sin(phase*1.5))

func pose(actor: Node3D, phase: float, stride: float, recoil: float, attack: float):
	var kind: int = actor.get_meta("kind")
	var body: Node3D = actor.get_node("Body")
	var chest: Node3D = body.get_node("Chest")
	var head: Node3D = chest.get_node("Head")
	var swing := sin(phase) * stride
	var passing := cos(phase) * stride
	var breath := sin(phase + 0.5)
	if kind == DOG:
		body.position = Vector3(0,0.094*swing*swing,0.19*attack)
		chest.rotation.x = 0.14*swing
		head.rotation.x = -0.22*swing-0.1-0.21*attack
		head.get_node("Jaw").rotation.x = 0.22+0.15*breath+0.34*attack
		head.get_node("EarL").rotation.x = 0.32*passing
		head.get_node("EarR").rotation.x = 0.26*passing
		chest.get_node("Tail").rotation.y = 0.48*sin(phase*0.68)
		chest.get_node("FrontL").rotation.x = 0.74*swing
		chest.get_node("FrontR").rotation.x = 0.74*swing+0.35*passing
		chest.get_node("HindL").rotation.x = -0.74*swing
		chest.get_node("HindR").rotation.x = -0.74*swing-0.35*passing
		return
	if kind == SPIDER:
		_crawl(body, chest, head, swing, passing, breath, attack)
		return
	var reach := [0.47, 0.37, 0.61, 0.32, 0.36, 0.44, 0.34, 0.38, 0.51, 0.35, 0.3, 0.0, 0.55, 0.34,
		0.55, 0.38, 0.45, 0.42, 0.35, 0.41, 0.43, 0.33, 0.0, 0.43, 0.65, 0.34, 0.57, 0.44, 0.37,
		0.42, 0.58, 0.38][kind] as float
	# Lift the trailing heel just before the knee comes through.
	_step(body.get_node("Left"), body.get_node("Left/BootL"), swing, passing, reach)
	_step(body.get_node("Right"), body.get_node("Right/BootR"), -swing, -passing, reach)
	body.position = Vector3(0.043 * passing, 0.047 * passing * passing, 0.14 * attack)
	chest.position.y = 0.69 + 0.014 * breath - 0.055 * attack
	chest.rotation = Vector3(0.053 * stride + 0.26 * attack - 0.10 * recoil, -0.13 * swing, -0.062 * passing)
	head.rotation = Vector3(-0.15 - 0.021 * breath - 0.052 * stride - 0.14 * attack, 0.09 * swing, 0.047 * passing)
	if kind == 0:
		head.get_node("ClosedEyes").visible = false
		body.rotation = Vector3.ZERO
		body.scale = Vector3.ONE
		var grip: Node3D = chest.get_node("Grip")
		grip.rotation = Vector3(-0.063 * stride - 0.067 * recoil, 0.12 * swing, 0.051 * passing)
		grip.position.z = 0.026 - 0.104 * recoil
		return
	head.rotation.z += 0.071 * sin(phase + kind)
	head.get_node("Jaw").rotation.x = 0.103 * breath + 0.27 * attack
	_reach(chest.get_node("SleeveL"), chest.get_node("SleeveL/HandL"), swing, passing, attack)
	_reach(chest.get_node("SleeveR"), chest.get_node("SleeveR/HandR"), -swing, -passing, attack)
	if kind == CONDUCTOR:
		var lantern = chest.get_node("SleeveL/HandL/Lantern")
		lantern.rotation.x = -0.33*passing + 0.18*breath
	if kind == MAGICIAN or kind == NECROMANCER:
		chest.get_node("Cape").rotation.x = 0.12 + 0.18*stride + 0.06*breath
	if kind == MAGICIAN:
		chest.get_node("SleeveL/HandL/Wand").rotation.z = 0.22*breath - 0.45*attack
	if kind == THIEF:
		chest.get_node("LootSack").rotation.z = 0.24*swing
	if kind == NECROMANCER:
		var staff = chest.get_node("SleeveR/HandR/SkullStaff")
		staff.rotation = Vector3(0.21*swing + 0.22*passing - 0.16, 0, -0.13)
	if kind == SURFER:
		chest.get_node("SleeveL").rotation.y = 0.0
		var board = body.get_node("Surfboard")
		board.position = Vector3(-0.77,1.26,0.51)
		board.rotation = Vector3(0.07,-0.58,0.19+0.07*swing)
	if kind == LIFEGUARD:
		var buoy = chest.get_node("RescueFloat")
		buoy.position = Vector3(0.68,0.52,0.7)
		buoy.rotation = Vector3(0.1*swing,0.21,-0.43)
	if kind == CAPTAIN:
		head.get_node("SkipperCap").rotation.z = 0.09+0.047*passing
	if kind == SECURITY_GUARD:
		head.get_node("PatrolCap").rotation.z = -0.07 + 0.045*passing
	if kind == SHOPAHOLIC:
		chest.get_node("SleeveL/HandL/BagL").rotation.x = -0.29*passing - 0.17*swing
		chest.get_node("SleeveR/HandR/BagR").rotation.x = 0.29*passing + 0.17*swing
	if kind == MASCOT:
		head.get_node("EarL").rotation.z = 0.22 + 0.18*passing + 0.11*breath
		head.get_node("EarR").rotation.z = -0.13 + 0.14*passing - 0.08*breath
	var bell = chest.get_node_or_null("SleeveL/HandL/Bell")
	if bell:
		bell.rotation.x = -0.18*passing

func surf(actor: Node3D, phase: float, glide: float):
	pose(actor,phase,0,0,0)
	var body = actor.get_node("Body")
	var board = body.get_node("Surfboard")
	var chest = body.get_node("Chest")
	body.position.y += glide*(0.14+0.035*sin(phase))
	board.position = board.position.lerp(Vector3(0,-0.075,0),glide)
	board.rotation = board.rotation.lerp(Vector3(PI/2,0,0),glide)
	chest.position.y -= 0.15*glide
	chest.rotation.y += 0.72*glide
	chest.rotation.z += 0.21*glide*sin(phase)
	chest.get_node("Head").rotation.y -= 0.58*glide
	chest.get_node("SleeveL").rotation.y = -1.32*glide

func _crawl(body, chest, head, swing: float, passing: float, breath: float, attack: float):
	body.position = Vector3(0.026*passing, 0.026*swing*swing, 0.24*attack)
	head.rotation = Vector3(-0.15 - 0.05*breath - 0.18*attack, 0.07*swing, 0.04*passing)
	head.get_node("Jaw").rotation.x = 0.12*breath + 0.43*attack
	# Alternating sets of four feet: lift on recovery, sweep back while planted.
	for side in [-1, 1]:
		var suffix = "L" if side < 0 else "R"
		var legs = [chest.get_node("Sleeve"+suffix), chest.get_node("Middle"+suffix),
			chest.get_node("Flank"+suffix), body.get_node("Left" if side < 0 else "Right")]
		var direction := 1.0
		for leg in legs:
			var lift := maxf(0, passing * direction * side)
			leg.rotation = Vector3(0, 0.31*direction*swing, side*0.23*lift)
			leg.get_child(0).rotation.z = side*0.23*lift
			direction = -direction

func spit_pose(actor: Node3D, progress: float):
	var chest = actor.get_node("Body/Chest")
	var gulp = sin(PI*progress)
	chest.rotation.x += 0.42*progress-0.31*gulp
	chest.get_node("Head").rotation.x += 0.23*progress-0.22*gulp
	chest.get_node("Head/Jaw").rotation.x += 0.6*gulp

func dance(actor: Node3D, phase: float):
	var chest = actor.get_node("Body/Chest")
	var beat = sin(phase)
	chest.position.y += 0.067*absf(beat)
	chest.rotation.z += 0.23*beat
	chest.get_node("Head").rotation.z -= 0.36*beat
	chest.get_node("SleeveL").rotation.x -= 0.62+0.97*beat
	chest.get_node("SleeveR").rotation.x -= 0.62-0.97*beat

func toll(actor: Node3D, progress: float):
	var chest = actor.get_node("Body/Chest")
	var lift = smoothstep(0,0.42,progress) - smoothstep(0.78,1,progress)
	chest.rotation.y = -0.28*lift
	chest.get_node("Head").rotation.x -= 0.2*lift
	chest.get_node("Head/Jaw").rotation.x += 0.55*lift
	chest.get_node("SleeveR").rotation.x = -0.64*lift
	chest.get_node("SleeveL").rotation.x = -1.32*lift
	chest.get_node("SleeveL/HandL/Bell").rotation.x = lift*(1.12+0.67*sin(progress*TAU*2.0))

func shoulder_charge(actor: Node3D, lean: float, dazed: float):
	var chest = actor.get_node("Body/Chest")
	chest.position.y -= 0.17*lean + 0.1*dazed
	chest.rotation += Vector3(0.45*lean,0.44*lean,0.08*lean)
	chest.get_node("Head").rotation.x += 0.42*dazed - 0.25*lean
	chest.get_node("SleeveL").rotation.x += 1.62*lean + dazed
	chest.get_node("SleeveR").rotation.x += 0.47*lean + dazed

func unearth(actor: Node3D, progress: float):
	var chest = actor.get_node("Body/Chest")
	var lift = smoothstep(0.0,0.6,progress)
	var slam = smoothstep(0.72,1.0,progress)
	chest.rotation.x += 0.45*slam - 0.2*lift
	chest.position.y -= 0.2*slam
	chest.get_node("Head/Jaw").rotation.x += 0.5*lift
	for sleeve in ["SleeveL","SleeveR"]:
		chest.get_node(sleeve).rotation.x = -1.32*lift + 2.12*slam

# The two lids sit inside the Blender model's glasses and inherit head motion.
func _closed_eyes(head: Node3D):
	var lids = group(head)
	lids.name = "ClosedEyes"
	for side in [-1,1]:
		var center = Vector3(side*0.148,0.202,0.379)
		ball(lids,center,Vector3(0.244,0.246,0.124),"ffb673")
		for half in [-1,1]:
			var line = ball(lids,center+Vector3(half*0.038,-0.01,0.061),Vector3(0.096,0.026,0.022),"421f28")
			line.rotation.z = half*0.32

func reset_granny(actor: Node3D):
	pose(actor,0,0,0,0)
	actor.get_node("FootRing").scale = Vector3.ONE
	var shadow = actor.get_node("FootShadow")
	shadow.position = Vector3(0,0.038,0)
	shadow.rotation = Vector3.ZERO
	shadow.scale = Vector3(1.055,1,0.88)

# Layer the reaction over the current stride without moving the gameplay root.
func flinch(actor: Node3D, push: Vector3, elapsed: float):
	var body: Node3D = actor.get_node("Body")
	var local = push.rotated(Vector3.UP,-actor.rotation.y)
	var recoil = smoothstep(0.0,0.085,elapsed) * (1.0-smoothstep(0.085,0.26,elapsed))
	var rebound = sin(PI*smoothstep(0.2,FLINCH_TIME,elapsed))
	var lean = 0.35*recoil - 0.12*rebound
	body.rotation = Vector3(local.z,0,-local.x)*lean
	body.position += local*0.16*recoil + Vector3.UP*0.15*sin(PI*minf(1,elapsed/0.24))
	var squash = 0.15*recoil - 0.07*rebound
	body.scale = Vector3(1+squash*0.5,1-squash,1+squash*0.5)
	body.get_node("Chest/Head/ClosedEyes").visible = elapsed < 0.21
	body.get_node("Chest/Head").rotation.x -= lean*0.85
	body.get_node("Chest/Grip").rotation.x -= lean*0.7

func fall_back(actor: Node3D, push: Vector3, elapsed: float):
	pose(actor,0,0,0,0)
	var body: Node3D = actor.get_node("Body")
	var local = push.rotated(Vector3.UP,-actor.rotation.y)
	var turn = atan2(-local.x,-local.z)
	var flight = minf(1,elapsed/LAND_TIME)
	var fall = smoothstep(0.09,LAND_TIME,elapsed)
	var hop = 4*flight*(1-flight)
	var bounce = sin(PI*clampf((elapsed-LAND_TIME)/0.23,0,1))
	var settle = smoothstep(LAND_TIME,LAND_TIME+0.38,elapsed)
	var lift = 0.43*fall + 0.82*hop + 0.14*bounce
	body.position = local*(0.36*fall) + Vector3.UP*lift
	body.rotation = Vector3(-PI/2*fall+0.12*bounce,turn*smoothstep(0,0.29,elapsed),0.17*hop)
	body.get_node("Chest/Head/ClosedEyes").visible = true
	body.get_node("Chest/Head").rotation = Vector3(0.12*fall-0.42*hop,0.38*settle,0.09*hop)
	body.get_node("Chest/Grip").rotation = Vector3(0.64*settle-0.28*hop,0.45*fall,0.22*settle)
	body.get_node("Left").rotation.x = -1.05*hop+0.35*settle-0.23*bounce
	body.get_node("Right").rotation.x = -0.39*hop+0.29*settle
	body.get_node("Left/BootL").rotation.x = 0.65*hop
	body.get_node("Right/BootR").rotation.x = 0.38*hop
	actor.get_node("FootRing").visible = false
	var shadow = actor.get_node("FootShadow")
	shadow.rotation.y = turn
	shadow.position = local*fall*1.52 + Vector3.UP*0.038
	shadow.scale = Vector3(1.055+0.45*fall,1,0.88+2.42*fall)

func _step(leg: Node3D, boot: Node3D, swing: float, passing: float, reach: float):
	var lift := maxf(passing, 0.0)
	leg.rotation.x = -reach * swing - 0.19 * lift
	boot.rotation.x = 0.56 * lift - 0.19 * leg.rotation.x

func _reach(arm: Node3D, hand: Node3D, swing: float, passing: float, attack: float):
	arm.rotation.x = 0.13 + 0.21 * swing - 0.53 * attack
	hand.rotation.x = 0.22 * passing + 0.27 * attack
