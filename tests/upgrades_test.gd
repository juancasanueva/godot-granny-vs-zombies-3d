extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func press(game, code):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_input(event)

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var shop = game.armory
	if not shop.has_method("buy_upgrade"):
		push_error("Missing Armory upgrades")
		quit(1)
		return
	var path = "user://test_upgrades_%d.cfg" % OS.get_process_id()
	var legacy := ConfigFile.new()
	legacy.set_value("shop","cash",100)
	legacy.set_value("shop","owned",[1,2])
	legacy.set_value("shop","slots",[1,2])
	legacy.set_value("shop","perks",{"heart":2})
	legacy.set_value("ammo","2",3)
	legacy.save(path)
	shop.open(path)
	check(shop.tier(2) == 0 and shop.capacity(2) == 288 and shop.ammo_left(2) == 3,"Legacy inventory starts at base tier")
	check(shop.interval(2) == shop.GEAR[2].interval,"Base timing unchanged")
	var original = FileAccess.get_sha256(path)
	press(game,KEY_ENTER)
	press(game,KEY_E)
	press(game,KEY_RIGHT)
	press(game,KEY_U)
	check(shop.cash == 100 and shop.tier(2) == 0,"Not enough cash")
	shop.cash = 30000
	check(not shop.buy_upgrade(3) and not shop.buy_upgrade(0),"Unowned and invalid IDs cannot upgrade")
	check(FileAccess.get_sha256(path) == original,"Failed purchases leave the save untouched")
	var grip = game.hero.get_node("Body/Chest/Grip")
	press(game,KEY_U)
	check(shop.tier(2) == 1 and shop.cash == 29850 and shop.current() == 1,"Upgrade selected gear without switching slots")
	check(shop.capacity(2) == 336 and shop.ammo_left(2) == 3,"Extra room isn't a refill")
	check(grip.get_node("Sherbet").material_overlay != null and grip.get_node("Preserver").material_overlay == null,"Only upgraded props get a finish")
	var point = game.hud.centered(game.hud.UPGRADE).get_center()
	game.depot_input(KEY_NONE,true,point)
	check(shop.tier(2) == 2 and shop.cash == 29550,"Clickable upgrade buys exactly one tier")
	press(game,KEY_U)
	check(shop.tier(2) == 3 and shop.cash == 29050,"Final tier price")
	press(game,KEY_U)
	check(shop.cash == 29050 and shop.tier(2) == 3,"Never charge past maximum")
	shop.stock[2] = shop.capacity(2)-1
	press(game,KEY_R)
	check(shop.ammo_left(2) == 432 and shop.cash == 29049,"Partial last refill at expanded capacity")
	var restored = shop.get_script().new()
	restored.open(path)
	check(restored.cash == shop.cash and restored.ammo_left(2) == 432 and restored.tier(2) == 3,"Wallet, upgrades and stock reload together")
	check(restored.rank("heart") == 2 and restored.slots == [1,2] and restored.active == 0,"Keep perks and slots")
	press(game,KEY_ESCAPE)
	press(game,KEY_F)
	press(game,KEY_U)
	check(shop.tier(1) == 0,"Perks never buy gear upgrades")
	for id in shop.GEAR:
		shop.choose(id)
		for rank in range(shop.tier(id)+1,4):
			check(shop.buy_upgrade(id),"All nine items can upgrade")
			check(is_equal_approx(shop.interval(id),shop.GEAR[id].interval/(1+rank*0.1)),"Tier speed")
			check(shop.capacity(id) == (6+rank)*shop.PACK[id],"Tier capacity")
		game.start()
		game.clear_round()
		game.delay = 100
		var stock = shop.ammo_left(id)
		game.step(0.01,Vector2.ZERO,true,false)
		check(is_equal_approx(game.cooldown,shop.GEAR[id].interval/1.3),"Combat uses the upgraded rate")
		check(shop.ammo_left(id) == stock-1,"One charge per attack")
		game.burst()
		check(shop.ammo_left(id) == stock-1,"Jam Burst stays free")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	game.queue_free()
	await process_frame
	print("Upgrades: ", "FAILED" if failed else "OK")
	quit(int(failed))
