extends SceneTree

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
	current_scene = game
	if not game.mix.music:
		game.mix.setup(game)
		game.weather.setup_audio(game)
	game.armory.save_path = ""
	game.endless.save_path = ""
	game.endless.active = true
	game.start()
	game.score = 1234
	game.weather.thunder.play()
	await create_timer(0.08).timeout
	game.notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	check(game.mode == "pause" and game.mix.music.stream_paused,"Closing a paused run with live playback")
	root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	check(game.endless.best_score(game.level) == 1234,"Save the current score before closing")
	check(not auto_accept_quit and not game.is_physics_processing(),"Wait for audio shutdown without advancing gameplay")
	for player in game.find_children("*","AudioStreamPlayer",false,false):
		check(not player.has_stream_playback(),"Stop all streams including paused music and thunder")
	if failed:
		quit(1)
		return
	# A second close must neither restart the game nor checkpoint it again.
	game.score = 5678
	root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	check(game.endless.best_score(game.level) == 1234,"Close is idempotent")
	if failed:
		quit(1)
		return
	print("Shutdown requested; waiting for the game to quit")
	await create_timer(2.0).timeout
	push_error("Game did not finish shutting down")
	quit(1)
