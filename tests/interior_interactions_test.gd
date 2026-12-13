extends SceneTree

var game
var failures := 0

func _initialize():
	call_deferred("run")

func check(ok, label):
	if not ok:
		failures += 1
		printerr("FAIL: ",label, " at ",game.hero.position)

func press():
	var event = InputEventKey.new()
	event.physical_keycode = KEY_E
	event.keycode = KEY_E
	event.pressed = true
	game._unhandled_input(event)

func walk(dir, frames):
	var arrows = Vector2(dir.dot(game.RIGHT),dir.dot(game.NEAR))
	for i in frames:
		game.step(1.0/30,Vector2.ZERO,false,true,arrows)

func place(at, offset):
	var point = at+offset
	game.hero.position = game.district.constrain(Vector3(point.x,0,point.y))
	game.hero.position.y = game.ground(game.hero.position)
	check(Vector2(game.hero.position.x,game.hero.position.z).is_equal_approx(point),"reachable staging position "+str(point))

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory = game.armory.get_script().new()
	game.career = game.career.get_script().new()
	game.endless = game.endless.get_script().new()
	game.settings.bindings.reset()
	game.muted = true
	for level in [0,1,3]:
		game.level = level
		game.start()
		game.delay = 500
		var map = game.district
		var env = map.interiors
		var count = map.obstacles.size()
		game.hero.position = game.loot.crates[0].node.position
		press()
		check(game.loot.crates[0].opened and game.jam == 0,"crate priority")
		if env.house:
			var at = env.house.at
			place(at, Vector2(0,1))
			walk(Vector3.FORWARD,18)
			check(env.indoor,"house entry")
			walk(Vector3.BACK,18)
			check(not env.indoor,"house exit")
			place(at,Vector2(2.15,1))
			press()
			walk(Vector3.ZERO,30)
			walk(Vector3.FORWARD,6)
			press()
			walk(Vector3.ZERO,30)
			check(not env.house.closed,"occupied garage")
			walk(Vector3.FORWARD,5)
			press()
			walk(Vector3.ZERO,30)
			check(env.house.closed,"close garage inside")
		for pane in env.glass.panes:
			var p = pane.rect.get_center()
			place(p,Vector2(0,0.65))
			var to = game.hero.position+Vector3.FORWARD*1.6
			check(env.blocked(game.hero.position,to),"blocked aim")
			for hp in [1,0]:
				game.fire(Vector3.FORWARD)
				for i in 10:
					game.update_shots(0.01)
				check(pane.hp == hp,"glass hp "+str(hp))
			check(not env.blocked(game.hero.position,to),"clear aim")
			walk(Vector3.FORWARD,9)
			check(env.indoor,"window entry")
			walk(Vector3.BACK,9)
			check(not env.indoor,"window exit")
			check(not map.route(p+Vector2.DOWN,p+Vector2.UP).is_empty(),"route")
		for room in env.rooms:
			for unit in room.units:
				place(room.at,Vector2(unit.node.position.x,-4.55))
				game.health = 1
				var cash = game.armory.cash
				var n = game.loot.items.size()
				press()
				press()
				check(unit.open and game.loot.items.size() == n+(1 if unit.fridge else 2),"search exactly once")
				walk(Vector3.ZERO,17)
				check(unit.door.rotation.y < -1.5,"container animation")
				check(game.health == 36 if unit.fridge else game.armory.cash == cash+35,"supplies collected")
			if not room.shelf:
				continue
			place(room.at,Vector2(room.seat_origin.x-0.85,-2.16))
			walk(Vector3.RIGHT,18)
			check(room.stool.position.x>room.seat_origin.x and room.seat_rect in map.obstacles,"push stool")
			place(room.at,Vector2(room.bookcase.x,-3))
			check(not room.cache.visible,"hidden cache")
			press()
			walk(Vector3.ZERO,24)
			var before = game.armory.cash
			walk(Vector3.FORWARD,15)
			walk(Vector3.ZERO,15)
			walk(Vector3.BACK,15)
			walk(Vector3.FORWARD,15)
			check(room.claimed and game.armory.cash == before+200,"unique cache")
		game.start()
		check(count == map.obstacles.size(),"reset obstacle count")
		for pane in env.glass.panes:
			check(pane.hp == 2 and pane.rect in map.obstacles,"repaired window")
		for room in env.rooms:
			check(not room.claimed and room.travel == 0 and not room.units.any(func(u): return u.open),"restock")
			if room.stool:
				check(room.stool.position == room.seat_origin and room.secret in map.obstacles,"reset room")
	game.level = 0
	game.start()
	var window = game.district.interiors.glass.panes[0]
	place(window.rect.get_center(),Vector2(0,0.65))
	for offset in [Vector3.FORWARD*1.35, Vector3.RIGHT*2.5]:
		game.add_enemy(game.hero.position+offset,1)
		game.enemies.back().rising = 0
	game.face_target(0.1,true,false)
	check(game.aim.is_equal_approx(Vector3.RIGHT),"prefer clear target")
	game.district.traffic.hit(game,window,2)
	game.face_target(0.1,true,false)
	check(game.aim.is_equal_approx(Vector3.FORWARD),"nearest target after break")
	game.hero.position = Vector3.ZERO
	press()
	check(game.jam > 0,"street jam fallback")
	print("Interior public interactions failures: ", failures)
	game.free()
	quit(int(failures > 0))
