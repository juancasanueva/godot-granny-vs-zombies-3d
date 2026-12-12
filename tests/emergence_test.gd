extends SceneTree

var failed := false

func check(ok: bool, rule: String):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	call_deferred("verify")

func verify():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.start()
	var first = game.enemies[0].node
	var body = first.get_node("Body")
	check(body.position.y < -2.7, "The opening wave starts underground")
	if failed:
		quit(1)
		return

	var origin = first.position
	game.hero.position = origin + Vector3.RIGHT * 0.8
	for frame in 20:
		game.step(1.0/60, Vector2.ZERO, false, true)
	check(first.position == origin and body.position.y > -2.7 and body.position.y < -0.5,
		"The model rises in place through the pavement")
	check(game.health == 100 and game.effects.has_node("Breach"), "Rubble warns Granny before contact")
	check(game.aim.is_equal_approx(game.NEAR), "Auto-aim skips buried targets")
	var height = body.position.y
	game.mode = "pause"
	game.step(0.5, Vector2.ZERO, false, false)
	check(body.position.y == height, "Pause freezes emergence")
	game.mode = "play"
	for frame in 34:
		game.step(1.0/60, Vector2.ZERO, false, true)
	check(body.position.y >= 0 and first.position != origin and game.health < 100,
		"Surfaced zombies resume the normal chase and attack")
	game.start()
	check(not game.effects.has_node("Breach"), "Restart clears old rubble")
	for kind in [2,3]:
		game.spawn(Vector3(2*kind,0,4.2),kind)
		var actor = game.enemies.back().node
		check(actor.get_node("Body").position.y < -2.7, "Later variants also start buried")
		for frame in 51:
			game.step(1.0/60, Vector2.ZERO, false, false)
		check(actor.get_node("Body").position.y >= 0, "Variant surfaces on the sidewalk")
	print("Underground entrances: ", "failed" if failed else "passed")
	quit(1 if failed else 0)
