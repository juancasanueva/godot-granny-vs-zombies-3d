extends SceneTree

var failed := false

func _initialize():
	run.call_deferred()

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
	game.level = game.District.BEACH
	game.start()
	game.clock = 8.0
	var map = game.district
	var glass = map.interiors.glass
	check(glass and glass.rooms.size() == 2 and glass.panes.size() == 8,
		"Both hotels need four breakable lobby windows")
	if glass:
		var before = map.obstacles.size()
		for window in glass.panes:
			var room = window.room
			var threshold = window.rect.get_center()
			var sidewalk = threshold+Vector2.DOWN*1.5
			var aisle = Vector2(threshold.x,room.at.y)
			var start = point(sidewalk)
			var end = point(aisle)
			check(not room.footprint.has_point(Vector2(map.constrain(end).x,map.constrain(end).z)),
				"Sealed lobbies reject spawns")
			check(map.grid.is_point_solid(map._cell_projection(aisle)) and map.interiors.blocked(start,end),
				"No navigation or sight line through an intact window")
			var hit = map.traffic.first_hit(start+Vector3.UP,end+Vector3.UP)
			check(hit and hit.gate == window,"Hit the window, not the solid hotel shell")
			if not hit or hit.gate != window:
				break
			map.traffic.hit(game,hit.gate,1)
			check(window.cracks.is_visible_in_tree() and not room.open and map.obstacles.has(window.rect),
				"First impact cracks the pane without opening the lobby")
			map.traffic.hit(game,window,1)
			game.hero.position = start
			game.track(1)
			check(room.inside.is_visible_in_tree() and room.front.is_visible_in_tree(),
				"Show the opening and the remaining windows from the sidewalk")
			game.hero.position = end
			game.track(1)
			check(room.open and room.inside.is_visible_in_tree() and not room.front.visible
				and room.floor_root.visible and room.shell.transparency >= 0.99,
				"Show the lobby instead of the tower while inside")
			check(not window.node.visible and not window.rail.visible and not map.interiors.blocked(start,end),
				"Broken glass clears the threshold")
			for i in 20:
				var p = start.lerp(end,i/19.0)
				check(map.constrain(p).is_equal_approx(p),"Walk through the breach")
			check(map.route(sidewalk,room.at).size()>1 and map.route(room.at,sidewalk).size()>1,
				"Walk to reception and back out again")
			for other in glass.panes:
				if other != window:
					check(map.grid.is_point_solid(map._cell_projection(other.rect.get_center())),
						"Other windows remain closed")
			for wall in room.walls:
				check(map.grid.is_point_solid(map._cell_projection(wall.get_center())),"Lobby walls stay solid")
			check(map.interiors.blocked(end,end+Vector3.FORWARD*4),"Rear wall stops sight lines")
			map.traffic.reset(map)
			check(not room.open and not room.inside.visible and window.node.visible and not window.cracks.visible
				and map.obstacles.size() == before and not room.shell.transparency,
				"Replay restores the hotel, glass and original obstacles")
		var pane = glass.panes.front()
		map.traffic.blast(game,pane.node.position,0.6)
		check(pane.room.open and not pane.node.visible,"Blasts also breach the hotel")
		map.traffic.reset(map)
	game.free()
	await create_timer(0.25).timeout
	print("Beach hotel lobbies: ", "FAILED" if failed else "OK")
	quit(int(failed))
