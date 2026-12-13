extends SceneTree

var game
var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	call_deferred("run")

func key(code):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_input(event)

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory = preload("res://armory.gd").new()
	key(KEY_ENTER)
	key(KEY_E)
	check(game.mode == "shop" and game.enemies.is_empty(), "Shop before enemies")
	if failed:
		quit(1)
		return
	var shop = game.armory
	key(KEY_RIGHT)
	key(KEY_ENTER)
	check(shop.cash == 50 and shop.current() == 2 and game.hero.get_meta("prop") == &"Sherbet", "Purchase changes visible prop")
	key(KEY_RIGHT)
	key(KEY_ENTER)
	check(shop.current() == 2 and shop.cash == 50, "Cannot overspend")
	root.size = Vector2i(1280,720)
	await process_frame
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = game.hud.slot_center(0)
	root.push_input(click,true)
	check(shop.current() == 1, "Mouse switches loadout slots")
	click.position = game.hud.item_rect(2).get_center()
	root.push_input(click,true)
	click.position = game.hud.centered(game.hud.CHOOSE).get_center()
	root.push_input(click,true)
	check(shop.current() == 2 and shop.cash == 50, "Mouse re-equips owned item for free")
	key(KEY_ESCAPE)
	for i in 84:
		game.step(1.0/60,Vector2.ZERO,false,false,Vector2(1,0.27))
	check(game.boarding < 3 and game.mode == "depot", "Walking onto pad begins countdown")
	for i in 40:
		game.step(1.0/60,Vector2.ZERO,false,false,Vector2.LEFT)
	check(game.boarding == 3, "Walking away cancels countdown")
	key(KEY_ENTER)
	game.step(3.1,Vector2.ZERO,false,false)
	check(game.mode == "play" and shop.current() == 2, "Bring selected item into play")
	key(KEY_1)
	check(shop.current() == 1 and game.hero.get_meta("prop") == &"Preserver", "Switch with number keys")
	key(KEY_2)
	game.clear_round()
	game.remaining = 0
	game.step(0.01,Vector2.ZERO,false,false)
	check(game.wave == 2 and game.hero.get_meta("prop") == &"Sherbet", "Wave does not change loadout")
	shop.cash = 3000
	for id in range(1,7):
		shop.choose(id)
		game.start()
		game.clear_round()
		game.spawn(Vector3(1.5,0,0),1)
		game.spawn(Vector3(2.5,0,0),1)
		for e in game.enemies:
			e.rising = 0.0
		var balance = shop.cash
		game.loot.rng.seed = 1 # First zombie drops cash, second drops nothing.
		game.step(0.01,Vector2.ZERO,true,true)
		check(game.shots.size() == (3 if id == 3 else 1), "Triple fan only for Honeycomb")
		if id == 4:
			check(game.cooldown < 0.15, "Blueberry fires faster")
		for i in 9:
			game.update_shots(1.0/60)
		match id:
			1,4:
				check(game.enemies[0].hp == 2 and game.enemies[1].hp == 3, "Single target hit")
			2:
				check(game.enemies[0].chill > 0, "Frost chills")
			3:
				check(game.score == 100 and shop.cash == balance and game.loot.items.size() == 1, "A successful roll leaves one bundle")
			5:
				check(game.enemies.size() == 2 and game.enemies.all(func(e): return e.hp == 1), "Splash hits both Walkers for two")
				game.fire(Vector3.RIGHT)
				for i in 9:
					game.update_shots(1.0/60)
				check(game.enemies.is_empty() and game.score == 200 and shop.cash == balance and game.loot.items.size() == 1, "Splash rolls separately for each zombie")
			6:
				check(game.enemies.size() == 2 and game.enemies[0].hp == 2 and game.enemies[1].hp == 2, "Pierce hits each target once")
		game.burst()
		check(game.shots[-1].gear == 1, "Jam burst independent of equipped gear")
	print("Shop and combat: ", "FAILED" if failed else "passed")
	quit(1 if failed else 0)
