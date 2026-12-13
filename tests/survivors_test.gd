extends SceneTree

const Survivors = preload("res://survivors.gd")
const DT = 1.0/60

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
	game.set_physics_process(false)
	game.start()
	game.clear_round()
	var crew = Survivors.new()
	var escort = Survivors.new()
	var origin := Vector3.ZERO
	for variant in 5:
		var rescued = crew.recruit(game,origin,variant)
		check(rescued.visible and rescued.position == origin,"Start each rescue at the marker")
	var guest = escort.recruit(game,origin,5)
	check(crew.members.size() == 5 and escort.members == [guest],"Separate contracts own their followers")

	game.hero.position = Vector3.RIGHT*8
	game.mode = "pause"
	crew.step(game,1.0)
	check(crew.members[0].position == origin,"No following during pause")
	game.mode = "play"
	game.health = 0
	crew.step(game,1.0)
	check(crew.members[0].position == origin,"Stop when Granny falls")
	game.health = game.max_health
	var barrier := Rect2(3,-2,0.5,4)
	game.district.add_block(barrier)
	for frame in 180:
		var previous = guest.position
		crew.step(game,DT)
		escort.step(game,DT)
		check(previous.distance_to(guest.position) < 0.3 and game.open_lane(previous,guest.position),
			"Walk around the barrier without warping or crossing it")
	game.district.remove_block(barrier)
	check(guest.position.distance_to(game.hero.position) < 2.7,"Escort reaches the pad with Granny")
	var group = crew.members.duplicate()
	for survivor in group:
		check(survivor.position.distance_to(game.hero.position) < 3.2 and
			is_equal_approx(survivor.position.y,game.ground(survivor.position)),
			"All five survivors catch up and stay grounded")
		check(survivor.position.distance_to(guest.position) > 1.0,"Leave room for the escort")
		for other in group:
			if other != survivor:
				check(survivor.position.distance_to(other.position) > 1.0,"Spread out in open space")
	escort.release(guest)
	check(escort.members.is_empty() and not guest.visible and guest.is_queued_for_deletion(),
		"Release the escorted survivor at the destination")
	game.hero.position = Vector3.ZERO
	for frame in 120:
		crew.step(game,DT)
	check(group.back().position.distance_to(game.hero.position) < 3.2,"Last rescue keeps following")
	crew.clear()
	check(crew.members.is_empty(),"Clear the roster")
	for survivor in group:
		check(not survivor.visible and survivor.is_queued_for_deletion(),"No survivors left behind on reset")
	print("Survivor followers: ", "FAILED" if failed else "passed")
	quit(1 if failed else 0)
