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

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.level = 2
	game.start()
	game.clear_round()
	game.wave = game.WAVES.size() - 1
	game.remaining = 0
	tick(1)
	while game.remaining > 1:
		game.approach()
	game.delay = 0
	tick(1)
	check(game.remaining == 1, "Hollow Hill reserves the last entrance for The Undertaker")
	if failed:
		quit(1)
		return
	var budget = 0
	for enemy in game.enemies.duplicate():
		budget += enemy.hp
		game.damage(enemy,Vector3.RIGHT,enemy.hp,1)
	tick(1)
	var boss = game.enemies.front()
	check(boss.kind == 6 and boss.hp == 51 and budget+boss.hp == 107, "Keep Hollow Hill's final HP budget")
	if failed:
		quit(1)
		return
	check(boss.node.has_node("Body/Chest/Head/TopHat") and boss.node.has_node("Body/Chest/SleeveL/HandL/Bell"),
		"The Undertaker carries a bell and wears a top hat")
	var start = game.hero.position
	tick(55)
	check(boss.marks.size() == 1 and boss.windup > 0, "One circle warns Granny before the first toll")
	var mark = boss.marks.front()
	var center = mark.global_position
	var elapsed = boss.windup
	game.mode = "pause"
	tick(120)
	check(elapsed == boss.windup and game.health == 100, "Pause freezes the countdown")
	game.mode = "play"
	game.hero.position = start+game.RIGHT*3
	tick(25)
	check(mark.global_position.is_equal_approx(center), "The circle stays where the bell rang")
	tick(50)
	check(game.health == 100 and boss.marks.is_empty(), "Leaving the circle avoids damage")
	game.damage(boss,Vector3.RIGHT,ceili(boss.hp*0.5),1)
	boss.cooldown = 0
	tick(2)
	check(boss.marks.size() == 3, "At half health the spell covers three locations")
	game.hero.position = boss.marks.back().global_position
	tick(75)
	check(game.health == 100-game.CONTACT_DAMAGE[6], "An outside circle deals one hit")
	var hp = game.health
	boss.cooldown = 0
	game.shield = 2
	tick(76)
	check(game.health == hp, "A toll respects Granny's protection")
	boss.cooldown = 0
	tick(2)
	var pending = boss.marks.front()
	game.damage(boss,Vector3.RIGHT,boss.hp,1)
	game.loot.clear()
	tick(1)
	check(not is_instance_valid(pending) or not pending.visible, "A lethal hit cancels pending circles")
	check(game.mode == "won" and game.health == hp, "Hollow Hill ends after The Undertaker falls")
	game.start()
	check(game.enemies.size() == 3 and game.wave == 1, "Restart resets the finale")
	quit(1 if failed else 0)
