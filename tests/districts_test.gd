extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, message):
	if not ok:
		push_error(message)
		failed = true

func press(game, key):
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = true
	game._unhandled_input(event)

func check_parking(map):
	var lots = map.blocks.filter(func(b): return b.kind=="lot")
	var paving_count = 0
	for node in map.street.find_children("*","MeshInstance3D",false,false):
		var mat = node.material_override
		var paving = mat is ShaderMaterial and mat.shader==preload("res://asphalt.gdshader") and mat.get_shader_parameter("parking")
		var stripe = node.mesh is BoxMesh and is_equal_approx(node.scale.x,0.12) and is_equal_approx(node.scale.y,0.012)
		var car = node.name.begins_with("Van") or node.name.begins_with("Coupe")
		if car and map.ring(Vector2(node.position.x,node.position.z))>0:
			continue # Decorative vehicles outside the loop.
		if not paving and not stripe and not car:
			continue
		var edge = -INF
		for v in node.mesh.get_faces():
			var p = node.transform*v
			edge = maxf(edge,map.ring(Vector2(p.x,p.z)))
		var part = "car" if car else ("asphalt" if paving else "stripe")
		check(edge<=-5.64, "Parking %s crosses the curved sidewalk in district %d" % [part,map.index])
		if paving:
			paving_count+=1
			check(edge>=-5.67, "Lot follows the curb instead of leaving a gap")
	check(paving_count==lots.size(), "Each lot has a paved surface")
	for label in map.street.find_children("*","Label3D",false,false):
		if label.text=="P":
			check(map.ring(Vector2(label.position.x,label.position.z))<=-5.95, "Parking sign inside lot")

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.visit_depot()
	if not "district" in game:
		push_error("Missing connected district maps")
		quit(1)
		return
	press(game, KEY_Q)
	check(game.level == 4, "Cycle back to the hardest district")
	press(game, KEY_R)
	var last_size = 0
	var last_count = 0
	var last_delay = 10.0
	for i in game.District.LEVELS.size():
		check(game.level == i, "Victory selects the next level")
		press(game, KEY_ENTER)
		game.step(3.1, Vector2.ZERO, false, false)
		var map = game.district
		check_parking(map)
		check(game.mode == "play" and map.index == i, "Board selected district")
		check(map.extent.x > max(30,last_size) and map.extent.y > 14, "Larger layout")
		last_size = map.extent.x
		var amount = game.remaining + game.enemies.size()
		check(amount > last_count, "More zombies at each difficulty")
		last_count = amount
		for crate in game.loot.crates:
			var spot = crate.node.position
			check(map.route(Vector2.ZERO,Vector2(spot.x,spot.z)).size()>1, "Reach supplies beyond the starting road")
		game.clear_round()
		if i == 0:
			# The gap between a parked pair used to accept unreachable targets.
			var goal = map.constrain(Vector3(24.645,0,-26.34841))
			game.hero.position = goal
			game.spawn(map.constrain(Vector3(13.53589,0,-26.2893)),1)
			for tick in 520:
				game.update_enemies(0.05)
				if game.health < game.max_health:
					break
			check(game.health < game.max_health, "Pursue around parked cars without sticking")
			game.clear_round()
			game.health = game.max_health
			game.shield = 0
		for place in map.stops:
			check(map.route(Vector2.ZERO,place).size() > 1, "Reach landmark %s" % place)
		for p in map.outline():
			var pos = Vector3(p.x,0,p.y)
			check(map.constrain(pos).is_equal_approx(pos) and game.ground(pos) < 0.01, "Continuous road and bends")
		var far = Vector3(0,0,-map.extent.y*2)
		game.hero.position = far
		game.track(1)
		check(game.camera.is_position_in_frustum(far), "Follow to the far street")
		game.approach()
		check(game.delay < last_delay, "Shorter spawn interval")
		last_delay = game.delay
		for e in game.enemies:
			var d = e.node.position.distance_to(far)
			check(d > 6 and d < 13, "Emergence follows player across the map")
		game.clear_round()
		game.spawn(Vector3.ZERO,1)
		for tick in 1400:
			game.update_enemies(0.05)
			if game.health < game.max_health:
				break
		check(game.health < game.max_health, "Zombie can cross the district around scenery")
		game.finish("won")
		press(game, KEY_ENTER)
		check(game.depot.is_visible_in_tree() and not map.street.is_visible_in_tree(),
			"Winning hides the district terrain behind the depot")
	check(game.level == 4, "Final level stays available")
	game.start()
	check(game.district.street.is_visible_in_tree() and not game.depot.is_visible_in_tree(),
		"Replaying the same district restores the street")
	game.finish("lost")
	press(game, KEY_ENTER)
	check(game.depot.is_visible_in_tree() and not game.district.street.is_visible_in_tree(),
		"Defeat hides the district terrain behind the depot")
	check(game.level == 4, "Retry same level after defeat")
	game.title()
	check(game.get_node("Neighborhood").visible, "Title restores its original backdrop")
	print("District routes and progression: ", "FAILED" if failed else "passed")
	quit(int(failed))
