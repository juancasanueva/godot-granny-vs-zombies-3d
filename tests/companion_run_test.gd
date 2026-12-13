extends SceneTree

const Run = preload("res://companion_run.gd")
const TINT = Color("3bd2b9")

class FakeArt:
	var color: Color
	var pulses := 0

	func build(parent: Node3D, _kind: int, tint: Color) -> Node3D:
		color = tint
		var model := Node3D.new()
		parent.add_child(model)
		return model

	func animate(_model: Node3D, _time: float, _moving: bool, action: float):
		if action == 1.0:
			pulses += 1

var game
var buddy = Run.new()
var art := FakeArt.new()
var failed := false

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func _initialize():
	call_deferred("run")

func tick(frames: int):
	for frame in frames:
		buddy.step(game,1.0/60)

func put(distance: float):
	game.add_enemy(Vector3.RIGHT*distance,3)
	var enemy = game.enemies.back()
	enemy.rising = 0.0
	return enemy

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.start()
	game.clear_round()
	buddy.begin(game,1,1,TINT,art)
	var dog = buddy.model
	game.hero.position = Vector3.RIGHT*6
	tick(60)
	check(art.color == TINT and dog.position.distance_to(game.hero.position) < 1.6,
		"Bring the chosen color and catch up to Granny")
	buddy.begin(game,0,1,TINT,art)
	check(dog.is_queued_for_deletion() and not buddy.model,"Going solo removes the companion")
	game.hero.position = Vector3.ZERO
	test_drone_corner(false)
	test_drone_corner(true)
	for tier in [1,2,3]:
		test_dog(tier)
		test_drone(tier)
		test_cat(tier)
		test_medic(tier)
	buddy.clear()
	print("Companion simulation: ", "FAILED" if failed else "passed")
	quit(1 if failed else 0)

func test_dog(tier: int):
	game.clear_round()
	buddy.begin(game,1,tier,TINT,art)
	var far = put(6.0)
	tick(60)
	check(far.hp == 7,"Dog stays with Granny rather than chasing distant enemies")
	var near = put(2.5)
	var state = game.rng.state
	var pulses = art.pulses
	tick(50)
	check(near.hp == 7-(1+tier) and buddy.model.position.distance_to(near.node.position) < 1.1 and art.pulses == pulses+1,
		"Dog runs up and bites once at its upgraded strength")
	check(game.rng.state == state,"Companion actions preserve the wave random stream")
	check(Run.stats(1,tier) == "%d damage every 1.5s" % (tier+1),"Show bite damage")

func test_drone_corner(with_fallback: bool):
	game.clear_round()
	buddy.begin(game,3,1,TINT,art)
	buddy.model.position = Vector3.ZERO
	var target = put(5.0)
	var fallback = null
	if with_fallback:
		fallback = put(6.0)
		fallback.node.position = Vector3.FORWARD*6
	# The first follow step moves the drone just behind the corner.
	var corner := Rect2(2.0,0.04,0.5,1.0)
	game.district.add_block(corner)
	check(game.open_lane(buddy.model.position,target.node.position),"Clear before following Granny")
	var pulses = art.pulses
	tick(1)
	check(not game.open_lane(buddy.model.position,target.node.position),"Corner now blocks the shot")
	game.district.remove_block(corner)
	check(target.hp == 7,"No damage through the corner")
	if with_fallback:
		check(fallback.hp == 6,"Drone immediately picks a visible alternative")
	else:
		check(art.pulses == pulses,"No beam action without a clear shot")
		tick(1)
		check(target.hp == 6 and art.pulses == pulses+1,"Blocked shot does not consume cooldown")

func test_drone(tier: int):
	game.clear_round()
	buddy.begin(game,3,tier,TINT,art)
	var buried = put(1.0)
	buried.rising = 0.4
	var dead = put(2.0)
	dead.hp = 0
	var other = put(7.0)
	var target = put(5.0)
	game.mode = "pause"
	tick(200)
	check(target.hp == 7,"No attacks during pause")
	game.mode = "play"
	var barrier := Rect2(3.0,-2.0,0.5,4.0)
	game.district.add_block(barrier)
	tick(60)
	check(target.hp == 7,"Drone does not fire through obstacles")
	game.district.remove_block(barrier)
	tick(108)
	check(buried.hp == 7 and other.hp == 7 and target.hp == 7-tier,
		"Drone picks the nearest surfaced enemy and waits before firing again")
	tick(1)
	check(target.hp == 7-2*tier,"Drone fires again after 1.8 seconds")
	check(Run.stats(3,tier) == "%d damage every 1.8s" % tier,"Show drone damage")

func test_cat(tier: int):
	game.clear_round()
	buddy.begin(game,2,tier,TINT,art)
	game.armory.ranks.cash = 1
	var balance = game.armory.cash
	var reach = 3+2*tier
	var at = Vector3.RIGHT*(reach-0.5)
	game.loot._spawn(game,at,at,"Cash",10)
	game.loot._spawn(game,at,at,"Medkit",25)
	game.loot._spawn(game,at,at+Vector3.RIGHT,"Cash",50)
	game.health = 50
	tick(100)
	check(game.armory.cash == balance,"Cat waits for the bundle to land")
	game.loot.step(game,0.4)
	tick(150)
	check(game.armory.cash == balance+12 and game.loot.receipts.size() == 1
		and game.loot.receipts[0].text == "+$12" and game.loot.items.size() == 2
		and game.health == 50,"Cat collects only nearby cash once, with perks and receipt")
	check(Run.stats(2,tier) == "Fetch cash within %d m" % reach,"Show cat range")

func test_medic(tier: int):
	game.clear_round()
	game.health = 50
	buddy.begin(game,4,tier,TINT,art)
	tick(359)
	check(game.health == 50,"Medic waits for the first interval")
	tick(1)
	var heal = 2+2*tier
	check(game.health == 50+heal,"Medic heals at its upgraded strength")
	game.health = game.max_health-1
	tick(360)
	check(game.health == game.max_health,"Healing stops at max health")
	game.health = 0
	tick(360)
	check(game.health == 0,"Medic cannot revive Granny")
	game.health = game.max_health
	check(Run.stats(4,tier) == "+%d HP every 6s" % heal,"Show healing interval")
