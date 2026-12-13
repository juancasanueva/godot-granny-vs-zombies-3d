extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func point(p):
	return Vector3(p.x,0,p.y)

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.endless.save_path = ""
	game.level = 3
	game.start()
	game.clear_round()
	var map = game.district
	var city = map.city
	if not "rooms" in city:
		push_error("Downtown needs walkable shop interiors")
		quit(1)
		return
	check(city.rooms.size() == 5 and city.panes.size() == 11,"Five storefronts, eleven panes")
	for room in city.rooms:
		var aisle = room.at + Vector2(0,-2.8)
		check(room.inside.position.is_equal_approx(point(room.at)+Vector3.UP*0.124),"Local shop origin")
		var windows = city.panes.filter(func(p): return p.room == room)
		for window in windows:
			var mid = window.rect.get_center()
			var sidewalk = mid + Vector2(0,0.9)
			check(map.grid.is_point_solid(map._cell_projection(aisle)),"Sealed shop blocks paths")
			for x in [0,room.half-0.1,0.1-room.half]:
				var spawn = map.constrain(point(aisle+Vector2(x,0)))
				check(map.constrain(spawn).is_equal_approx(spawn),"No spawn wedged between closed stores")
				check(not city.rooms.any(func(r):
					return absf(r.at.x-spawn.x) < r.half and spawn.z < r.at.y and spawn.z > r.at.y-7
				),"Spawn projected outside closed shops")
			city.hit(game,window,2)
			check(map.route(sidewalk,aisle).size()>1 and map.route(aisle,sidewalk).size()>1,
				"A broken pane connects the store to the street both ways")
			# Walk through the threshold before turning toward the aisle.
			for step in 10:
				var at = point(sidewalk + Vector2(0,-step*0.2))
				check(map.constrain(at).is_equal_approx(at),"Walk directly through the opening")
			for other in city.panes:
				if other != window:
					check(map.grid.is_point_solid(map._cell_projection(other.rect.get_center())),
						"Other storefront glass stays solid")
			for wall in room.walls:
				check(map.grid.is_point_solid(map._cell_projection(wall.get_center())),"Wall stays solid")
			game.hero.position = point(aisle)
			game.track(1)
			check(not room.shell.visible and room.inside.is_visible_in_tree(),"Inside cutaway")
			game.hero.position = point(sidewalk)
			game.track(1)
			check(room.shell.visible and not room.inside.visible,"Restore exterior on exit")
			game.hero.position = point(room.at+Vector2(0,-7.7))
			game.track(1)
			check(not room.shell.visible and not room.inside.visible,"Clear the camera behind shops")
			game.hero.position = point(aisle)
			game.track(1)
			city.reset(map)
			check(room.shell.visible and not room.inside.visible and window.node.visible,"Replay restores shell")
	for room in city.rooms:
		var window = city.panes.filter(func(p): return p.room == room).front()
		city.hit(game,window,2)
		for shop in city.rooms:
			var cell = map._cell_projection(shop.at+Vector2(0,-2.8))
			check(map.grid.is_point_solid(cell) != shop.open,"Each shop opens independently")
	city.reset(map)
	check(city.rooms.all(func(room): return not room.open),"Replay reseals every entrance")
	print("Shop interiors: ", "FAILED" if failed else "OK")
	quit(int(failed))
