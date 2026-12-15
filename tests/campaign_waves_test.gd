extends SceneTree

var failed := false

func _initialize():
	run.call_deferred()

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.endless.save_path = ""
	game.career.save_path = ""
	var totals = [5, 6, 7, 8, 9, 10, 11, 12]
	for level in totals.size():
		game.level = level
		game.start()
		var total = totals[level]
		var name = game.District.LEVELS[level].title
		check(game.WAVES.size() == total, "%s needs %d waves" % [name,total])
		if game.WAVES.size() != total:
			continue
		for number in range(1,total+1):
			check(game.mode == "play" and game.wave == number, "%s reaches wave %d" % [name,number])
			var finale = number == total
			while game.remaining > int(finale):
				var before = game.remaining
				game.approach()
				check(game.delay > 0, "Spawn delay stays positive on %s wave %d" % [name,number])
				if game.remaining >= before:
					check(false, "Campaign stalled before the finale")
					break
			if number > 4 and not finale:
				check(game.enemies.any(func(e): return e.kind == game.MEDIC), "Keep specialists in the extra waves")
			for enemy in game.enemies:
				check(enemy.kind not in game.BOSSES, "No early boss in %s" % name)
			game.clear_round()
			if finale:
				game.approach()
				check(game.enemies.size() == 1 and game.enemies[0].kind == game.BOSSES[level],
					"%s ends with its own boss" % name)
				game.clear_round()
			game.step(1./60,Vector2.ZERO,false,false)
			await process_frame
		check(game.mode == "won" and game.wave == total, "%s ends on wave %d" % [name,total])
		if level == 0 or level == totals.size()-1:
			var click := InputEventMouseButton.new()
			click.button_index = MOUSE_BUTTON_LEFT
			click.position = game.hud.back_to_title_button().get_center()
			game._unhandled_input(click)
			check(game.mode == "won","Mouse release keeps the victory screen open")
			click.pressed = true
			game._unhandled_input(click)
			check(game.mode == "title","Back to Title leaves the victory screen for %s" % name)
		elif level in [1,2]:
			var key := InputEventKey.new()
			key.pressed = true
			key.keycode = KEY_ESCAPE if level == 1 else KEY_ENTER
			game._unhandled_input(key)
			check(game.mode == ("title" if level == 1 else "depot"),"Victory shortcuts still work for %s" % name)
	game.queue_free()
	await process_frame
	print("Campaign waves: ", "FAILED" if failed else "OK")
	quit(int(failed))
