extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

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
	game.endless.save_path = ""
	if not "mix" in game:
		push_error("Missing interactive game audio")
		quit(1)
		return
	var mix = game.mix
	mix.setup(game)
	mix.update(game,0.2)
	check(mix.music.playing and mix.night.playing and not mix.rotor.playing,"Title has music and night ambience")
	var length = mix.layers[0].stream.get_length()
	for layer in mix.layers:
		check(layer.playing and layer.stream.loop and length > 25 and absf(length-layer.stream.get_length()) < 0.001,"Synchronized seamless score")
	check(mix.layers[1].volume_db < -40 and mix.layers[2].volume_db < -40,"Title leaves fight layers out")
	check(not mix.monster.playing, "The title opens quietly")
	for i in 25:
		game._physics_process(0.1)
	var first_moan = mix.monster.stream
	check(mix.monster.playing and first_moan in [mix.VOICES[0],mix.VOICES[1],mix.VOICES[2]],
		"A zombie in the title scene moans")
	mix.monster.stop()
	for i in 30:
		game._physics_process(0.1)
	check(not mix.monster.playing, "Menu moans leave breathing room")
	key(game,KEY_M)
	for i in 100:
		game._physics_process(0.1)
	check(not mix.monster.playing, "Mute silences the title zombies")
	key(game,KEY_M)
	game._physics_process(0.1)
	check(mix.monster.playing and mix.monster.stream != first_moan, "A different zombie calls next")
	key(game,KEY_ENTER)
	check(not mix.monster.playing, "Menu moans stop on depot entry")
	game.step(0.1,Vector2.ZERO,false,false)
	check(mix.rotor.playing and mix.rotor.stream.loop,"Depot helicopter")
	key(game,KEY_E)
	game.step(0.1,Vector2.ZERO,false,false)
	check(mix.rotor.playing,"Depot ambience continues during shopping")
	game.start()
	game.step(0.02,Vector2.ZERO,false,false)
	check(not mix.rotor.playing and mix.line.playing and not mix.caption.is_empty(),"Granny has a voiced intro")
	var first = mix.caption
	mix.say("kill")
	check(first == mix.caption,"No overlapping quips")
	var voices = {}
	for kind in range(1,mix.VOICES.size()+1):
		var voice = mix.VOICES[kind-1]
		check(voice.resource_path == "res://audio/undead/%d.ogg" % kind,"Match the call to enemy %d" % kind)
		check(voice.get_length() > 0.2 and not voice.loop,"One-shot undead voice")
		voices[voice.resource_path] = true
	check(voices.size() == game.art.CAST.size()-1,"Every type has its own voice")
	for i in 10:
		game.step(0.1,Vector2.ZERO,false,false)
	check(mix.monster.playing,"Emerging enemies vocalize")
	check(mix.layers[1].volume_db > -30,"Combat rises with the horde")
	for kind in range(21,26):
		var path = "res://audio/undead/%d.ogg" % kind
		check(voices.has(path),"Missing undead call %d" % kind)
		if voices.has(path):
			mix.groan_delay = 0.0
			mix.growl(kind,4.0,false)
			check(mix.monster.playing and mix.monster.stream.resource_path == path,"Play undead call %d" % kind)
	game.clear_round()
	game.add_enemy(Vector3(4,0,2),game.BIG_JOE)
	for i in 15:
		game.step(0.1,Vector2.ZERO,false,false)
	check(mix.monster.stream == mix.VOICES[game.BIG_JOE-1],"Boss arrival takes priority")
	check(mix.caption == "Past your bedtime!" and mix.line.playing,"Boss quip and caption match")
	check(mix.layers[2].volume_db > -30,"Boss adds an extra layer")
	key(game,KEY_ESCAPE)
	check(mix.music.stream_paused and mix.monster.stream_paused,"Pause holds audio")
	await process_frame
	key(game,KEY_ESCAPE)
	check(not mix.music.stream_paused,"Resume keeps the musical position")
	game.clear_round()
	game.delay = 60.0
	for i in 50:
		game.step(0.1,Vector2.ZERO,false,false)
	check(mix.layers[1].volume_db < -40 and mix.layers[2].volume_db < -40,"Music settles between fights")
	key(game,KEY_M)
	check(mix.music.stream_paused and mix.night.stream_paused and not mix.line.playing,"M mutes the complete mix")
	game.add_enemy(Vector3(3,0,2),game.UNDERTAKER)
	game.step(0.1,Vector2.ZERO,false,false)
	check(not mix.monster.playing,"Mute blocks new groans")
	await process_frame
	key(game,KEY_M)
	game.step(0.1,Vector2.ZERO,false,false)
	check(not mix.music.stream_paused and mix.night.playing,"Unmute restores scene audio")
	game.finish("lost")
	game.title()
	mix.update(game,0.1)
	check(mix.caption.is_empty() and not mix.monster.playing,"No stale dialogue on title")
	game.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	print("Interactive audio: ", "FAILED" if failed else "OK")
	quit(1 if failed else 0)
