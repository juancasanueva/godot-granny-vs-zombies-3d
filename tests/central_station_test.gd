extends SceneTree

var game
var failed := false

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func _initialize():
	run.call_deferred()

func key(code):
	var event = InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_input(event)

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.visit_depot()
	key(KEY_Q)
	key(KEY_Q)
	key(KEY_Q)
	if game.level != 5:
		push_error("Missing Central Station at district six")
		game.free()
		quit(1)
		return
	key(KEY_ENTER)
	game.step(3.1,Vector2.ZERO,false,false)
	var map = game.district
	var rail = map.railway
	game.settings.values.flashes = false
	var board = map.station.boards.front()
	game.step(0.1,Vector2.ZERO,false,false)
	var glow = board.glow.light_energy
	game.step(0.1,Vector2.ZERO,false,false)
	check(board.glow.light_energy == glow,"Reduced flashes keep the departure board steady")
	game.settings.values.flashes = true
	check(map.LEVELS[5].title == "Central Station" and game.WAVES.size() == 10,"Ten-wave station campaign")
	check(rail.train.get_child_count() == 4,"Express consists of engine and three carriages")
	for passage in rail.LINES:
		var from = passage+Vector2.DOWN*6.2
		var to = passage-Vector2.DOWN*6.2
		check(map._clear(from,to) and not map.route(from,to).is_empty(),"Continuous pedestrian route")
		game.hero.position = Vector3(from.x,0,from.y)
		game.delay = 100
		game.clear_round()
		game.shield = 100
		var lowest = 0.0
		for i in 156:
			game.step(1./60,Vector2.ZERO,false,false,Vector2(-game.RIGHT.z,-game.NEAR.z))
			lowest = minf(lowest,game.hero.position.y)
		check(lowest < -2.5 and game.hero.position.y >= 0 and game.hero.position.z < to.y,
			"Walk beneath track and emerge on opposite platform")
	game.start()
	game.step(4.01,Vector2.ZERO,false,false)
	check(rail.warning > 0 and not rail.train.visible,"Scheduled train warning")
	game.step(3.2,Vector2.ZERO,false,false)
	check(rail.train.visible,"Express after countdown")
	var at = rail.train.position
	key(KEY_P)
	game.step(1,Vector2.ZERO,false,false)
	check(rail.train.position == at and game.mode == "pause","Pause freezes train")
	key(KEY_P)
	game.step(0.1,Vector2.ZERO,false,false)
	check(rail.train.position != at,"Resume restarts movement")
	var booth = map.station.booths.front()
	var point = booth.bounds.get_center()
	var hit = map.traffic.projectile_hit(point+Vector3.UP*6,point)
	check(hit and hit.gate == booth,"Projectile hits ticket booth")
	if hit:
		map.traffic.hit(game,hit.gate,100)
	check(not map.obstacles.has(booth.rect) and not booth.node.visible,"Destroyed booth opens a route")
	game.start()
	check(map.obstacles.has(booth.rect) and booth.node.visible and not rail.train.visible,"Replay restores booths and timetable")
	game.free()
	await create_timer(0.2).timeout
	print("Central Station: ", "FAILED" if failed else "OK")
	quit(int(failed))
