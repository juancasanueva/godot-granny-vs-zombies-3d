extends SceneTree

func _initialize():
	call_deferred("_check")

func _check():
	var scene = load("res://depot.gd")
	if scene == null:
		quit(1)
		return
	var depot = scene.new()
	root.add_child(depot)
	depot.position.x = 100
	depot.build()
	var failures := []
	for model in ["Booth", "Vendor", "Helicopter", "Rotor", "TailRotor", "BoardingRing"]:
		var part = depot.get_node_or_null(model)
		if not part is MeshInstance3D or part.mesh == null:
			failures.append("Missing depot landmark: " + model)
	if failures.is_empty():
		var ring := depot.get_node("BoardingRing") as MeshInstance3D
		if not Vector2(ring.position.x, ring.position.z).is_equal_approx(Vector2(4, 1.6)):
			failures.append("Boarding marker does not match the departure point")
		var rotor := depot.get_node("Rotor") as MeshInstance3D
		var tail := depot.get_node("TailRotor") as MeshInstance3D
		depot.animate(1.0/60.0)
		if not is_equal_approx(rotor.rotation.y, TAU*3.0/60.0):
			failures.append("Main rotor should spin three times per second")
		if not is_equal_approx(tail.rotation.z, TAU*5.0/60.0):
			failures.append("Tail rotor should spin five times per second")
	for failure in failures:
		push_error(failure)
	depot.free()
	quit(int(not failures.is_empty()))
