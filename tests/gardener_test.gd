extends SceneTree

var game
var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	call_deferred("run")

func tick(frames):
	for frame in frames:
		game.step(1.0/60,Vector2.ZERO,false,true)

func defeat(enemy):
	game.damage(enemy,Vector3.RIGHT,enemy.hp,1)

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.start()
	game.clear_round()
	game.wave = 4
	game.remaining = 0
	tick(1)
	check(game.wave == 5, "Start the finale after clearing wave four")
	for i in game.remaining:
		if game.remaining <= 1:
			break
		game.approach()
	game.delay = 0
	tick(1)
	check(game.remaining == 1, "Reserve the final entrance until the street is clear")
	check(game.enemies.all(func(e): return e.kind < 4), "No boss in the opening groups")
	if failed:
		quit(1)
		return
	for enemy in game.enemies.duplicate():
		defeat(enemy)
	tick(1)
	var boss = game.enemies.front()
	check(boss.kind == 4 and game.remaining == 0 and boss.rising > 0, "One buried boss closes Willow Park")
	if failed:
		quit(1)
		return
	check(boss.node.get_node("Body/Chest/Head").has_node("StrawHat"), "The Gardener wears a straw hat")
	tick(58)
	var arm = boss.node.get_node("Body/Chest/SleeveL")
	var raised = arm.rotation.x
	game.mode = "pause"
	tick(90)
	check(arm.rotation.x == raised and game.enemies.size() == 1, "Pause freezes the summoning windup")
	game.mode = "play"
	tick(65)
	check(arm.rotation.x != raised and game.enemies.size() == 3, "The first slam summons two walkers")
	check(game.remaining == 0 and game.enemies.back().rising > 0, "Summons emerge without consuming wave slots")
	game.damage(boss,Vector3.RIGHT,ceili(boss.hp*0.5),1)
	tick(90)
	check(game.enemies.size() == 6, "At half health the second slam adds three zombies")
	tick(95)
	check(game.enemies.size() == 6, "Neither summon repeats")
	defeat(boss)
	tick(1)
	check(game.mode == "play", "Defeating the boss does not skip surviving summons")
	for minion in game.enemies.duplicate():
		defeat(minion)
	game.loot.clear()
	tick(1)
	check(game.mode == "won", "The last minion unlocks victory")
	for level in [0,1,2]:
		game.level = level
		game.start()
		check(game.enemies.size() == 3 and game.enemies.all(func(e): return e.kind == 1),
			"Starting a district restores the opening walkers")
		game.clear_round()
		game.wave = game.WAVES.size()
		game.remaining = 1
		game.approach()
		var last = game.enemies.front()
		check((last.kind == 4) == (level == 0), "Only Willow Park ends with The Gardener")
		if level == 0:
			tick(55)
			defeat(last)
			game.loot.clear()
			tick(90)
			check(game.mode == "won" and game.enemies.is_empty(), "A lethal hit cancels a pending summon")
	quit(1 if failed else 0)
