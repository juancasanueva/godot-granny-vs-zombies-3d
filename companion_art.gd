extends "res://shapes.gd"

const DOG = 1
const CAT = 2
const DRONE = 3
const MEDIC = 4
const INK = "251f38"
const CREAM = "fff2d6"
const GOLD = "ffb42c"
const MINT = "+3ff8cd"

func build(parent: Node3D, kind: int, tint: Color) -> Node3D:
	var model: Node3D = group(parent)
	model.set_meta("kind", kind)
	shade(model, Vector3(0, 0.035, 0), 0.66, 0.92 if kind in [DOG, CAT] else 0.54)
	var body: Node3D = group(model)
	body.name = "Body"
	var dye := tint.to_html(false)
	match kind:
		DOG, CAT:
			_pet(body, dye, kind == CAT)
		DRONE:
			_drone(body, dye)
		MEDIC:
			_medic(body, dye)
	animate(model, 0.0, false, 0.0)
	return model

func _eyes(head, width: float, depth: float, iris: String):
	for side in [-1, 1]:
		var eye = group(head, Vector3(side * width, 0.015, depth))
		eye.name = "EyeL" if side < 0 else "EyeR"
		ball(eye, Vector3.ZERO, Vector3(0.135, 0.163, 0.098), iris)
		ball(eye, Vector3(0, 0, 0.03), Vector3(0.094, 0.137, 0.08), INK)
		ball(eye, Vector3(-0.018, 0.032, 0.065), Vector3.ONE * 0.039, "+ffffff")

func _pet(body, dye: String, cat: bool):
	var fur := "454368" if cat else "e58033"
	var patch := "292747" if cat else "bb5026"
	ball(body, Vector3(0, 0.48, -0.08), Vector3(0.65, 0.61, 1.04), fur)
	ball(body, Vector3(0, 0.44, 0.21), Vector3(0.57, 0.56, 0.55), CREAM)
	for side in [-1, 1]:
		var label := "Left" if side < 0 else "Right"
		for front in [true, false]:
			var leg = group(body, Vector3(side * 0.172, 0.395, 0.21 if front else -0.36))
			leg.name = label if front else "Hind" + label
			ball(leg, Vector3(0, -0.112, 0), Vector3(0.226, 0.37, 0.236), fur)
			ball(leg, Vector3(0, -0.289, 0.026), Vector3(0.239, 0.212, 0.284), CREAM).name = "Foot"

	var tail = group(body, Vector3(0, 0.48, -0.5))
	tail.name = "Tail"
	if cat:
		ball(tail, Vector3(0, 0.27, -0.14), Vector3(0.14, 0.81, 0.14), fur).rotation.x = -0.36
		ball(tail, Vector3(0, 0.61, -0.18), Vector3(0.14, 0.29, 0.14), patch).rotation.x = 0.99
		ball(tail, Vector3(0, 0.67, -0.07), Vector3.ONE * 0.158, CREAM)
	else:
		ball(tail, Vector3(0, 0.13, -0.18), Vector3(0.216, 0.45, 0.216), fur).rotation.x = -0.89
		ball(tail, Vector3(0, 0.25, -0.32), Vector3.ONE * 0.209, CREAM)

	# Broad neckerchief with a trailing knot visible from the chase camera.
	ball(body, Vector3(0, 0.635, 0.245), Vector3(0.783, 0.286, 0.8), dye)
	var ribbon = group(body, Vector3(0, 0.755, -0.02))
	ribbon.name = "Ribbon"
	for side in [-1, 1]:
		var end = group(ribbon)
		end.rotation.y = side * 0.37
		ball(end, Vector3(0, 0, -0.207), Vector3(0.2, 0.124, 0.53), dye)
	ball(ribbon, Vector3.ZERO, Vector3.ONE * 0.23, dye)
	ball(body, Vector3(0, 0.514, 0.6), Vector3.ONE * 0.146, GOLD)
	var head = group(body, Vector3(0, 0.936, 0.343))
	head.name = "Head"
	ball(head, Vector3.ZERO, Vector3(0.864, 0.73, 0.721), fur)
	if not cat:
		ball(head, Vector3(0, 0.085, 0.263), Vector3(0.174, 0.48, 0.207), CREAM)
		ball(head, Vector3(0, -0.212, 0.356), Vector3(0.105, 0.16, 0.089), "f06876")
	for side in [-1, 1]:
		var ear = group(head, Vector3(side * 0.267, 0.229, 0))
		ear.name = "EarL" if side < 0 else "EarR"
		ear.rotation.z = -side * 0.37
		tube(ear, Vector3(0, 0.095, 0), 0.181, 0.027, 0.393, patch, 8)
		tube(ear, Vector3(0, 0.098, 0.047), 0.125, 0.015, 0.27, "ff9991", 8)
		ball(head, Vector3(side * 0.083, -0.12, 0.32), Vector3(0.266, 0.22, 0.205), CREAM)
		if cat:
			for slope in [-1, 1]:
				var whisker = box(head, Vector3(side * 0.31, -0.122 + slope * 0.039, 0.308),
					Vector3(0.33, 0.018, 0.02), CREAM)
				whisker.rotation.z = side * slope * 0.17
		else:
			ball(head, Vector3(side * 0.177, 0.164, 0.274), Vector3(0.108, 0.059, 0.061), CREAM)
	_eyes(head, 0.183, 0.307, "62e1ac" if cat else CREAM)
	ball(head, Vector3(0, -0.058, 0.426), Vector3(0.132, 0.091, 0.092), "ff899c" if cat else INK)

func _drone(body, dye: String):
	ball(body, Vector3.ZERO, Vector3(0.86, 0.708, 0.708), dye)
	ball(body, Vector3(0, -0.095, 0), Vector3(0.802, 0.56, 0.635), CREAM)
	# A single glass eye with a glowing rim and a pair of catchlights.
	hoop(body, Vector3(0, 0, 0.29), 0.236, 0.05, INK).rotation.x = PI / 2
	hoop(body, Vector3(0, 0, 0.334), 0.193, 0.023, MINT).rotation.x = PI / 2
	var lens = group(body, Vector3(0, 0, 0.327))
	lens.name = "Lens"
	ball(lens, Vector3.ZERO, Vector3(0.38, 0.38, 0.25), "153052")
	ball(lens, Vector3(-0.047, 0.06, 0.1), Vector3.ONE * 0.096, "+edffff")
	ball(lens, Vector3(0.058, 0.001, 0.119), Vector3.ONE * 0.043, MINT)
	tube(body, Vector3(0, 0.373, -0.07), 0.021, 0.021, 0.25, INK)
	ball(body, Vector3(0, 0.512, -0.07), Vector3.ONE * 0.117, MINT)
	for side in [-1, 1]:
		var pod = group(body, Vector3(side * 0.56, 0.09, 0))
		box(pod, Vector3(-side * 0.17, -0.046, 0), Vector3(0.36, 0.097, 0.123), INK)
		hoop(pod, Vector3.ZERO, 0.232, 0.049, dye)
		hoop(pod, Vector3(0, -0.037, 0), 0.231, 0.022, MINT)
		tube(pod, Vector3.ZERO, 0.077, 0.062, 0.17, INK)
		ball(pod, Vector3(0, 0.076, 0), Vector3(0.407, 0.034, 0.09), CREAM).name = "Rotor"
		pod.name = "Left" if side < 0 else "Right"

func _plus(parent, at: Vector3):
	box(parent, at, Vector3(0.216, 0.072, 0.056), MINT)
	box(parent, at, Vector3(0.072, 0.216, 0.055), MINT)

func _medic(body, dye: String):
	var skin := "a9593c"
	var hair := "492636"
	ball(body, Vector3(0, 0.565, 0), Vector3(0.58, 0.656, 0.466), dye)
	ball(body, Vector3(0, 0.777, 0.067), Vector3(0.42, 0.216, 0.397), CREAM)
	box(body, Vector3(0, 0.61, -0.243), Vector3(0.52, 0.43, 0.229), INK)
	box(body, Vector3(0, 0.609, -0.349), Vector3(0.46, 0.35, 0.086), dye)
	_plus(body, Vector3(0, 0.612, -0.398))
	var head = group(body, Vector3(0, 1.096, 0.031))
	head.name = "Head"
	ball(head, Vector3(0, 0.02, -0.081), Vector3(0.768, 0.664, 0.648), hair)
	ball(head, Vector3.ZERO, Vector3(0.695, 0.594, 0.623), skin)
	_eyes(head, 0.134, 0.27, CREAM)
	ball(head, Vector3(0, -0.102, 0.282), Vector3(0.122, 0.059, 0.047), CREAM)
	for side in [-1, 1]:
		var label := "Left" if side < 0 else "Right"
		ball(head, Vector3(side * 0.325, -0.041, -0.113), Vector3.ONE * 0.225, hair)
		var leg = group(body, Vector3(side * 0.127, 0.401, 0))
		leg.name = label
		tube(leg, Vector3(0, -0.143, 0), 0.095, 0.119, 0.341, "3d4665")
		ball(leg, Vector3(0, -0.294, 0.042), Vector3(0.247, 0.214, 0.344), INK).name = "Foot"
		var arm = group(body, Vector3(side * 0.269, 0.738, 0))
		arm.name = "Arm" + label
		ball(arm, Vector3(0, -0.106, 0), Vector3(0.21, 0.349, 0.211), CREAM)
		ball(arm, Vector3(0, -0.292, 0), Vector3.ONE * 0.192, "4cdcc2")
	ball(head, Vector3(0, 0.238, -0.054), Vector3(0.826, 0.385, 0.735), dye)
	ball(head, Vector3(0, 0.159, 0.233), Vector3(0.722, 0.074, 0.462), CREAM)
	ball(head, Vector3(0, 0.299, 0.294), Vector3(0.267, 0.272, 0.093), INK)
	_plus(head, Vector3(0, 0.299, 0.344))

# Pose from absolute time so shop previews and the active companion can share the art.
func animate(model: Node3D, time: float, moving: bool, action: float):
	var body: Node3D = model.get_node("Body")
	var kind: int = model.get_meta("kind")
	var breath := sin(time * 3.8)
	if kind == DRONE:
		body.position = Vector3(0, 1.55 + breath * 0.072, -0.097 * action)
		body.rotation.x = (0.18 if moving else 0.0) - 0.135 * action
		body.rotation.z = 0.062 * sin(time * 2.2)
		body.get_node("Left/Rotor").rotation.y = time * 38
		body.get_node("Right/Rotor").rotation.y = -time * 38
		body.get_node("Lens").scale = Vector3.ONE * (1.0 + action * 0.24)
		return

	var step := sin(time * (11.0 if kind == MEDIC else 15.0)) if moving else 0.0
	body.position.y = step * step * 0.042
	body.get_node("Left").rotation.x = 0.61 * step
	body.get_node("Right").rotation.x = -0.61 * step
	var head: Node3D = body.get_node("Head")
	head.rotation.z = sin(time * 1.9) * (0.034 if moving else 0.108)
	head.rotation.x = -0.092 + breath * 0.049
	var blink := 1.0 - 0.93 * maxf(0.0, 1.0 - absf(fposmod(time, 3.9) - 3.6) * 11.0)
	head.get_node("EyeL").scale.y = blink
	head.get_node("EyeR").scale.y = blink
	if kind == MEDIC:
		body.get_node("ArmLeft").rotation = Vector3(-step * 0.54, 0, -0.24 - action * 2.24)
		body.get_node("ArmRight").rotation = Vector3(step * 0.54, 0, 0.24 + action * 2.24)
		head.rotation.x -= action * 0.21
		return

	body.get_node("HindLeft").rotation.x = -step * 0.61
	body.get_node("HindRight").rotation.x = step * 0.61
	body.get_node("Ribbon").rotation.x = 0.14 + 0.102 * breath + 0.2 * absf(step)
	body.get_node("Tail").rotation.y = 0.62 * sin(time * (4 if kind == CAT else 12))
	head.get_node("EarL").rotation.x = 0.16 * step - action * 0.41
	head.get_node("EarR").rotation.x = -0.16 * step - action * 0.41
	if kind == CAT:
		body.position.y += action * 0.182
		head.rotation.x += action * 0.33
	else:
		body.position.z = action * 0.193
		head.rotation.x -= action * 0.29
