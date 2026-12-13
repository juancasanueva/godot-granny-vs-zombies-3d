extends SceneTree

var failed := false
var game

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func target(at, kind, buried = false):
	game.spawn(at,kind)
	var zombie = game.enemies.back()
	if not buried:
		zombie.rising = 0.0
	return zombie

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	for level in 3:
		game.level = level
		game.start()
		var map = game.district
		var drums = map.street.find_children("OilBarrel*","Node3D",false,false)
		if drums.is_empty():
			push_error("Missing oil barrels in district %d" % level)
			quit(1)
			return
		for drum in drums:
			var p = drum.position
			check(drum.has_node("RedDrum") and drum.has_node("Lid"),"Painted barrel and detachable lid")
			check(is_equal_approx(game.ground(p),p.y),"Grounded barrel")
			for rect in map.obstacles:
				var foot = Vector2(p.x,p.z)
				if not rect.get_center().is_equal_approx(foot):
					check(not rect.grow(1.0).has_point(foot),"Barrel overlaps a fixture at "+str(p))
			for crate in game.loot.crates:
				check(p.distance_to(crate.node.position)>1.9,"Barrel clear of crates at "+str(p))
			for prop in map.traffic.props.loose:
				check(p.distance_to(prop.home)>1.15,"Barrel clear of loose props at "+str(p))
		var at = drums[0].position
		var cell = map._cell_projection(Vector2(at.x,at.z))
		check(map.grid.is_point_solid(cell),"Intact barrel blocks navigation")
		game.clear_round()
		game.hero.position = at+Vector3.LEFT*2.5
		var near = target(at+Vector3.BACK*1.6,1)
		var heavy = target(at+Vector3.RIGHT*2.5,3)
		var far = target(at+Vector3.RIGHT*4.5,1)
		var buried = target(at+Vector3.FORWARD*1.5,1,true)
		game.fire(Vector3.RIGHT)
		game.update_shots(0.25)
		check(game.shots.is_empty() and game.effects.has_node("Blast"),"A crossing shot triggers a blast")
		check(not game.enemies.has(near) and game.score==100,"Nearby kill awards score once")
		check(heavy.hp==game.LIFE[3]-4 and far.hp==game.LIFE[1] and buried.hp==game.LIFE[1] and game.health==100,"Only exposed nearby zombies take four damage")
		check(not map.grid.is_point_solid(cell) and map.constrain(at).is_equal_approx(at),"Detonation opens the path")
		game.explode(8,at,Vector3.RIGHT)
		check(game.score==450,"Destroyed drum cannot detonate again")
		await process_frame
		game.start()
		check(map.street.find_children("OilBarrel*","Node3D",false,false).size()==drums.size() and map.grid.is_point_solid(cell),"Restart restores each barrel once")
		game.explode(8,at+Vector3.RIGHT,Vector3.LEFT)
		check(not map.grid.is_point_solid(cell),"Nearby explosions ignite the barrel")
	print("Oil barrels: ", "FAILED" if failed else "passed")
	quit(int(failed))
