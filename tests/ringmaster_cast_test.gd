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
	if art.CAST.size() <= 19:
		push_error("Missing giant Ringmaster actor")
		quit(1)
		return
	var boss: Node3D = art.actor(root,19)
	var clown: Node3D = art.actor(root,14)
	check(boss.scale.x > 1.8*clown.scale.x,"The Ringmaster towers over regular Clowns")
	var body = boss.get_node("Body")
	check(body.scene_file_path == "res://models/cast/ringmaster.glb","Distinct boss model")
	var hat = body.get_node_or_null("Chest/Head/TopHat")
	check(hat != null and hat.mesh.surface_get_material(0).vertex_color_use_as_albedo,
			"Painted circus top hat")
	var left = body.get_node("Chest/SleeveL/HandL")
	var right = body.get_node("Chest/SleeveR/HandR")
	var jaw = body.get_node("Chest/Head/Jaw")
	var resting = [left.global_position.y,right.global_position.y,jaw.rotation.x]
	art.unearth(boss,0.6)
	check(left.global_position.y > resting[0]+0.5 and right.global_position.y > resting[1]+0.5
			and jaw.rotation.x > resting[2],"Lift both gloves and open the jaw to summon")
	art.pose(boss,0,0,0,0)
	var head = body.get_node("Chest/Head")
	var start = head.global_position.z
	art.shoulder_charge(boss,1,0)
	check(head.global_position.z > start+0.4,"Lean into the charge")
	art.pose(boss,0,0,0,0)
	check(is_equal_approx(left.global_position.y,resting[0]) and is_equal_approx(head.global_position.z,start),
			"Return to the normal stance")
	print("Ringmaster cast: ", "failed" if failed else "passed")
	quit(int(failed))
