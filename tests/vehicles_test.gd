extends SceneTree

const EXPECTED_HITS = 8

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.endless.save_path = ""
	game.level = 0
	game.start()
	game.clear_round()
	var map = game.district
	var traffic = map.traffic
	var car = traffic.cars[0]
	var at = car.position
	var side = at+Vector3.UP+Vector3.BACK*3.0
	var target = traffic.projectile_hit(side,at+Vector3.UP)
	if not target or target.gate.node != car:
		push_error("A street car must intercept a crossing shot")
		quit(1)
		return
	var vehicle = target.gate
	var other = traffic.cars[4]
	var paint = car.mesh.surface_get_material(0)
	game.hero.position = at+Vector3.BACK*2.7
	var health = game.health
	var rng_state = game.rng.state
	for remaining in range(EXPECTED_HITS-1,-1,-1):
		game.fire(Vector3.FORWARD)
		game.update_shots(0.25)
		check(game.shots.is_empty() and vehicle.hp == remaining,"Each shot hits the car once")
		check(car.material_override != null,"Damage changes the struck car's finish")
		if remaining:
			check(not game.effects.has_node("Blast"),"An intact vehicle survives several impacts")
			game.effects.clear()
			traffic.step(game,0.3,Vector3.ZERO)
			check(game.effects.debris.any(func(bit):return bit.kind=="puff"),"Smoke rises between hits")
	check(game.effects.has_node("Blast") and game.health == health,"The wreck explodes without hurting Granny")
	check(game.rng.state == rng_state,"Vehicle effects do not change game randomness")
	check(other.mesh == car.mesh and other.mesh.surface_get_material(0) == paint and
		not other.material_override,"A matching car retains its original finish")
	check(car.visible and map.constrain(at).distance_to(at)>1 and
		map.grid.is_point_solid(map._cell_projection(Vector2(at.x,at.z))),"Wreck keeps its solid footprint")
	check(car.find_children("*","Light3D",true,false).all(func(light):return not light.visible),
		"Wreck has no working headlights")
	game.clear_round()
	traffic.blast(game,at,0.3)
	check(car.material_override and not game.effects.has_node("Blast"),"A cleared round keeps the spent wreck")
	traffic.step(game,6.1,Vector3.ZERO)
	game.effects.clear()
	traffic.step(game,0.3,Vector3.ZERO)
	check(game.effects.debris.is_empty(),"A cooled wreck stops emitting smoke")
	game.start()
	check(vehicle.hp == EXPECTED_HITS and not car.material_override and
		car.find_children("*","Light3D",true,false).all(func(light):return light.visible),"Retry repairs the car")

	var gate = traffic.gates[0]
	var start = gate.node.position+Vector3.UP+Vector3.RIGHT*2
	check(traffic.first_hit(start,at+Vector3.UP).gate == gate,"A nearer gate stops a shot before a car")
	var drum = traffic.oil.drums[0]
	start = drum.node.position+Vector3.UP+Vector3.RIGHT
	check(traffic.projectile_hit(start,at+Vector3.UP).drum == drum,"A nearer barrel still intercepts shots")

	for model in ["Coupe","Van"]:
		var parked = map.street.find_child(model+"*",false,false)
		var approach = parked.position+Vector3.UP+Vector3.BACK*3.2
		var hit = traffic.first_hit(approach,parked.position+Vector3.UP)
		check(hit and hit.gate.node == parked,"Parked "+model+" is a separate target")
		traffic.blast(game,approach,1.45)
		check(parked.material_override and game.effects.has_node("Blast"),"Blast reaches the bumper, not just the center")
		game.start()
		check(not parked.material_override,"Retry restores parked "+model)

	game.level = 3
	game.start()
	map = game.district
	traffic = map.traffic
	for emergency in [traffic.cars[0],traffic.cars[1]]:
		traffic.blast(game,emergency.position,0.5)
		map.city.step(0.5)
		var lights = emergency.find_children("*","OmniLight3D",true,false)
		check(emergency.material_override and lights.size()>2 and lights.all(func(light):return not light.visible),
			"Emergency beacons and headlights go dark")
		game.start()
		check(not emergency.material_override and lights.all(func(light):return light.visible),
			"Retry restores emergency lights")
	var wreck = traffic.cars.filter(func(item):return item.name.begins_with("Burnt"))[0]
	traffic.blast(game,wreck.position,0.25)
	check(not wreck.material_override and not game.effects.has_node("Blast"),"Old wrecks do not explode")
	print("Vehicles: ", "FAILED" if failed else "passed")
	quit(int(failed))
