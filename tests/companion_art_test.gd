extends SceneTree

const Art = preload("res://companion_art.gd")
var failed := false

func check(ok: bool, rule: String):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	call_deferred("exercise")

func pose(model: Node3D) -> Array:
	var transforms := []
	for part in model.find_children("*", "MeshInstance3D", true, false):
		transforms.append(part.global_transform)
	return transforms

func has_color(model: Node3D, tint: Color) -> bool:
	for part in model.find_children("*", "MeshInstance3D", true, false):
		if part.material_override and part.material_override.albedo_color.is_equal_approx(tint):
			return true
	return false

func exercise():
	var art := Art.new()
	var depot := Node3D.new()
	root.add_child(depot)
	for kind in range(1, 5):
		var preview := art.build(depot, kind, Color("f52c84"))
		var idle := pose(preview)
		var model := art.build(depot, kind, Color("98ee44"))
		check(model.get_parent() == depot and model != preview, "Build independent models")
		check(has_color(preview, Color("f52c84")) and has_color(model, Color("98ee44")),
			"Keep each companion's accessory color")
		var body: Node3D = model.get_node("Body")
		if kind == 3:
			check(absf(body.get_node("Lens").global_position.y - 1.55) < 0.1, "Hover at shot height")
		else:
			var foot: MeshInstance3D = body.get_node("Left/Foot")
			check(is_zero_approx(foot.global_position.y - foot.scale.y / 2.0), "Stand on ground")
		model.position = Vector3(3, 0, 4)
		model.rotation.y = 0.9
		var placement := model.transform
		var rest := pose(model)
		art.animate(model, 0.45, false, 0.0)
		var breath := pose(model)
		check(breath != rest, "Animate at rest")
		art.animate(model, 0.45, true, 0.0)
		var walk := pose(model)
		check(walk != breath, "Animate movement")
		art.animate(model, 0.45, true, 1.0)
		check(pose(model) != walk, "Signal activation")
		art.animate(model, 0.45, true, 0.0)
		check(pose(model) == walk, "Reset action without accumulating motion")
		check(model.transform == placement and pose(preview) == idle, "Leave placement and preview alone")
	print("Companion art checks: ", "failed" if failed else "passed")
	quit(1 if failed else 0)
