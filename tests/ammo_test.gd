extends SceneTree

var failed := false
var game

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func _initialize():
	call_deferred("run")

func key(code):
	var event = InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_input(event)

func run():
	var path = "user://ammo-test-%d.cfg" % OS.get_process_id()
	var catalog = load("res://armory.gd")
	var shop = catalog.new()
	if not shop.has_method("ammo_left"):
		push_error("Missing per-weapon ammo")
		quit(1)
		return
	var legacy = ConfigFile.new()
	legacy.set_value("shop","cash",200)
	legacy.set_value("shop","owned",[1,2])
	legacy.set_value("shop","slots",[1,2])
	legacy.save(path)
	shop.open(path)
	check(shop.ammo_left(1) > 0 and shop.ammo_left(2) > 0 and shop.cash == 200, "Existing players get starter supplies without charge")
	check(not shop.buy_ammo(3) and shop.cash == 200, "Cannot buy ammo for unowned gear")
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory = shop
	game.visit_depot()
	game.open_shop()
	var first = shop.ammo_left(1)
	var second = shop.ammo_left(2)
	key(KEY_RIGHT)
	key(KEY_R)
	check(shop.current() == 1 and shop.ammo_left(1) == first and shop.ammo_left(2) == second+shop.PACK[2], "R buys for the selected item without equipping it")
	var point = game.hud.centered(game.hud.REFILL).get_center()
	game.depot_input(KEY_NONE,true,point)
	check(shop.ammo_left(2) == second+2*shop.PACK[2] and shop.cash == 200-2*shop.PACK_COST, "Mouse button buys a second pack")
	var restored = catalog.new()
	restored.open(path)
	check(restored.cash == shop.cash and restored.ammo_left(2) == shop.ammo_left(2) and restored.slots == [1,2], "Wallet and stock reload together")
	shop.cash = 0
	check(not shop.buy_ammo(1) and shop.ammo_left(1) == first, "No purchase without cash")
	shop.cash = 5000
	shop.stock[1] = shop.capacity(1)-1
	check(shop.buy_ammo(1) and shop.ammo_left(1) == shop.capacity(1) and shop.cash == 4999, "Only charge for the missing part of the last pack")
	check(not shop.buy_ammo(1) and shop.cash == 4999, "No charge for full stock")
	for id in shop.GEAR:
		shop.choose(id)
		check(shop.ammo_left(id) > 0, "New gear includes ammo")
		shop.stock[id] = 1
		game.start()
		game.clear_round()
		game.delay = 60
		game.step(0.01,Vector2.ZERO,true,true)
		check(shop.ammo_left(id) == 0 and game.cooldown > 0, "One charge per attack for %s" % shop.GEAR[id].title)
		if id == 3:
			check(game.shots.size() == 3, "One charge covers the whole volley")
		game.clear_round()
		game.cooldown = 0
		game.spawn(Vector3(1,0,0),1)
		game.enemies[0].rising = 0
		game.step(0.01,Vector2.ZERO,true,true)
		check(game.shots.is_empty() and game.enemies[0].hp == game.LIFE[1] and game.cooldown <= 0 and shop.ammo_left(id) == 0, "Empty weapon cannot attack")
		shop.choose(id)
		check(shop.ammo_left(id) == 0, "Re-equipping cannot refill")
	game.burst()
	check(game.shots.size() == 24 and shop.ammo_left(shop.current()) == 0, "Jam Burst remains free")
	restored.open(path)
	check(restored.ammo_left(9) == 0, "Empty stock survives reopening the save")
	game.clear_round()
	var loot = game.loot
	loot.rng.seed = 14
	loot.defeats = 2
	loot.drop(game,Vector3(4,0,0),10)
	var pack
	for item in loot.items:
		if item.kind == "Ammo":
			pack = item
	check(pack != null and pack.model.mesh != null, "Zombie drops can contain a painted ammo pack")
	if pack:
		loot.step(game,0.5)
		check(shop.ammo_left(9) == 0, "Distant pack doesn't refill automatically")
		game.hero.position = pack.node.position
		shop.stock[9] = shop.capacity(9)
		loot.step(game,0.01)
		check(pack in loot.items, "Full weapon leaves pickup available")
		game.use_slot(0)
		var active = shop.current()
		loot.step(game,0.01)
		check(pack not in loot.items and shop.ammo_left(active) == shop.PACK[active], "Pickup refills only the held weapon")
	loot.clear()
	loot.rng.seed = 0
	loot.defeats = 2
	loot.drop(game,Vector3.ZERO,10)
	check(loot.items.is_empty(), "An empty roll also skips ammo")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("Ammo: ", "FAILED" if failed else "passed")
	quit(1 if failed else 0)
