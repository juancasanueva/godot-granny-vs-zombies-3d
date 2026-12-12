extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func check_routes(map, center):
	var actor = Node3D.new()
	map.street.add_child(actor)
	for direction in [Vector3.RIGHT, Vector3(0.195,0,-0.981)]:
		actor.position = map.constrain(center+direction*3.1)
		var goal = map.constrain(center-direction*3.1)
		var enemy = {node=actor, repath=0.0, waypoint=Vector2.ZERO}
		for step in 240:
			if actor.position.distance_to(goal)<0.9:
				break
			actor.position = map.constrain(actor.position+map.chase(enemy,goal,0.05)*0.085)
		check(actor.position.distance_to(goal)<0.9, "Zombie can pass barrel at "+str(center))
	actor.free()

func check_fires(game, parent, depot):
	var barrels = parent.find_children("FireBarrel*","Node3D",false,false)
	check(not barrels.is_empty(), "Missing burning barrel in "+parent.name)
	for barrel in barrels:
		var p = barrel.position
		if depot:
			check(absf(p.x)>7.1 or p.z>5.3,"Fire leaves the depot walking area clear")
		else:
			var foot = Vector2(p.x,p.z)
			check_routes(game.district,p)
			check(game.district.elevation(foot)>0.12 and is_equal_approx(game.ground(p),p.y),"Fire sits off the road")
			for rect in game.district.obstacles:
				if not rect.get_center().is_equal_approx(foot):
					check(not rect.grow(0.82).has_point(foot),"Barrel clear of other fixtures at "+str(foot))
			for crate in game.loot.crates:
				check(p.distance_to(crate.node.position)>1.9,"Fire clear of supply crates")
		var light = barrel.get_node("Firelight")
		var flame = barrel.get_node("Flame")
		check(flame.mesh is QuadMesh and flame.material_override is ShaderMaterial,"Animated flame surface")
		var energy = light.light_energy
		game.step(0.13,Vector2.ZERO,false,false)
		check(light.light_energy>0 and not is_equal_approx(energy,light.light_energy),"Firelight flickers")
		if not depot:
			game.mode = "pause"
			energy = light.light_energy
			game.step(0.5,Vector2.ZERO,false,false)
			check(energy==light.light_energy,"Pause freezes barrel animation")
			game.mode = "play"

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.visit_depot()
	check_fires(game,game.depot,true)
	for i in 3:
		game.level = i
		game.start()
		check_fires(game,game.district.street,false)
	print("Burning barrels: ", "FAILED" if failed else "passed")
	quit(int(failed))
