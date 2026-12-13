extends SceneTree

func _initialize():
	call_deferred("run")

func press(code):
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	for down in [true,false]:
		event.pressed = down
		root.push_input(event,true)

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.endless.save_path = ""
	await process_frame
	game.start()
	press(KEY_ESCAPE)
	# Rebind Pause to M from the paused settings screen.
	for key in [KEY_F1,KEY_TAB,KEY_TAB,KEY_UP,KEY_UP,KEY_ENTER,KEY_M,KEY_ESCAPE]:
		press(key)
	var ok = game.mode == "pause" and not game.muted and game.settings.bindings.keys.pause == KEY_M
	press(KEY_ESCAPE)
	press(KEY_M)
	ok = ok and game.mode == "pause" and not game.muted
	press(KEY_M)
	print("Paused M: mode=",game.mode,", muted=",game.muted)
	ok = ok and game.mode == "pause" and game.muted
	game.free()
	quit(0 if ok else 1)
