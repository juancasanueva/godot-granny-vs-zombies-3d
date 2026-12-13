extends SceneTree

var failed := false
var g

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func press(code):
	var key = InputEventKey.new()
	key.pressed = true
	key.keycode = code
	g._unhandled_input(key)

func _initialize():
	run.call_deferred()

func point(p):
	return Vector3(p.x,0.124,p.y)

func run():
	g = load("res://street.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.muted = true
	g.armory.save_path = ""
	g.start()
	if not "interiors" in g.district:
		push_error("Missing live interiors")
		quit(1)
		return
	g.settings.bindings.keys.interact = KEY_G
	for level in [0,1,3]:
		g.level = level
		g.start()
		g.clear_round()
		var map = g.district
		var rooms = map.interiors
		var before = map.obstacles.size()
		var glass = rooms.glass
		for pane in glass.panes:
			var p = pane.rect.get_center()
			g.hero.position = point(p)+Vector3.BACK*1.52
			for i in 2:
				g.fire(Vector3.FORWARD)
				g.update_shots(0.083)
				check(pane.hp == 1-i,"Two hits break window at %s" % p)
			check(not map.grid.is_point_solid(map._cell_projection(p)),"Open pane leaves grid free")
		for room in rooms.rooms:
			var aisle = room.at+Vector2.UP*2
			check(map.route(Vector2.ZERO,aisle).size()>1,"Enter from starting street")
			check(map.route(aisle,Vector2.ZERO).size()>1,"Return to street")
			for unit in room.units:
				var pos = unit.node.global_position+Vector3.BACK*1.39
				var goal = Vector2(pos.x,pos.z)
				check(map.route(aisle,goal).size()>1,"Reach storage in %s" % room.at)
				g.hero.position = map.constrain(pos)
				g.track(1)
				check(unit.node.is_visible_in_tree(),"See searched storage on cutaway")
				var action = rooms.nearby(g.hero.position)
				check(action.get("title","") == unit.title,"Correct prompt for "+unit.title)
				press(KEY_E)
				check(not unit.open,"Original key no longer searches")
				press(KEY_G)
				press(KEY_G)
				check(unit.open and g.jam == 0,"Remapped search takes priority over burst")
			if room.shelf:
				var projected = map.constrain(point(room.at+Vector2(-3,-5.75)))
				check(map.constrain(projected).is_equal_approx(projected),"A spawn near the shelf clears adjacent walls")
				g.hero.position = room.shelf.global_position + Vector3.BACK*1.35
				press(KEY_G)
				rooms.step(g,1,Vector3.ZERO)
				check(map.route(aisle,room.secret.get_center()).size()>1,"Secret room connected after moving shelf")
				var behind = room.at+Vector2(-0.75,-5.7)
				check(map.grid.is_point_solid(map._cell_projection(behind)) or map.route(aisle,behind).size()>1,
					"No isolated spawn pocket behind the open bookcase")
				g.hero.position = point(room.secret.get_center())
				rooms.step(g,0.1,Vector3.ZERO)
				check(room.claimed,"Enter to claim rare loot")
		if rooms.house:
			var house = rooms.house
			var door = house.gate.get_center()
			g.hero.position = point(door)+Vector3.BACK
			press(KEY_G)
			press(KEY_G)
			g.mode = "pause"
			g.step(0.5,Vector2.ZERO,false,false)
			check(house.shutter.position.y == 0 and g.jam == 0,"Pause and repeat input respect shutter motion")
			g.mode = "play"
			g.remaining = 1
			g.delay = 100
			g.step(0.8,Vector2.ZERO,false,false)
			check(house.gate not in map.obstacles,"Open garage via gameplay")
			g.hero.position = point(house.at)+Vector3.FORWARD*2
			g.spawn(point(house.at)+Vector3.BACK*3,1)
			for i in 180:
				g.update_enemies(0.05)
				if g.health < g.max_health:
					break
			check(g.health < g.max_health,"Horde follows Granny in through the door")
			check(rooms.blocked(point(house.at)+Vector3.FORWARD*2,point(house.at)+Vector3(6,0,-2)),"Side walls provide cover")
		g.start()
		check(map.obstacles.size()==before and glass.panes.all(func(p):return p.hp == 2),"Same-district replay restores geometry")
		check(g.loot.items.is_empty(),"No items carried between runs")
	g.free()
	await create_timer(0.2).timeout
	quit(int(failed))
