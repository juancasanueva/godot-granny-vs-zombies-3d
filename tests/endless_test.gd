extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func key(view, code):
	var event = InputEventKey.new()
	event.keycode = code
	event.pressed = true
	view.push_input(event,true)

func run():
	var view = SubViewport.new()
	view.size = Vector2i(1280,720)
	root.add_child(view)
	var game = load("res://street.tscn").instantiate()
	view.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	if not "endless" in game:
		push_error("Endless mode is missing")
		quit(1)
		return
	var path = "user://test_endless_%d.cfg" % OS.get_process_id()
	var endless = game.endless
	endless.open(path)
	key(view,KEY_Z)
	key(view,KEY_E)
	check(game.mode == "title" and game.hud.book.is_open,"Zombiepedia swallows the shortcut")
	key(view,KEY_ESCAPE)
	var click = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = game.hud.endless_button().get_center()
	click.pressed = true
	view.push_input(click,true)
	check(game.mode == "depot" and endless.active,"Click opens Endless depot")
	key(view,KEY_R)
	key(view,KEY_E)
	check(game.mode == "shop" and game.level == 1,"Endless uses district and armory controls")
	key(view,KEY_ESCAPE)
	key(view,KEY_ENTER)
	game.step(3.1,Vector2.ZERO,false,false)
	check(game.mode == "play" and game.wave == 1,"Board into Endless")
	var patterns = []
	for run_seed in [419,512,419]:
		endless.rng.seed = run_seed
		var pattern = []
		for i in 20:
			pattern.append(endless.pick(game))
		patterns.append(pattern)
	check(patterns[0] != patterns[1] and patterns[0] == patterns[2],"Horde composition follows the run seed")
	var bosses = []
	var types = {}
	var last_count = 0
	var last_delay = INF
	for wave in range(1,16):
		check(game.wave == wave and game.mode == "play" and game.collection_time == 0,"No campaign ending")
		check(game.wave_size() > last_count,"Each horde grows")
		last_count = game.wave_size()
		var wave_delay = 0.0
		for batch in last_count + 2:
			if game.remaining == 0 and game.enemies.is_empty():
				break
			var before = game.remaining
			var waiting = wave%5 == 0 and before == 1 and not game.enemies.is_empty()
			game.approach()
			if waiting:
				check(game.remaining == 1,"Boss waits until stragglers are gone")
			elif before > 0:
				check(before > game.remaining and game.remaining >= 0,"Spawn budget decreases")
				if game.remaining > 0:
					wave_delay = game.delay
			for enemy in game.enemies:
				if enemy.kind in game.BOSSES:
					check(game.enemies.size() == 1 and game.remaining == 0,"Solo boss entrance")
					bosses.append([wave,enemy.kind])
				else:
					types[enemy.kind] = true
			if game.remaining != 1 or waiting or wave%5 != 0:
				for enemy in game.enemies:
					enemy.node.queue_free()
				game.enemies.clear()
		check(wave_delay > 0 and wave_delay <= last_delay,"Spawn interval accelerates safely")
		last_delay = wave_delay
		game.score += 100
		game.step(0.016,Vector2.ZERO,false,false)
		await process_frame
	check(bosses == [[5,game.BIG_JOE],[10,game.UNDERTAKER],[15,game.FOREMAN]],"Rotate bosses starting in selected district")
	check(types.size() >= 8 and game.wave == 16,"Mixed hordes continue after boss three")
	var saved = endless.get_script().new()
	saved.open(path)
	check(saved.best_wave(1) == 16 and saved.best_score(1) == 1500,"Cleared waves checkpoint both records")
	game.wave = 100
	game.remaining = game.wave_size()
	for i in 40:
		game.approach()
	check(game.enemies.size() <= 22 and game.delay > 0,"Cap live population and late spawn rate")
	game.score = 1900
	game.finish("lost")
	key(view,KEY_ENTER)
	check(game.mode == "depot" and endless.active,"Retry remains in Endless")
	game.start()
	check(game.wave == 1 and game.score == 0,"New run resets counters")
	game.score = 2100
	key(view,KEY_ESCAPE)
	key(view,KEY_Q)
	check(game.mode == "title" and not endless.active,"Leaving resets mode")
	key(view,KEY_E)
	check(game.mode == "depot" and endless.active,"Keyboard opens Endless")
	key(view,KEY_ESCAPE)
	key(view,KEY_ENTER)
	game.start()
	check(not endless.active and game.remaining == game.WAVE_SETS[1][0]-3,"Play keeps the campaign")
	game.score = 5000
	game.finish("lost")
	saved.open(path)
	check(saved.best_score(1) == 2100 and saved.best_wave(1) == 100,"Pause exit saves a higher score without lowering the wave record")
	check(saved.best_score(0) == 0 and saved.best_wave(2) == 0,"Records are district-specific")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	view.queue_free()
	await process_frame
	print("Endless mode: ", "FAILED" if failed else "OK")
	quit(1 if failed else 0)
