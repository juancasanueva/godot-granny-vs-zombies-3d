extends SceneTree

var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	run.call_deferred()

func routes(game, flooded):
	var map = game.district
	for channel in map.beach.channels:
		var at = channel.get_center()
		var a = at + Vector2.UP*3.5
		var b = at + Vector2.DOWN*3.5
		var path = map.route(a,b)
		check(map._clear(a,b) != flooded,"Direct crossing follows the tide")
		check(not path.is_empty() and (path.size()>16) == flooded,"Walk around flooded crossings")
		check(map.grid.is_point_solid(map._cell_projection(at)) == flooded,"Navigation follows the tide")
		var pos = Vector3(at.x,0,at.y)
		check(map.constrain(pos).is_equal_approx(pos) != flooded,"Collision follows the tide")
		# The nearest dry edge must not strand anyone between a palm and the surf.
		if flooded:
			for side in [channel.position.x+0.1,channel.end.x-0.1]:
				for i in 9:
					var edge = map.constrain(Vector3(side,0,channel.position.y+i*0.5))
					var exit = Vector2(edge.x,edge.z)
					check(map.route(exit,Vector2.ZERO).size()>1,"Dry exit at "+str(exit))
	for stop in map.stops:
		check(map.route(Vector2.ZERO,stop).size()>1,"Dry access to landmark "+str(stop))
	for crate in game.loot.crates:
		var p = crate.node.position
		check(map.route(Vector2.ZERO,Vector2(p.x,p.z)).size()>1,"Reach the supply crates")

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var map = game.District.new()
	if map.LEVELS.size() <= 6 or map.LEVELS[6].title != "Deadwater Beach":
		push_error("Missing Deadwater Beach")
		game.free()
		quit(1)
		return
	game.district = map
	game.mode = "play"
	map.build_level(game,6)
	map.traffic.reset(map)
	game.loot.place_crates(game)
	var beach = map.beach
	for model in ["Hotel","Seafood","Palm","Parasol"]:
		var parts = map.street.find_children(model+"*","MeshInstance3D",false,false)
		check(parts.size()>=2 and parts.front().mesh.get_surface_count()>0,model+" scenery from beach kit")
	check(map.stops.size()==6 and beach.channels.size()>=2,"Connected waterfront and tidal shortcuts")
	check(not beach.high and not beach.warning,"Low tide on arrival")
	routes(game,false)
	map.traffic.step(game,9.5,Vector3.ZERO)
	check(beach.warning and not beach.high,"Warning before closure")
	game.mode = "pause"
	game.step(4.0,Vector2.ZERO,false,false)
	check(beach.warning and not beach.high,"Pause holds the warning")
	game.mode = "play"
	var mid = beach.channels.front().get_center()
	game.hero.position = Vector3(mid.x,0,mid.y)
	game.add_enemy(game.hero.position+Vector3.RIGHT,1)
	var enemy = game.enemies.back()
	enemy.repath = 1.0
	map.traffic.step(game,2.6,Vector3.ZERO)
	check(beach.high and not beach.warning,"High tide closes the shortcuts")
	for actor in [game.hero,enemy.node]:
		var at = actor.position
		check(not beach.channels.front().has_point(Vector2(at.x,at.z)) and
			at.y == game.ground(at),"Actors on the crossing move to dry ground")
	check(enemy.repath == 0,"Recalculate stale paths")
	routes(game,true)
	map.traffic.step(game,8.0,Vector3.ZERO)
	routes(game,false)
	map.traffic.step(game,12.0,Vector3.ZERO)
	map.traffic.reset(map)
	check(not beach.high and not beach.warning,"Replay starts at low tide")
	routes(game,false)
	game.free()
	await create_timer(0.2).timeout
	print("Beach tides: ", "FAILED" if failed else "OK")
	quit(int(failed))
