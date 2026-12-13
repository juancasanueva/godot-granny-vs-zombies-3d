extends SceneTree

var game
var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func tick(frames):
	for i in frames:
		game.update_enemies(1.0/60)
		game.effects.step(1.0/60)

func clear_minis(boss,count):
	var children = game.enemies.filter(func(e): return e.node != boss.node)
	check(children.size() == count and game.remaining == 0,"Summon the right number without spending wave slots")
	for e in children:
		check(e.kind == game.CLOWN and e.small and e.hp == 2 and e.node.scale.x < boss.node.scale.x*0.5,
			"Only miniature Clowns answer the call")
		game.damage(e,Vector3.RIGHT,e.hp,1)
	check(game.enemies.size() == 1,"Summoned Clowns do not split")

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory = game.armory.get_script().new()
	game.endless = game.endless.get_script().new()
	if "career" in game:
		game.career = game.career.get_script().new()
	if game.District.LEVELS.size() != 5 or game.BOSSES.size() != 5:
		push_error("Missing Abandoned Carnival and its boss")
		quit(1)
		return
	game.level = 4
	game.start()
	check(game.District.LEVELS[4].title == "Abandoned Carnival","Board the fifth district")
	game.clear_round()
	game.wave = game.WAVES.size()
	game.remaining = 1
	game.approach()
	var boss = game.enemies.front()
	check(boss.kind == game.RINGMASTER and boss.node.scale.x > 1.65,"A giant Ringmaster closes the carnival")
	check(game.endless.boss_index(5,4,game.BOSSES.size()) == 4,"Carnival opens its Endless boss rotation with the Ringmaster")
	# Stage the charge on a clear section of street.
	game.district.obstacles.clear()
	boss.node.position = Vector3.LEFT*6
	tick(60)
	check(boss.windup > 0 and not boss.lane.visible,"Calling the troupe has a separate tell")
	tick(62)
	clear_minis(boss,2)
	check(boss.lane.visible and boss.windup > 0,"The charge lane appears before the dash")
	var clock = boss.windup
	game.mode = "pause"
	game.step(1.0,Vector2.ZERO,false,false)
	check(boss.windup == clock,"Pausing freezes the charge")
	game.mode = "play"
	game.hero.position.z = 3
	tick(108)
	check(game.health == game.max_health and boss.node.position.x > 1 and absf(boss.node.position.z) < 0.01,
		"A sidestep dodges the committed charge")
	check(boss.recovery > 0 and not boss.lane.visible,"Recover after overshooting")
	game.damage(boss,Vector3.LEFT,ceili(boss.hp*0.5),1)
	boss.node.position = Vector3.LEFT*5
	game.hero.position = Vector3.ZERO
	for i in 200:
		tick(1)
		if game.enemies.size() > 1:
			break
	clear_minis(boss,3)
	for i in 270:
		tick(1)
		if boss.recovery > 0:
			break
	check(game.health == game.max_health-game.CONTACT_DAMAGE[boss.kind],"Staying in the lane takes one Ringmaster hit")
	check(game.enemies.size() == 1,"Second act does not summon endlessly")
	boss.recovery = 0
	boss.cooldown = 0
	boss.node.position = Vector3.LEFT*5
	tick(3)
	check(boss.lane.visible,"The next charge is marked")
	game.damage(boss,Vector3.RIGHT,boss.hp,1)
	game.loot.clear()
	game.step(0.02,Vector2.ZERO,false,true)
	check(not boss.lane.visible and game.mode == "won","Defeat clears the lane and finishes the campaign")
	if "career" in game:
		check(game.career.stars[4] > 0,"Carnival awards district stars")
	game.free()
	await create_timer(0.2).timeout
	print("Ringmaster: ", "FAILED" if failed else "OK")
	quit(int(failed))
