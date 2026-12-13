extends SceneTree

func _initialize():
	call_deferred("run")

func press(code, physical = code):
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = physical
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
	# On French AZERTY, M is at the US semicolon position.
	press(KEY_M, KEY_SEMICOLON)
	var ok = game.muted
	press(KEY_COMMA, KEY_M)
	ok = ok and game.muted
	press(KEY_M, KEY_SEMICOLON)
	ok = ok and not game.muted
	if not ok:
		push_error("Default mute must follow the key labeled M")
	var path = "user://test-mute-%d.cfg" % OS.get_process_id()
	game.settings.load_file(path)
	press(KEY_ESCAPE)
	for key in [KEY_F1,KEY_TAB,KEY_TAB,KEY_UP,KEY_ENTER]:
		press(key)
	press(KEY_COMMA, KEY_M)
	press(KEY_ESCAPE)
	game.settings.reset()
	game.settings.load_file(path)
	press(KEY_ESCAPE)
	press(KEY_COMMA, KEY_M)
	ok = ok and game.muted
	press(KEY_M, KEY_SEMICOLON)
	ok = ok and game.muted
	press(KEY_COMMA, KEY_M)
	ok = ok and not game.muted
	if not ok:
		push_error("Explicit AZERTY comma must survive a settings reload")
	game.settings.bindings.reset()
	game.settings.save()
	game.settings.load_file(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	game.settings.save_path = ""
	press(KEY_M, KEY_SEMICOLON)
	ok = ok and game.muted
	press(KEY_M, KEY_SEMICOLON)
	press(KEY_ESCAPE)
	# Rebind Pause to M from the paused settings screen.
	for key in [KEY_F1,KEY_TAB,KEY_TAB,KEY_UP,KEY_UP,KEY_ENTER,KEY_M,KEY_ESCAPE]:
		press(key)
	ok = ok and game.mode == "pause" and not game.muted and game.settings.bindings.keys.pause == KEY_M
	press(KEY_ESCAPE)
	press(KEY_M)
	ok = ok and game.mode == "pause" and not game.muted
	press(KEY_M)
	print("Paused M: mode=",game.mode,", muted=",game.muted)
	ok = ok and game.mode == "pause" and game.muted
	game.free()
	quit(0 if ok else 1)
