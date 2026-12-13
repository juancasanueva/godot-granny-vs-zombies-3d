extends SceneTree

const DT := 1.0 / 60
var game
var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	call_deferred("run")

func put(kind, x):
	var spot = game.hero.position + Vector3.RIGHT*x
	if kind == game.CLOWN:
		game.troupe.miniature(game,spot,1)
	else:
		game.add_enemy(spot,kind)
	var e = game.enemies.back()
	e.rising = 0.0
	e.node.get_node("Body").position.y = 0
	return e

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.muted = true
	game.armory = preload("res://armory.gd").new()
	game.career = game.career.get_script().new()
	game.start()
	for kind in [game.SPIDER,game.CLOWN,game.DOG]:
		game.clear_round()
		var e = put(kind,0.2)
		var hp = e.hp
		game.fire(Vector3.RIGHT)
		game.update_shots(DT)
		check(e.hp == hp-1 and game.shots.is_empty(),"Point-blank hit on kind %d" % kind)

	game.clear_round()
	var far = put(1,2.2)
	var near = put(game.DOG,1.3)
	var before = near.hp
	game.fire(Vector3.RIGHT)
	game.update_shots(0.1)
	check(near.hp == before-1 and far.hp == game.LIFE[1],"Hit the first target crossed, not the frame endpoint")
	game.clear_round()
	var behind = put(1,-0.2)
	var buried = put(1,0.3)
	buried.rising = game.RISE_TIME
	game.fire(Vector3.RIGHT)
	game.update_shots(DT)
	check(behind.hp == game.LIFE[1] and buried.hp == game.LIFE[1] and game.shots.size() == 1,
		"Close targets behind Granny and underground stay untouched")

	for kind in [1,game.SPIDER,game.CLOWN,game.DOG]:
		game.clear_round()
		var e = put(kind,1.1)
		game.shield = 1.0
		var hp = game.health
		var closest = INF
		for i in 45:
			game.update_enemies(DT)
			closest = minf(closest,e.node.position.distance_to(game.hero.position))
		check(closest >= 0.65 and game.health == hp,"Kind %d stays outside Granny during protection" % kind)
		game.shield = 0
		game.update_enemies(DT)
		check(game.health == hp-game.CONTACT_DAMAGE[kind],"Kind %d can still attack at contact" % kind)
		game.health = hp
		e.node.position = game.hero.position
		game.update_enemies(DT)
		check(e.node.position.distance_to(game.hero.position) >= 0.65,"Separate coincident bodies for kind %d" % kind)

	game.clear_round()
	game.shield = 1.0
	game.remaining = 1
	game.delay = 10
	var dog = put(game.DOG,0.83)
	for i in 12:
		game.step(DT,Vector2.UP,false,true)
		check(dog.node.position.x-game.hero.position.x > 0.75,"Walking into the dog keeps it in front")
	var dog_hp = dog.hp
	game.step(DT,Vector2.UP,true,true)
	check(dog.hp == dog_hp-1,"Auto-aim hits a dog while walking into it")

	game.clear_round()
	var gate = game.district.traffic.gates.front()
	game.hero.position = gate.node.position + Vector3.RIGHT*2.7
	var in_front = put(1,-1.0)
	var beyond = put(1,-4.4)
	game.fire(Vector3.LEFT)
	game.update_shots(0.3)
	check(in_front.hp == game.LIFE[1]-1,"A target before a barrier takes the hit")
	game.enemies.erase(in_front)
	in_front.node.queue_free()
	game.fire(Vector3.LEFT)
	game.update_shots(0.3)
	check(beyond.hp == game.LIFE[1] and game.shots.is_empty(),"A barrier stops a shot before the target beyond it")
	quit(1 if failed else 0)
