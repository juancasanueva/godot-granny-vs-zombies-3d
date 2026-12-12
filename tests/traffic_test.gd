extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(condition, message):
	if not condition:
		push_error(message)
		failed = true

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.start()
	if not "traffic" in game.district:
		push_error("Road cars and movable barriers missing")
		quit(1)
		return
	for i in 3:
		game.level = i
		game.start()
		game.clear_round()
		game.delay = 30
		var map = game.district
		var traffic = map.traffic
		check(traffic.cars.size() >= 4, "Cars on the drivable streets")
		for car in traffic.cars:
			check(game.ground(car.position) < 0.01 and car.mesh != null, "Blender cars stand on asphalt")
			check(map.constrain(car.position).distance_to(car.position)>1, "Cars block walkers")
		check(traffic.gates.size() >= 4, "Paired barricades")
		var count = traffic.gates.size()
		var gate = traffic.gates[0]
		var at = gate.node.position
		check(gate.node.has_node("Placard"), "First gate has ROAD CLOSED plate")
		var old_cell = map._cell_projection(Vector2(at.x,at.z))
		check(map.grid.is_point_solid(old_cell), "Navigation starts blocked")
		game.hero.position = at+Vector3.RIGHT*1.35
		for j in 35:
			game.step(1./60,Vector2.ZERO,false,false,Vector2(-game.RIGHT.x,-game.NEAR.x))
		var moved = gate.node.position
		check(moved.x < at.x-1.0 and game.hero.position.x > moved.x+0.65,"Walking pushes, not clips")
		var cell = map._cell_projection(Vector2(moved.x,moved.z))
		check(not map.grid.is_point_solid(old_cell) and map.grid.is_point_solid(cell),"Pushing moves navigation footprint")
		game.hero.position = moved+Vector3.RIGHT*2.7
		for j in 4:
			game.fire(Vector3.LEFT)
			game.update_shots(0.18)
		check(traffic.gates.size() == count-1 and not map.grid.is_point_solid(cell), "Hits break one barrier and clear the path")
		check(map.constrain(moved).distance_to(moved)<0.01, "Granny can pass through debris")
		game.start()
		check(map.traffic.gates.size()==count and map.traffic.gates[0].node.position==at, "Retry restores roadblocks")
		game.explode(8,at,Vector3.LEFT)
		check(map.traffic.gates.size()<count,"Area effects break nearby barriers")
		game.start()
		game.hero.position = at+Vector3.RIGHT*1.3
		game.aim = Vector3.LEFT
		for j in 4:
			game.sweep(7,1.9)
		check(map.traffic.gates.size()==count-1, "Melee clears the facing barrier")
	print("Road props: ", "FAILED" if failed else "passed")
	quit(int(failed))
