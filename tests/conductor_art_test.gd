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
	if art.CAST.size() <= 20 or not art.has_method("dress_passenger"):
		push_error("Missing Conductor and passenger costumes")
		quit(1)
		return
	var walker = art.actor(root,1)
	var passenger = art.actor(root,1)
	art.dress_passenger(passenger)
	check(passenger.get_meta("kind") == 1 and not walker.has_node("Body/Chest/Head/PassengerHat"),
		"Dressing a passenger does not change ordinary Walkers")
	var bag = passenger.get_node("Body/Chest/SleeveR/HandR/Suitcase")
	var hat = passenger.get_node("Body/Chest/Head/PassengerHat")
	check(hat.mesh.surface_get_material(0).vertex_color_use_as_albedo,"Vertex-painted travel hat")
	var resting = bag.global_position
	art.pose(passenger,1,1,0,1)
	check(resting.distance_to(bag.global_position) > 0.1,"The suitcase travels with the hand")
	var boss = art.actor(root,20)
	var body = boss.get_node("Body")
	check(boss.scale.x > 1.8*walker.scale.x and body.scene_file_path == "res://models/cast/conductor.glb",
		"The Conductor towers over his passengers")
	var head = body.get_node("Chest/Head")
	check(head.has_node("PeakedCap") and head.mesh.surface_get_material(1).emission_enabled,
		"Uniform cap and glowing eyes")
	check(not body.has_node("PassengerHat") and not body.has_node("Suitcase"),"No spare luggage on the boss")
	var lantern = body.get_node("Chest/SleeveL/HandL/Lantern")
	var height = lantern.global_position.y
	var jaw = head.get_node("Jaw")
	var angle = jaw.rotation.x
	art.unearth(boss,0.6)
	check(lantern.global_position.y > height+0.5 and jaw.rotation.x > angle,"Signal the next arrival")
	art.pose(boss,0,0,0,0)
	var start = head.global_position
	art.shoulder_charge(boss,1,0)
	check(head.global_position.z > start.z+0.4,"Lean into the charge")
	art.pose(boss,0,0,0,0)
	check(head.global_position.is_equal_approx(start),"Return to the normal stance")
	quit(int(failed))
