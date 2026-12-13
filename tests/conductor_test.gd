extends SceneTree

var failed := false
var game

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func _initialize():
	run.call_deferred()

func tick(count):
	for i in count:
		game.step(1./60,Vector2.ZERO,false,false)

func finale():
	game.start()
	game.clear_round()
	game.remaining = 1
	game.wave = 10
	game.approach()
	return game.enemies.front()

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	if game.BOSSES.size() < 6 or game.BOSSES[5] != 20:
		push_error("Missing sixth boss")
		game.free()
		quit(1)
		return
	game.level = 5
	var boss = finale()
	check(boss.kind == 20 and boss.node.scale.x > 1.65,"Giant Conductor closes Central Station")
	boss.node.position = Vector3(4,0,0)
	var rail = game.district.railway
	tick(120)
	check(game.remaining == 0 and game.enemies.size() == 4,"Passengers don't consume campaign slots")
	check(rail.warning > 0 and game.mix.station_caption() != "","Boss signals an early arrival")
	for e in game.enemies.duplicate():
		if e != boss:
			check(e.kind == 1 and e.node.has_meta("passenger"),"Summoned passengers wear the railway costume")
			game.damage(e,Vector3.RIGHT,10,1)
	tick(10)
	check(boss.dash > 0 and boss.lane.visible,"Conductor telegraphs the charge")
	var heading = boss.heading
	game.hero.position.z = 2.8
	tick(100)
	check(boss.heading.is_equal_approx(heading) and boss.node.position.x < 0 and game.health == game.max_health,"A sidestep evades the committed charge")
	boss.hp = 40
	tick(200)
	check(boss.calls == 2 and game.enemies.size() == 5,"Four more passengers at half health")
	for e in game.enemies.duplicate():
		game.damage(e,Vector3.RIGHT,100,1)
	check(game.career.stats.bosses == 1 and not boss.lane.visible,"Defeat clears the lane and counts the boss")
	game.loot.clear()
	tick(2)
	check(game.mode == "won" and game.career.stars[5] > 0,"Tenth wave awards station progress")
	game.level = 4
	game.endless.active = true
	boss = finale()
	tick(120)
	check(boss.kind == 20 and game.enemies.size() == 4 and not game.district.railway,"Endless summons work away from the tracks")
	game.free()
	await create_timer(0.25).timeout
	print("Conductor: ","FAILED" if failed else "OK")
	quit(int(failed))
