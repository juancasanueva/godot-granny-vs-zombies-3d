extends SceneTree

var game
var failed := false

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func key(code):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_input(event)

func click(at):
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = at
	root.push_input(event,true)

func _initialize():
	call_deferred("run")

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var shop = preload("res://armory.gd").new()
	game.armory = shop
	var path = "user://perk-test-%d.cfg" % OS.get_process_id()
	var legacy := ConfigFile.new()
	legacy.set_value("shop","cash",200)
	legacy.set_value("shop","owned",[1,2])
	legacy.set_value("shop","slots",[2,1])
	legacy.save(path)
	shop.open(path)
	await process_frame
	key(KEY_ENTER)
	key(KEY_F)
	check(game.mode == "perks" and game.depot.has_node("PerksBooth"), "F opens a separate perks stand")
	if failed:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		quit(1)
		return
	check(shop.rank("heart") == 0 and shop.cash == 200 and shop.current() == 2, "Old loadout starts with no perks")
	key(KEY_ENTER)
	check(shop.rank("heart") == 1 and shop.cash == 50, "Buy rank one with armory cash")
	key(KEY_ENTER)
	check(shop.rank("heart") == 1 and shop.cash == 50, "Insufficient balance changes nothing")
	key(KEY_ESCAPE)
	var booth = game.depot.get_node("PerksBooth")
	click(game.camera.unproject_position(booth.global_position+Vector3.UP*2.0))
	check(game.mode == "perks", "Click the physical booth")
	shop.cash = 3000
	click(game.hud.item_rect(2).get_center())
	click(game.hud.centered(game.hud.CHOOSE).get_center())
	check(shop.rank("shoes") == 1 and shop.cash == 2850, "Mouse previews and buys the chosen perk")
	key(KEY_LEFT)
	key(KEY_ENTER)
	key(KEY_ENTER)
	var balance = shop.cash
	key(KEY_ENTER)
	check(shop.rank("heart") == 3 and shop.cash == balance and balance == 2050, "Higher ranks cost more and cap at three")
	for id in ["regen","cash","jam","magnet"]:
		check(shop.buy_perk(id), "Can buy " + id)
	key(KEY_ESCAPE)
	key(KEY_E)
	check(game.mode == "shop", "Armory remains accessible")
	shop.choose(1)
	var saved = preload("res://armory.gd").new()
	saved.open(path)
	check(saved.cash == 1450 and saved.current() == 1 and saved.rank("heart") == 3 and saved.rank("regen") == 1, "Purchases and weapon changes persist together")
	game.armory = saved
	game.start()
	check(game.health == 145, "Extra health applies on launch")
	game.clear_round()
	game.remaining = 15
	game.delay = 30
	game.step(0.1,Vector2.UP,false,true)
	check(is_equal_approx(game.hero.position.length(),0.486*1.08), "Faster walking")
	game.health = 120
	for i in 300:
		game.step(1.0/60,Vector2.ZERO,false,false)
	check(game.health == 121, "Regenerate while playing")
	game.burst()
	check(is_equal_approx(game.jam,5.5), "Shorter Jam Burst cooldown")
	game.loot.defeats = 3
	game.loot.rng.seed = 14
	game.loot.drop(game,game.hero.position+Vector3.RIGHT*1.2,10)
	for i in 32:
		game.step(1.0/60,Vector2.ZERO,false,false)
	check(saved.cash == 1462, "Extended reach and bonus only on collected cash")
	check(game.health == 145, "Medkits respect boosted health cap")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("Perks: ", "FAILED" if failed else "passed")
	quit(1 if failed else 0)
