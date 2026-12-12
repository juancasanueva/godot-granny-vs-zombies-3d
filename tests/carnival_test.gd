extends SceneTree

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
	game.start()
	check(not game.district.city and not game.district.get("carnival"),"Willow Park still uses the suburban streets")
	if game.District.LEVELS.size() < 5 or game.District.LEVELS[4].title != "Abandoned Carnival":
		push_error("Missing Abandoned Carnival district")
		quit(1)
		return
	game.level = 4
	game.start()
	var map = game.district
	var fair = map.carnival
	check(not map.city and not map.street.find_child("Cottage*",true,false),"Fairground instead of suburban homes")
	for stop in map.stops:
		check(map.route(Vector2.ZERO,stop).size()>1,"Reach fairground landmark "+str(stop))
	for name in ["HauntedHouse","FerrisWheel","TicketBooth","FoodTruck","BumperCar"]:
		var found = map.street.find_children(name+"*","Node3D",true,false)
		check(found.size() >= (1 if name in ["HauntedHouse","FerrisWheel"] else 2),name+" landmarks")
		check(found[0].is_visible_in_tree() and found[0].get_child_count()>0,name+" is modeled and visible")
	var seat = fair.gondolas[0]
	var before = seat.global_position
	var initial_energy = fair.lights[0].light_energy
	game.clock = 1.0
	map.traffic.step(game,0.1,Vector3.ZERO)
	check(before.distance_to(seat.global_position)>0.3 and seat.global_basis.y.is_equal_approx(Vector3.UP),"Moving Ferris wheel keeps its gondolas upright")
	var angle = fair.rotor.rotation.z
	game.mode = "pause"
	game.step(1,Vector2.ZERO,false,false)
	check(fair.rotor.rotation.z == angle,"Pausing stops the wheel")
	check(fair.lights[0].light_energy != initial_energy,"Flickering fairground lights")
	map.set_power(false)
	map.traffic.step(game,0.1,Vector3.ZERO)
	check(fair.lights.all(func(lamp): return not lamp.visible),"Outage takes precedence over flicker")
	map.set_power(true)
	check(fair.lights[0].visible,"Restored power")
	var count = map.obstacles.size()
	for ride in fair.attractions:
		game.effects.clear()
		for obstacle in map.obstacles:
			check(ride.rect == obstacle or not ride.rect.grow(0.2).intersects(obstacle),"Clear footprint for "+str(ride.node.name))
		var cell = map._cell_projection(ride.rect.get_center())
		check(map.grid.is_point_solid(cell),"Intact attraction blocks pathfinding")
		var at = ride.node.position + Vector3.UP*0.85
		var start = at+Vector3.BACK*(ride.rect.size.y/2+0.25)
		var hit = map.traffic.projectile_hit(start,at)
		check(hit and hit.get("gate") == ride,"Front face intercepts shots")
		var hp = ride.hp
		map.traffic.hit(game,ride,1)
		check(ride.hp == hp-1 and ride.node.visible and map.grid.is_point_solid(cell),"Damaged but still standing")
		check(not game.effects.has_node("Blast"),"An ordinary hit does not destroy the attraction")
		map.traffic.blast(game,start,1.0)
		check(not ride.node.visible and not map.grid.is_point_solid(cell),"Blast breaks ride and opens the grid")
		check(game.effects.has_node("Blast") and game.effects.has_node("Embers"),"Destruction produces a fiery explosion")
		check(not game.effects.debris.any(func(bit): return bit.kind == "chip"),"No rectangular attraction debris")
		var p = Vector3(at.x,0,at.z)
		check(map.constrain(p).is_equal_approx(p) and not map.traffic.first_hit(start,at),"Walk and shoot through the wreckage")
	# A barricade pushed onto the empty platform must not leave a hole in the
	# rebuilt navigation grid when the round restarts.
	var gate = map.traffic.gates[0]
	var platform = Vector3(gate.node.position.x,0,-10)
	var travel = (platform-gate.node.position)/0.74
	game.hero.position = gate.node.position-travel+Vector3.BACK*1.3
	map.traffic.step(game,0.1,travel)
	check(gate.rect.has_point(Vector2(platform.x,platform.z)),"Push a roadblock through the destroyed wheel")
	game.start()
	check(map.grid.is_point_solid(map._cell_projection(Vector2(platform.x,platform.z))),"Replay restores the entire wheel footprint")
	check(map.obstacles.size() == count and seat.global_position.is_equal_approx(before),"Replay restores the original map and wheel")
	for ride in fair.attractions:
		check(ride.hp == ride.max_hp and ride.node.visible and map.grid.is_point_solid(map._cell_projection(ride.rect.get_center())),"Retry restores each attraction")
	var wheel = map.street.get_node("FerrisWheel")
	var target = fair.attractions.filter(func(ride): return ride.node == wheel).front()
	map.traffic.hit(game,target,target.hp)
	check(game.effects.has_node("Blast") and not wheel.visible,"A direct final hit also explodes the wheel")
	game.effects.step(5.0)
	check(game.effects.debris.is_empty(),"Destruction effects expire")
	print("Abandoned Carnival: ", "FAILED" if failed else "OK")
	quit(int(failed))
