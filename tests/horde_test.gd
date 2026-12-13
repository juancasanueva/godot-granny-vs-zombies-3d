extends SceneTree

var game
var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	call_deferred("run")

func put(kind, pos):
	game.add_enemy(pos,kind)
	var e = game.enemies.back()
	e.rising = 0.0
	return e

func tick(frames):
	for frame in frames:
		game.step(1.0/60,Vector2.ZERO,false,true)

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.start()
	for wave in [2,3,4]:
		game.clear_round()
		game.wave = wave
		game.remaining = game.WAVES[wave-1]
		while game.remaining > 0:
			game.approach()
		var kinds = game.enemies.map(func(e): return e.kind)
		check(9 in kinds and 11 in kinds, "Dog and Exploder join regular waves")
		check(kinds.has(10) == (wave >= 3), "Armor joins from wave three")
		check(kinds.count(12) == int(wave == 3), "One Golden zombie per district")
	if failed:
		quit(1)
		return
	game.clear_round()
	game.remaining = 1
	game.delay = 60
	game.district.obstacles.clear()
	var origin = game.hero.position
	var front = put(game.ARMORED,origin+Vector3.RIGHT*4)
	game.damage(front,Vector3.RIGHT,1,1)
	check(front.hp == 2.5, "Even a one-point frontal hit is halved")
	game.damage(front,Vector3.BACK,1,1)
	check(front.hp == 1.5, "Side hits bypass the plate")
	var back = put(game.ARMORED,origin+Vector3.RIGHT*5)
	game.damage(back,Vector3.LEFT,1,1)
	check(back.hp == 2, "Rear hits deal full damage")
	game.clear_round()
	var first = put(game.EXPLODER,origin+Vector3.RIGHT)
	var second = put(game.EXPLODER,origin+Vector3.RIGHT*3)
	var near = put(1,origin+Vector3.RIGHT*4.5)
	var far = put(1,origin+Vector3.RIGHT*8)
	var buried = put(1,origin+Vector3.RIGHT*2)
	buried.rising = game.RISE_TIME
	game.damage(first,Vector3.RIGHT,1,1)
	check(near.hp == game.LIFE[1] and second.hp == game.LIFE[game.EXPLODER] and game.health == 100, "No blast on a nonlethal hit")
	var score = game.score
	game.damage(first,Vector3.RIGHT,first.hp,1)
	check(game.enemies.size() == 2 and near.hp <= 0 and buried.hp == game.LIFE[1] and far.hp == game.LIFE[1],
		"Chain blasts hit nearby surfaced enemies only")
	check(game.health == 100-game.CONTACT_DAMAGE[game.EXPLODER], "Nearby Granny takes blast damage")
	game.damage(second,Vector3.RIGHT,2,1)
	check(game.score-score == (game.BOUNTY[9]*2+10)*10 and game.loot.defeats == 3,
		"An already defeated target in an area attack cannot pay out or explode twice")
	game.clear_round()
	var dog = put(game.DOG,origin-Vector3.RIGHT*7)
	check(dog.node.has_node("Body/Chest/Tail") and dog.node.has_node("Body/Chest/FrontL"), "Use a quadruped rig")
	var start = dog.node.position
	var turns = []
	for i in 55:
		var before = dog.node.position
		tick(1)
		turns.append((dog.node.position-before).normalized().z)
	check(dog.node.position.distance_to(start) > 2.4 and turns.max()-turns.min() > 0.35,
		"Dogs rush faster than runners and change course")
	game.clear_round()
	var gold = put(game.GOLDEN,origin+Vector3.RIGHT*4)
	var balance = game.armory.cash
	tick(30)
	check(gold.node.position.distance_to(origin) > 5, "Gold flees instead of attacking")
	var timeout = gold.escape
	game.mode = "pause"
	tick(90)
	check(gold.escape == timeout, "Pause freezes escape time")
	game.mode = "play"
	game.damage(gold,Vector3.RIGHT,gold.hp,1)
	check(game.loot.cash_left() and game.armory.cash == balance, "Bonus cash must be picked up")
	game.hero.position = gold.node.position
	tick(45)
	check(game.armory.cash == balance+100, "Golden pickup pays 100 before perks")
	game.clear_round()
	game.remaining = 0
	var runaway = put(game.GOLDEN,game.hero.position+Vector3.RIGHT*4)
	var prior = game.score
	tick(855)
	check(game.wave == 5 and game.enemies.is_empty() and game.score == prior and not game.loot.cash_left(),
		"An escaped Golden zombie cannot stall the wave or award loot")
	quit(1 if failed else 0)
