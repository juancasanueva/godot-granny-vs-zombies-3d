extends SceneTree

var failed := false

func _initialize():
	run.call_deferred()

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func key(game,code):
	var event = InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_input(event)

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.career.save_path = ""
	game.endless.save_path = ""
	game.mix.setup(game)
	game.settings.audio.setup(game)
	game.armory.choose(7)
	game.start()
	game.clear_round()
	game.delay = 30.0
	var saw = game.sounds.get("buzz")
	check(saw != null,"The chainsaw has its own engine loop")
	if saw:
		check(saw.stream.loop and saw.stream.get_length()>1.0 and saw.max_polyphony==1,
			"Use a sustained engine rather than overlapping beeps")
		check(saw.bus == game.settings.audio.buses.effects and not saw.playing,
			"The motor starts silent on the effects bus")
		game.step(0.016,Vector2.ZERO,true,false)
		var start = saw.pitch_scale
		check(saw.playing,"The first sweep starts the motor")
		for i in 20:
			game.step(0.016,Vector2.ZERO,true,false)
		var rev = saw.pitch_scale
		check(saw.playing and rev > start*1.5,"Holding through multiple sweeps keeps the engine revved")
		key(game,KEY_ESCAPE)
		check(saw.stream_paused and game.mix.music.stream_paused,"Pausing suspends the motor and music")
		key(game,KEY_ESCAPE)
		game.step(0.08,Vector2.ZERO,false,false)
		check(saw.playing and saw.pitch_scale < rev,"Releasing the button winds the motor down")
		game.step(0.35,Vector2.ZERO,false,false)
		check(not saw.playing,"No looping motor after release")
		game.step(0.016,Vector2.ZERO,true,false)
		game.step(0.05,Vector2.ZERO,false,false)
		check(saw.playing and saw.pitch_scale>start,"Even a quick tap gets an audible rev")
		game.clear_round()
		check(not saw.playing,"A restart silences the motor")
		key(game,KEY_ESCAPE)
		key(game,KEY_M)
		key(game,KEY_ESCAPE)
		game.step(0.3,Vector2.ZERO,true,false)
		check(not saw.playing and game.mix.music.stream_paused,"Mute persists through resume")
		key(game,KEY_M)
		game.step(0.3,Vector2.ZERO,true,false)
		check(saw.playing and not game.mix.music.stream_paused,"Unmuting restores the mix")
		game.health = 0
		game.step(0.016,Vector2.ZERO,true,false)
		check(not saw.playing,"The motor stops when Granny falls")
	for player in game.find_children("*","AudioStreamPlayer",false,false):
		player.stop()
	await create_timer(0.25).timeout
	game.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	print("Chainsaw audio: ", "FAILED" if failed else "OK")
	quit(int(failed))
