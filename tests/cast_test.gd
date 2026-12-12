extends SceneTree

var failed := false

func check(ok: bool, rule: String):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	call_deferred("exercise")

func exercise():
	var art = load("res://cast.gd").new()
	if not art.has_method("pose") or not art.has_method("muzzle"):
		push_error("Missing animated cast")
		quit(1)
		return
	for kind in 4:
		var actor: Node3D = art.actor(root, kind)
		check(is_equal_approx(actor.scale.x, [1.0, 0.96, 0.8, 1.22][kind]), "Preserve actor sizes")
		var body: Node3D = actor.get_node("Body")
		check(body.scene_file_path.ends_with(".glb"), "Use a Blender model")
		var head: Node3D = body.get_node("Chest/Head")
		var foot: Node3D = body.get_node("Left/BootL")
		art.pose(actor, 0.0, 0.0, 0.0, 0.0)
		var idle := head.global_transform
		art.pose(actor, 1.0, 0.0, 0.0, 0.0)
		check(not head.global_transform.is_equal_approx(idle), "Breathe at rest")
		art.pose(actor, PI / 2, 1.0, 0.0, 0.0)
		var step := foot.global_position
		art.pose(actor, 3 * PI / 2, 1.0, 0.0, 0.0)
		check(absf(foot.global_position.z - step.z) > 0.14, "Step forward and back")
		art.pose(actor, 0.0, 0.0, 0.0, 0.0)
		if kind == 0:
			actor.position = Vector3(3, 0, 5)
			actor.rotation.y = PI / 2
			var tip: Vector3 = art.muzzle(actor)
			check(tip.x > 4 and tip.y > 0.9, "Follow facing in world space")
			art.pose(actor, 0.0, 0.0, 1.0, 0.0)
			check(art.muzzle(actor).x < tip.x and art.muzzle(actor).y > tip.y, "Kick up and back")
			if not art.has_method("equip"):
				check(false, "Missing selectable arcade props")
				continue
			var distinct := {}
			var names := [&"Preserver", &"Sherbet", &"Honeycomb", &"Blueberry", &"Pepper", &"Lime", &"Cherry", &"Melon", &"Fizz"]
			for i in names.size():
				var prop = art.equip(actor, i + 1)
				check(prop.name == names[i], "Select %s by its shop slot" % names[i])
				check(prop.get_index() == i, "Match the shop order under Grip")
				check(prop.visible and art.muzzle(actor).x > 4, "Active prop follows the grip")
				check(prop.material_override.vertex_color_use_as_albedo, "Keep the Blender paint")
				var active := 0
				for item in prop.get_parent().get_children():
					if item.visible:
						active += 1
				check(active == 1, "Only one item should be visible")
				distinct[prop.mesh] = true
			check(distinct.size() == names.size(), "Distinct arcade prop silhouettes")
			check(art.equip(actor, names.size() + 1).name == names[0], "Wrap back to Preserver")
		else:
			var hand: Node3D = body.get_node("Chest/SleeveL/HandL")
			var reach := hand.global_position.z
			art.pose(actor, 0.0, 0.0, 0.0, 1.0)
			check(hand.global_position.z > reach + 0.1, "Lunge and reach")
	print("Animated cast checks: ", "failed" if failed else "passed")
	quit(1 if failed else 0)
