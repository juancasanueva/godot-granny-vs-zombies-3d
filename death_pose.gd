extends RefCounted

# One rig, driven by StreetFX's simulation time rather than independent tweens.
var actor: Node3D
var body: Node3D
var chest: Node3D
var head: Node3D
var shadow: MeshInstance3D
var meshes: Array
var initial := {}
var start: Vector3
var stride: Vector3
var squash: Vector3
var push: Vector3
var hit: Vector3
var dog: bool
var lead: float
var facing: float
var turn: float
var landing := 0.56
var slide := 0.58
var spring := 1.0

func _init(target: Node3D, direction: Vector3, dog_kind: int):
	actor = target
	body = actor.get_node("Body")
	chest = body.get_node("Chest")
	head = chest.get_node("Head")
	shadow = actor.get_node("FootShadow")
	# Attack markers are siblings of Body and can be freed before the fade.
	meshes = body.find_children("*","MeshInstance3D",true,false)
	meshes.append(shadow)
	start = actor.position
	stride = body.position
	squash = body.scale
	push = Vector3(direction.x,0,direction.z).normalized()
	if push.is_zero_approx():
		push = -actor.basis.z.normalized()
	hit = push.rotated(Vector3.UP,-actor.rotation.y)
	# Let the current stride break the tie on straight hits, without an RNG draw.
	lead = -1.0 if hit.x+stride.x*3.0 < 0 else 1.0
	facing = 1.0 if hit.z > 0 else -1.0
	turn = atan2(hit.x*facing,hit.z*facing)
	dog = actor.get_meta("kind") == dog_kind
	if dog:
		landing = 0.36
		slide = 0.73
	elif actor.scale.x < 0.7:
		landing = 0.38
		slide = 0.93
		spring = 1.45
	elif actor.scale.x > 1.2:
		landing = 0.70
		slide = 0.31
		spring = 0.48

# Blend from the actual attack or run pose, never from the previous effect frame.
func _joint(part: Node3D, target: Vector3, blend: float):
	if not initial.has(part):
		initial[part] = part.rotation
	part.rotation = initial[part].lerp(target,blend)

func step(age: float, remaining: float):
	var t = age/landing
	var snap = smoothstep(0,0.09,age)*(1.0-smoothstep(0.09,0.32,age))
	var blend = smoothstep(0,0.15,age)
	var drop = clampf((t-0.18)/0.82,0,1)
	var fall = drop*drop
	var arc = 4.0*drop*(1.0-drop)
	var bounce = sin(PI*clampf((age-landing)/0.21,0,1))
	var settle = smoothstep(landing,landing+0.35,age)
	var travel = 0.34*smoothstep(0,0.14,age)+0.51*smoothstep(0,1,t)+0.15*settle
	actor.position = start+push*slide*travel
	var lean = Basis(Vector3.UP.cross(hit),0.24*snap)
	# The boots are slimmer than the torso and head, so land heels first.
	var tilt = (PI/2-0.10)*fall - 0.09*spring*bounce
	var height = 0.35 if facing > 0 else 0.29
	var axis = Vector3.UP.cross(hit)
	var twist = turn*smoothstep(0.14,0.94,t)+lead*0.19*arc
	if dog:
		axis = Vector3.FORWARD*lead
		twist = 0.22*lead*arc
		tilt += 0.10*fall
		height = 0.42
	body.basis = lean*Basis(axis,tilt)*Basis(Vector3.UP,twist)
	body.scale = squash.lerp(Vector3.ONE,blend)
	var lift = height*fall+spring*(0.14*snap+0.32*arc+0.13*bounce)
	body.position = stride*(1.0-blend)+Vector3.UP*lift
	var slump = smoothstep(0.52,1.04,t)
	_joint(chest,Vector3(0.19*arc,lead*0.24*arc,0.08*lead*slump),blend)
	var toss = Vector3(hit.z,0,-hit.x)*0.43*snap
	var roll = lead*(0.24*arc+(-0.14 if dog else 0.51)*settle)
	_joint(head,toss+Vector3(-0.25*arc+0.17*bounce,roll,-0.13*lead*slump),blend)
	_joint(head.get_node("Jaw"),Vector3(0.57*snap+0.31*arc+0.24*bounce+0.09*slump,0,0),blend)
	if dog:
		_dog_pose(blend,arc,bounce,slump)
	else:
		_stagger(t,arc,bounce,slump)
	_shadow(fall)
	if remaining < 0.4:
		for part in meshes:
			part.transparency = 1.0-smoothstep(0,0.4,remaining)

func _stagger(t: float, arc: float, bounce: float, slump: float):
	for side in [-1,1]:
		var left = side < 0
		var suffix = "L" if left else "R"
		var arm = chest.get_node("Sleeve"+suffix)
		var leg = body.get_node("Left" if left else "Right")
		var first = side == lead
		var delay = 0.0 if first else 0.13
		var reach = smoothstep(delay,0.44+delay,t)
		var trail = smoothstep(delay+0.10,0.52+delay,t)
		var kick = (0.95 if first else 0.44)*arc+0.21*bounce
		# The leading arm flies wide first; both hands clear the ground face-down.
		var spread = 1.08 if facing > 0 else 1.71
		var sweep = side*(spread*slump+0.83*arc)
		var droop = (0.41 if first else -0.22)*slump
		_joint(arm,Vector3(droop-0.76*kick,sweep,0),reach)
		_joint(arm.get_node("Hand"+suffix),Vector3(0.54*arc,side*0.18*slump,0.39*side*bounce),trail)
		_joint(leg,Vector3(-kick,-0.26*side*slump,side*0.18*slump),reach)
		_joint(leg.get_node("Boot"+suffix),Vector3(0.83*kick,side*0.25*slump,0),trail)

func _dog_pose(blend: float, arc: float, bounce: float, slump: float):
	for side in [-1,1]:
		var suffix = "L" if side < 0 else "R"
		var kick = (0.92 if side == lead else 0.51)*arc+0.27*bounce
		_joint(chest.get_node("Front"+suffix),Vector3(-kick-0.37*slump,0,0),blend)
		_joint(chest.get_node("Hind"+suffix),Vector3(kick+0.22*slump,0,0),blend)
		_joint(head.get_node("Ear"+suffix),Vector3(-kick,0,0.26*side*slump),blend)
	_joint(chest.get_node("Tail"),Vector3(0.55*bounce,lead*(0.73*arc-0.22*slump),0),blend)

func _shadow(fall: float):
	if dog:
		shadow.position.x = lead*0.65*fall
		shadow.scale.x = 1.055+0.75*fall
	else:
		shadow.position = hit*1.25*fall+Vector3.UP*0.038
		shadow.rotation.y = turn
		shadow.scale = Vector3(1.055+0.64*fall,1,0.88+1.94*fall)
