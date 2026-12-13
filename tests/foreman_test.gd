extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.armory.save_path = ""
	game.endless.save_path = ""
	game.set_physics_process(false)
	game.level = 3
	game.start()
	game.clear_round()
	game.wave = game.WAVES.size()
	game.remaining = 1
	game.approach()
	var boss = game.enemies.front()
	check(boss.kind == 13 and boss.kind in game.BOSSES,"Downtown has its own boss")
	if failed:
		quit(1)
		return
	check(boss.node.has_node("Body/Chest/Head/HardHat"),"The Foreman wears a hard hat")
	boss.node.position = Vector3(3,0,-2)
	game.hero.position = Vector3(-2,0,-2)
	game.shield = 0
	for i in 65:
		game.update_enemies(1.0/60)
	check(boss.marks.size() == 3 and game.health == 100,"Three marked lanes before the slam")
	if failed:
		quit(1)
		return
	var before = boss.windup
	game.mode = "pause"
	game.step(1.5,Vector2.ZERO,false,false)
	check(boss.windup == before,"Pause freezes the slam")
	game.mode = "play"
	game.hero.position.z = -0.5
	for i in 70:
		game.update_enemies(1.0/60)
	check(game.health == 100 and boss.marks.is_empty(),"Moving between the cracks avoids damage")
	game.damage(boss,Vector3.RIGHT,ceili(boss.hp*0.5),1)
	boss.cooldown = 0.0
	game.hero.position = boss.node.position+Vector3.LEFT*4.5
	game.update_enemies(0.01)
	check(boss.marks.size() == 5,"Five cracks at half health")
	for i in 70:
		game.update_enemies(1.0/60)
	check(game.health == 100-game.CONTACT_DAMAGE[boss.kind],"Standing in a lane takes one hit")
	boss.cooldown = 0.0
	game.update_enemies(0.01)
	check(not boss.marks.is_empty(),"The next warning appears")
	var previous = boss.marks.duplicate()
	var score = game.score
	game.damage(boss,Vector3.RIGHT,boss.hp,1)
	check(game.enemies.is_empty() and boss.marks.is_empty(),"Defeat cancels the slam")
	check(previous.all(func(m): return not m.visible),"No lingering warning after death")
	check(game.score == score+game.BOUNTY[boss.kind]*10,"Award the Foreman bounty")
	print("The Foreman: ","FAILED" if failed else "OK")
	quit(1 if failed else 0)
