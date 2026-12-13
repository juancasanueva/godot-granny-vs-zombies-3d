extends SceneTree

var failed := false

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func _initialize():
	call_deferred("run")

func run():
	var game = load("res://street.tscn").instantiate()
	var view := SubViewport.new()
	view.size = Vector2i(1280,720)
	root.add_child(view)
	view.add_child(game)
	game.set_physics_process(false)
	await process_frame
	game.armory = preload("res://armory.gd").new()
	game.visit_depot()
	game.open_shop()
	var shop = game.armory
	game.depot_input(KEY_UP,false,Vector2.ZERO)
	check(game.selection == 7, "Wrap to the chainsaw from the first card")
	game.depot_input(KEY_UP,false,Vector2.ZERO)
	check(game.selection == 4, "Move to the card directly above")
	game.depot_input(KEY_DOWN,false,Vector2.ZERO)
	game.depot_input(KEY_ENTER,false,Vector2.ZERO)
	check(shop.current() == 7 and shop.cash == 25, "Buy the chainsaw with starting cash")
	if failed:
		quit(1)
		return
	var card = game.hud.item_rect(7)
	check(game.hud.shop_action(card.get_center()) == "item7", "Select the chainsaw by mouse")
	check(not card.intersects(game.hud.centered(game.hud.EXIT)), "New gear fits above the exit")
	check(game.hero.get_meta("prop") == &"Cherry", "Equip the painted chainsaw")
	game.start()
	game.clear_round()
	game.remaining = 5
	game.delay = 30
	game.loot.rng.seed = 14
	for at in [Vector3(1.2,0,0), Vector3(1.35,0,0.72), Vector3(-1.6,0,0), Vector3(3,0,0), Vector3(1,0,0)]:
		game.spawn(at,1)
		if game.enemies.size() < 5:
			game.enemies.back().rising = 0.0
	var targets = game.enemies.duplicate()
	game.step(0.01,Vector2.ZERO,true,true)
	check(game.shots.is_empty(), "Melee produces no projectiles")
	check(targets[0].hp == 2 and targets[1].hp == 2, "Sweep catches multiple close targets")
	for i in [2,3,4]:
		check(targets[i].hp == game.LIFE[1], "Targets behind, distant or underground stay safe")
	game.step(0.01,Vector2.ZERO,true,true)
	check(game.score == 0, "Held attack respects the interval")
	game.step(0.2,Vector2.ZERO,false,true)
	check(game.score == 0, "Releasing attack stops damage")
	var mouse := InputEventMouseMotion.new()
	mouse.position = game.camera.unproject_position(Vector3(3,1.1,0))
	view.push_input(mouse,true)
	game.step(0.01,Vector2.ZERO,true,false)
	check(targets[0].hp == 1 and targets[1].hp == 1, "Both Walkers survive the second sweep")
	game.step(0.2,Vector2.ZERO,true,false)
	check(game.score == 200 and game.loot.items.size() == 2, "Mouse attack uses normal defeat and pickup rules")
	game.burst()
	check(game.shots.size() == 24 and game.shots[0].gear == 1, "Jam Burst still works")
	game.use_slot(0)
	check(game.hero.get_meta("prop") == &"Preserver", "Switch back to a ranged prop")
	print("Chainsaw: ", "FAILED" if failed else "passed")
	quit(1 if failed else 0)
