extends SceneTree

var game
var failed := false

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func _initialize():
	call_deferred("run")

func defeat(at, kind = 1):
	game.spawn(at,kind)
	var zombie = game.enemies.back()
	zombie.rising = 0.0
	game.damage(zombie,Vector3.RIGHT,zombie.hp,1)

func tick(frames):
	for frame in frames:
		game.step(1.0/60,Vector2.ZERO,false,false)

func find_drop(kind):
	for item in game.loot.items:
		if item.kind == kind:
			return item
	return null

func check_ring(item, enabled):
	var rings = item.node.get_children().filter(func(child): return child is MeshInstance3D and child.mesh is TorusMesh)
	check(rings.size() == 1 and rings[0].visible == enabled, item.kind+" ring follows Ground Indicators")
	for child in item.node.get_children():
		if child not in rings:
			check(child.visible, item.kind+" model and shadow stay visible")

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.armory = preload("res://armory.gd").new()
	game.set_physics_process(false)
	game.settings.load_file("")
	game.loot.rng.seed = 14 # Successful rolls for the pickup and timeout checks.
	game.start()
	game.clear_round()
	game.remaining = 25
	game.delay = 60
	var balance = game.armory.cash
	defeat(Vector3(5,0,0))
	check(game.score == 100 and game.armory.cash == balance, "Points immediately, no cash before collection")
	if failed:
		quit(1)
		return
	var cash = find_drop("Cash")
	check(cash != null and cash.model.mesh != null, "A painted cash bundle drops")
	check_ring(cash,false)
	game.mode = "pause"
	var menu = game.hud.menu
	var origin = menu.origin(game.hud.size)
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = game.hud.settings_button().get_center()
	game._unhandled_input(event)
	event.position = origin+menu.tab_rect(menu.ACCESS).get_center()
	game._unhandled_input(event)
	event.position = origin+menu.row(menu.ACCESS,3).get_center()
	for enabled in [true,false,true]:
		game._unhandled_input(event)
		check(game.hero.get_node("FootRing").visible == enabled,"Toggle Granny immediately during pause")
		check_ring(cash,enabled)
	event.position = origin+menu.DONE.get_center()
	game._unhandled_input(event)
	tick(60)
	check(cash.age == 0.0, "Pause freezes loot")
	game.mode = "play"
	tick(35)
	check(game.armory.cash == balance, "Distant cash remains unclaimed")
	for i in 65:
		game.step(1.0/60,Vector2.ZERO,false,false,Vector2(0.8660254,0.5))
	check(game.armory.cash == balance+10 and game.loot.items.is_empty(), "Walk over cash to collect exactly once")
	for i in 3:
		defeat(Vector3(-4+i*3,0,-3),i+1)
	tick(36)
	var kit = find_drop("Medkit")
	check(kit != null, "Defeats can drop health")
	check_ring(kit,true)
	game.hero.position = kit.node.position
	tick(3)
	check(find_drop("Medkit") != null, "Full health leaves kit available")
	game.health = 90
	tick(2)
	check(game.health == 100 and find_drop("Medkit") == null, "Health pickups cap at 100 and disappear")
	defeat(Vector3(2,0,0))
	defeat(Vector3(-14,0,4.8))
	tick(36)
	var jar = find_drop("Jam")
	check(jar != null and absf(jar.node.position.z) <= game.BOUNDS.z, "Jam jar lands inside the play area")
	game.hero.position = jar.node.position
	tick(2)
	check(find_drop("Jam") != null, "Ready ability leaves jar available")
	game.burst()
	tick(2)
	check(game.jam == 0 and find_drop("Jam") == null, "Jam pickup refreshes burst")
	tick(1500)
	check(game.loot.items.is_empty(), "Old loot expires")
	game.start()
	game.clear_round()
	game.wave = game.WAVES.size()
	game.remaining = 1
	var before = game.armory.cash
	defeat(Vector3(6,0,0),3)
	tick(40)
	check(game.mode == "play" and game.armory.cash == before, "Last kill allows time to collect")
	game.hero.position = find_drop("Cash").node.position
	tick(4)
	check(game.armory.cash == before+35 and game.mode == "won", "Last bundle collected before victory")
	game.start()
	game.clear_round()
	game.wave = game.WAVES.size()
	game.remaining = 1
	defeat(Vector3(6,0,0),2)
	tick(620)
	check(game.mode == "won" and game.armory.cash == before+35, "Victory timeout never awards missed loot")
	game.start()
	game.clear_round()
	game.wave = game.WAVES.size()
	game.remaining = 1
	defeat(Vector3(6,0,0),2)
	tick(2)
	var skip := InputEventKey.new()
	skip.keycode = KEY_ENTER
	skip.pressed = true
	game._unhandled_input(skip)
	check(game.mode == "won" and game.armory.cash == before+35, "Skipping forfeits uncollected money")
	game.start()
	game.clear_round()
	game.wave = game.WAVES.size()
	game.remaining = 1
	game.loot.defeats = 3
	game.loot.rng.seed = 0 # Empty roll on a medkit kill.
	defeat(Vector3(6,0,0))
	check(game.loot.items.is_empty(), "An empty roll skips cash and bonus items together")
	check(game.score == 100 and game.armory.cash == before+35, "Empty defeats still score without paying cash")
	tick(1)
	check(game.mode == "won", "No collection delay when the last kill leaves no loot")
	game.visit_depot()
	check(game.loot.items.is_empty(), "No drops survive a return to the depot")
	print("Physical pickups: ", "FAILED" if failed else "passed")
	quit(1 if failed else 0)
