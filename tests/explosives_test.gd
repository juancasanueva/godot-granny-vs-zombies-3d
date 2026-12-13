extends SceneTree

var failed := false
var game

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func _initialize():
	call_deferred("run")

func target(x, z, kind = 1, buried = false):
	game.spawn(Vector3(x,0,z),kind)
	var enemy = game.enemies.back()
	if not buried:
		enemy.rising = 0.0
	return enemy

func run():
	var view = SubViewport.new()
	view.size = Vector2i(1280,720)
	root.add_child(view)
	game = load("res://street.tscn").instantiate()
	view.add_child(game)
	game.set_physics_process(false)
	game.armory = preload("res://armory.gd").new()
	await process_frame
	game.visit_depot()
	game.open_shop()
	var shop = game.armory
	shop.cash = 700
	check(shop.GEAR.has(8) and shop.GEAR.has(9), "Both explosive items are available")
	if failed:
		quit(1)
		return
	game.depot_input(KEY_UP,false,Vector2.ZERO)
	check(game.selection == 7, "Wrap to the bottom row")
	for id in [8,9]:
		game.depot_input(KEY_RIGHT,false,Vector2.ZERO)
		var card = game.hud.item_rect(id)
		check(game.selection == id and game.hud.shop_action(card.get_center()) == "item%d" % id, "Keyboard and mouse agree")
		check(not card.intersects(game.hud.centered(game.hud.EXIT)), "Cards stay above the footer")
		game.depot_input(KEY_ENTER,false,Vector2.ZERO)
		check(shop.current() == id and game.hero.get_meta("prop") == game.art.PROPS[id-1], "Equip the matching painted prop")
	check(shop.cash == 0 and shop.slots == [1,8,9], "One purchase per explosive")
	game.start()
	game.clear_round()
	game.remaining = 8
	game.delay = 45
	game.loot.rng.seed = 14
	game.use_slot(1)
	var near = target(1,0)
	target(6,0)
	target(6,2.8)
	var buried = target(6,1,1,true)
	var mouse = InputEventMouseMotion.new()
	mouse.position = game.camera.unproject_position(Vector3(6,1.1,0))
	view.push_input(mouse,true)
	game.step(0.01,Vector2.ZERO,true,false)
	var melon = game.shots.front()
	game.update_shots(0.22)
	check(melon.node.position.y > 1.8 and game.score == 0, "Grenade arcs over nearby zombies")
	game.use_slot(2)
	game.update_shots(0.25)
	var low = melon.node.position.y
	game.update_shots(0.10)
	check(low < 0.45 and melon.node.position.y > low and game.score == 0, "Grenade bounces before bursting")
	game.update_shots(0.2)
	check(game.shots.is_empty() and game.effects.has_node("Blast") and game.score == 200, "Grenade explodes at the cursor after switching slots")
	check(near.hp == game.LIFE[1] and buried.hp == game.LIFE[1] and game.loot.items.size() == 2, "Only surfaced zombies in the blast drop loot")
	game.clear_round()
	# Add the distant target first to catch order-dependent collisions.
	var far = target(8,0)
	target(3,0)
	target(3,2.7)
	var brute = target(4,1,3)
	game.cooldown = 0
	game.step(0.01,Vector2.ZERO,true,true)
	check(game.shots.size() == 1 and game.shots.front().gear == 9, "Auto attack sends a rocket")
	game.update_shots(0.65)
	check(game.effects.has_node("Blast") and game.shots.is_empty(), "Rocket explodes on first contact even in a long frame")
	check(game.score == 400 and far.hp == game.LIFE[1] and brute.hp == game.LIFE[3]-4 and game.health == 100, "Rocket hits each nearby zombie once and spares Granny")
	game.clear_round()
	game.fire(Vector3.RIGHT)
	game.update_shots(1.5)
	check(game.shots.is_empty() and game.effects.has_node("Blast"), "A missed rocket bursts at the end of its flight")
	game.burst()
	check(game.shots.size() == 24 and game.shots.front().gear == 1, "Jam Burst keeps its original shots")
	game.clear_round()
	print("Explosives: ", "FAILED" if failed else "passed")
	quit(1 if failed else 0)
