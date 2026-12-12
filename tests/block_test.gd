extends SceneTree

# The dressed set must leave the entire playable rectangle clear.
const LANE := AABB(Vector3(-15.85, 0.15, -4.81), Vector3(31.7, 5, 9.62))

func _initialize():
	call_deferred("_check")

func _check():
	var stage := Node3D.new()
	root.add_child(stage)
	preload("res://block.gd").new().build(stage)
	var block := stage.get_node("Neighborhood")
	var required := ["Cottage", "Lantern", "Postbox", "Van", "Coupe", "Grate"]
	var failures := []
	for piece: MeshInstance3D in block.find_children("*", "MeshInstance3D", true, false):
		if piece.mesh == null:
			failures.append("Empty mesh: %s" % piece.name)
			continue
		var bounds := piece.global_transform * piece.get_aabb()
		if bounds.intersects(LANE):
			failures.append("Play area obstructed by %s" % piece.name)
		for model in required.duplicate():
			if piece.name.begins_with(model):
				var paint = piece.mesh.surface_get_material(0)
				if not paint.vertex_color_use_as_albedo:
					failures.append("Unpainted model: %s" % piece.name)
				required.erase(model)
	if not required.is_empty():
		failures.append("Missing models: %s" % ", ".join(required))
	if block.find_children("*", "OmniLight3D", true, false).is_empty():
		failures.append("Missing local lights")
	for failure in failures:
		push_error(failure)
	stage.free()
	quit(int(not failures.is_empty()))
