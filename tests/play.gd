extends SceneTree

var failed := false

func check(ok: bool, rule: String):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	call_deferred("play")

func key(code: Key):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func play():
	var level = load(ProjectSettings.get_setting("application/run/main_scene", "res://street.tscn"))
	if level == null:
		quit(1)
		return
	var game = level.instantiate()
	root.add_child(game)
	game.armory = preload("res://armory.gd").new()
	game.loot.rng.seed = 14
	await process_frame
	check(game.mode == "title" and game.hero is Node3D, "Open on the 3D title scene")
	key(KEY_ENTER)
	check(game.mode == "depot", "Enter visits the shop before wave one")
	if failed:
		quit(1)
		return
	game.set_physics_process(false)
	key(KEY_ENTER)
	game.step(3.1, Vector2.ZERO, false, false)
	check(game.mode == "play" and game.wave == 1, "Boarding starts wave one")
	var start = game.hero.position
	for i in 12:
		game.step(1.0 / 60, Vector2.RIGHT, false, false)
	check(game.hero.position.distance_to(start) > 0.5, "Movement changes Granny's position")
	key(KEY_ESCAPE)
	var frozen = game.hero.position
	game.step(0.5, Vector2.RIGHT, true, true)
	check(game.mode == "pause" and game.hero.position == frozen, "Pause freezes play")
	key(KEY_ESCAPE)
	for i in 2400:
		game.step(1.0 / 60, Vector2.ZERO, false, false)
		if game.mode == "lost":
			break
	check(game.mode == "lost" and game.health <= 0, "Undefended Granny loses")
	key(KEY_ENTER)
	check(game.mode == "depot", "Return to depot after defeat")
	# This route holds auto-attack for five waves without steering toward supplies.
	key(KEY_E)
	for i in 4:
		key(KEY_R)
	check(game.armory.ammo_left(1) == game.armory.capacity(1), "Stock up before the endurance run")
	key(KEY_ESCAPE)
	key(KEY_ENTER)
	game.step(3.1, Vector2.ZERO, false, false)
	check(game.mode == "play" and game.health == 100 and game.score == 0, "Restart resets the run")
	key(KEY_E)
	check(game.shots.size() == 24 and game.jam > 0, "Jam burst fires a full ring")
	key(KEY_E)
	check(game.shots.size() == 24, "Jam burst cannot repeat during cooldown")
	for i in 10800:
		var t = i / 60.0
		if game.jam == 0 and game.enemies.size() >= 4:
			key(KEY_E)
		# Strafe while backing away from the auto-aim target.
		game.step(1.0 / 60, Vector2(cos(t), 0.6), true, true)
		if game.collection_time > 0:
			key(KEY_ENTER)
		if game.mode != "play":
			break
	check(game.mode == "won" and game.wave == 5 and game.score > 0, "All five waves are winnable")
	print("Playthrough: ", game.mode, " wave ", game.wave, " score ", game.score, " HP ", game.health)
	quit(1 if failed else 0)
