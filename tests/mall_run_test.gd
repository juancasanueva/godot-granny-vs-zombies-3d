extends SceneTree

var failed := false

func _initialize():
	run.call_deferred()

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.career.save_path = ""
	game.endless.save_path = ""
	game.visit_depot()
	game.depot_input(KEY_Q,false,Vector2.ZERO)
	check(game.level == 7 and game.District.LEVELS.back().title == "Midnight Mall",
		"Q from Willow Park selects Midnight Mall")
	if failed:
		game.free()
		quit(1)
		return

	game.start()
	var map = game.district
	check(map.traffic.gates.is_empty() and map.traffic.cars.size() >= 2
		and map.traffic.cars.all(func(car): return car.position.y < -2.0), "Keep the indoor concourse clear of road traffic")
	check(game.WAVES.size() == 12 and game.remaining == 19, "Twelve waves, 22 starting slots including three starters")
	game.clear_round()
	game.delay = 60.0
	var parking = map.mall.parking
	var center = parking.center
	check(parking.surface.get_shader_parameter("garage") == center,"Terrain shader and garage agree")
	for side in [-1,1]:
		var entry = Vector2(15 if side < 0 else 6,side*1.6)+center
		game.hero.position = Vector3(entry.x,map.elevation(entry),entry.y)
		var before = game.hero.position
		game.delay = 30
		var tread = parking.belts[(side+1)>>1]
		var old = tread.position
		for i in 276:
			game.step(1./60.,Vector2.ZERO,false,false)
		var shift = game.hero.position-before
		check(shift.x*side >= 8.99 and shift.y*side >= 3.19 and tread.position != old,"Belt %d carries Granny 9 meters and changes floor" % side)
		check(game.camera.is_position_in_frustum(game.hero.position),"Camera tracks the rider")
	check(not map.foliage.leaves.visible, "No outdoor leaf storm inside the mall")
	game.start()
	for number in [1,2,4]:
		game.clear_round()
		game.wave = number
		game.remaining = game.wave_size()
		while game.remaining > 0:
			game.approach()
		check(game.enemies.any(func(e): return e.kind == 29), "Security Guard patrols from wave one")
		check(game.enemies.any(func(e): return e.kind == 30) == (number >= 2), "Shopaholic arrives on wave two")
		game.update_enemies(1.0)
		game.update_enemies(0.05)
	game.clear_round()
	game.wave = 12
	game.remaining = 1
	game.approach()
	var boss = game.enemies.front()
	check(boss.kind == 31 and game.enemies.size() == 1, "The Mascot closes the mall alone")
	boss.node.position = Vector3(2,0,0)
	for i in 180:
		game.update_enemies(1./60)
		if boss.mark.visible:
			break
	check(boss.mark.visible, "Show the Mascot warning before the stomp")
	game.damage(boss,Vector3.RIGHT,500,1)
	check(not boss.mark.visible, "Defeat cancels the warning")
	game.loot.clear()
	game.step(1./60,Vector2.ZERO,false,false)
	check(game.mode == "won" and game.career.stars[7] > 0 and game.career.records.defeated.get(31) == 1,
		"Winning awards mall stars and a Mascot defeat")

	game.endless.active = true
	game.start()
	game.endless.rng.seed = 421
	game.wave = 2
	var picks = []
	for i in 150:
		picks.append(game.endless.pick(game))
	check(29 in picks and 30 in picks and 26 not in picks and 27 not in picks,"Mall Endless uses its own cast")
	game.clear_round()
	game.wave = 5
	game.remaining = 1
	game.approach()
	check(game.enemies.front().kind == 31,"Mascot starts the mall Endless rotation")
	game.free()
	await process_frame
	print("Midnight Mall campaign: ", "FAILED" if failed else "OK")
	quit(int(failed))
