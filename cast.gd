extends "res://shapes.gd"

const CAST := [
	preload("res://models/cast/granny.glb"),
	preload("res://models/cast/walker.glb"),
	preload("res://models/cast/runner.glb"),
	preload("res://models/cast/brute.glb"),
]
const FLINCH_TIME = 0.42
const LAND_TIME = 0.59
const DOWN_TIME = 1.48
const PROPS = [&"Preserver", &"Sherbet", &"Honeycomb", &"Blueberry", &"Pepper", &"Lime", &"Cherry", &"Melon", &"Fizz"]

# The ground shadow stays still under the animated, squashable model.
func actor(parent, kind: int) -> Node3D:
	var root: Node3D = group(parent)
	root.scale *= [1.0, 0.96, 0.80, 1.22][kind]
	var shadow = shade(root, Vector3(0,0.038,0), 1.055, 0.88)
	if kind == 0:
		shadow.name = "FootShadow"
		hoop(root, Vector3(0,0.043,0), 0.69, 0.018, "+ffbb48").name = "FootRing"
	var body: Node3D = CAST[kind].instantiate()
	body.name = "Body"
	root.add_child(body)
	root.set_meta("kind", kind)
	for part in body.find_children("*", "MeshInstance3D", true, false):
		for i in part.mesh.get_surface_count():
			var dye: StandardMaterial3D = part.mesh.surface_get_material(i)
			dye.vertex_color_use_as_albedo = true
			dye.vertex_color_is_srgb = false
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
		equip(root, 1)
	pose(root, 0.0, 0.0, 0.0, 0.0)
	return root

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

func pose(actor: Node3D, phase: float, stride: float, recoil: float, attack: float):
	var kind: int = actor.get_meta("kind")
	var body: Node3D = actor.get_node("Body")
	var chest: Node3D = body.get_node("Chest")
	var head: Node3D = chest.get_node("Head")
	var swing := sin(phase) * stride
	var passing := cos(phase) * stride
	var breath := sin(phase + 0.5)
	var reach := [0.47, 0.37, 0.61, 0.32][kind] as float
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
	actor.get_node("FootRing").visible = true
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
