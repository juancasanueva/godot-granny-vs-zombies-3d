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
	check(game.District.LEVELS[6].title == "Deadwater Beach", "Beach follows Central Station")
	check(game.BOSSES[6] == 28 and game.WAVE_SETS[6].size() == 11, "Captain closes wave eleven")
	check(game.career.stars.size() > 6, "Beach has a separate star rating")
	check(game.hud.book.ENTRIES.filter(func(p): return p.kind in [26,27,28]).size() == 3, "Three beach profiles")
	if failed:
		game.free()
		quit(1)
		return

	game.level = 6
	game.start()
	for number in [1,2,4]:
		game.clear_round()
		game.wave = number
		game.remaining = game.wave_size()
		while game.remaining > 0:
			game.approach()
		check(game.enemies.any(func(e): return e.kind == 26), "Surfers from wave one")
		check(game.enemies.any(func(e): return e.kind == 27) == (number >= 2), "Lifeguards from wave two")
		game.update_enemies(1.0)
		game.update_enemies(0.05)
	game.clear_round()
	game.wave = 11
	game.remaining = 1
	game.approach()
	var boss = game.enemies.front()
	check(boss.kind == 28 and game.enemies.size() == 1, "Solo Captain")
	boss.node.position = Vector3(4,0,0)
	for i in 300:
		game.update_enemies(1.0/60)
		if boss.mark.visible:
			break
	check(boss.mark.visible, "Captain gives warning before the surge")
	game.damage(boss,Vector3.RIGHT,100,1)
	check(not boss.mark.visible and game.career.records.defeated.get(28) == 1, "Clear warning and credit Captain")
	game.loot.clear()
	game.step(1.0/60,Vector2.ZERO,false,false)
	check(game.mode == "won" and game.career.stars[6] > 0, "Finishing the beach earns stars")

	game.endless.active = true
	game.start()
	game.endless.rng.seed = 421
	game.wave = 2
	var picks = []
	for i in 150:
		picks.append(game.endless.pick(game))
	check(26 in picks and 27 in picks, "Both beach zombies join Endless")
	game.clear_round()
	game.district.beach.advance(game,12.0)
	game.wave = 5
	game.remaining = 1
	game.approach()
	check(game.enemies.front().kind == 28, "Captain leads beach Endless rotation")
	for i in 130:
		game.update_enemies(1.0/60)
	check(game.health < game.max_health, "The Captain's surge lands at high tide")
	game.free()
	await create_timer(0.25).timeout
	print("Deadwater Beach: ", "FAILED" if failed else "OK")
	quit(int(failed))
