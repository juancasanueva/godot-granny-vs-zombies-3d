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
	game.level = 1
	game.start()
	game.clear_round()
	game.wave = game.WAVES.size() - 1
	game.remaining = 0
	tick(1)
	while game.remaining > 1:
		game.approach()
	game.delay = 0
	tick(1)
	check(game.remaining == 1, "Motor Row reserves a solo entrance after the opening group")
	if failed:
		quit(1)
		return
	var budget = 0
	for enemy in game.enemies.duplicate():
		budget += enemy.hp
		game.damage(enemy,Vector3.RIGHT,enemy.hp,1)
	tick(1)
	var joe = game.enemies.front()
	check(joe.kind == 5 and budget+joe.hp == 91, "Big Joe takes the last slot in the final wave HP budget")
	if failed:
		quit(1)
		return
	check(joe.node.has_node("Body/Chest/Head/Helmet"), "Joe has his own racing helmet")
	# Place this fight on a clear stretch, then introduce one roadblock.
	game.district.obstacles.clear()
	var origin = game.hero.position
	joe.node.position = origin-Vector3.RIGHT*5
	tick(55)
	check(joe.lane.visible and joe.windup > 0, "Joe marks the lane before moving")
	var warning = joe.windup
	game.mode = "pause"
	tick(100)
	check(joe.windup == warning, "Pause freezes the countdown")
	game.mode = "play"
	game.hero.position.z += 3
	tick(104)
	check(game.health == 100 and joe.node.position.x > origin.x+1 and is_equal_approx(joe.node.position.z,origin.z),
		"Sidestepping dodges a locked charge")
	check(not joe.lane.visible and joe.recovery > 0, "Joe rests after overshooting")
	game.hero.position = origin
	joe.node.position = origin-Vector3.RIGHT*5
	joe.recovery = 0
	joe.cooldown = 0
	tick(110)
	check(game.health == 100-game.CONTACT_DAMAGE[5], "Staying in the lane takes one hit")
	joe.node.position = origin-Vector3.RIGHT*5
	joe.recovery = 0
	joe.cooldown = 0
	tick(12)
	game.district.obstacles.append(Rect2(origin.x-3,origin.z-1,0.3,2))
	tick(75)
	check(joe.node.position.x <= origin.x-3 and joe.recovery > 0, "A new obstruction stops the dash")
	game.district.obstacles.clear()
	joe.recovery = 0
	joe.cooldown = 0
	tick(2)
	check(joe.lane.visible, "Joe can charge again")
	game.damage(joe,Vector3.RIGHT,joe.hp,1)
	game.loot.clear()
	tick(1)
	check(not joe.lane.visible and game.mode == "won", "Defeating Joe cancels the warning and completes Motor Row")
	quit(1 if failed else 0)
