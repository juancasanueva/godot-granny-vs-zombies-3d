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
	game.set_physics_process(false)
	var mix = game.mix
	if not mix.music:
		mix.setup(game)
	game.level = 4
	game.mode = "depot"
	mix.update(game,0.1)
	check(mix.music.stream == mix.SCORE[0],"Selecting the Carnival does not change depot music")
	game.mode = "play"
	mix.update(game,0.1)
	var layers = ["carnival","carnival_chase","carnival_boss"]
	var duration = mix.music.stream.get_length()
	for i in layers.size():
		var player = mix.layers[i]
		check(player.stream.resource_path == "res://audio/music/%s.ogg" % layers[i],"Carnival part: "+layers[i])
		check(player.playing and player.stream.loop and duration > 25 and absf(duration-player.stream.get_length()) < 0.001,"Synchronized Carnival loops")
	check(mix.layers[1].volume_db < -40 and mix.layers[2].volume_db < -40,"Quiet fairground between fights")
	game.add_enemy(Vector3(4,0,2),game.BIG_JOE)
	mix.update(game,1.0)
	check(mix.layers[1].volume_db > -30 and mix.layers[2].volume_db > -30,"Bosses bring in both Carnival fight layers")
	var full_volume = mix.music.volume_linear
	mix.say("boss")
	mix.update(game,0.1)
	check(mix.music.volume_linear < full_volume*0.5,"Granny ducks the Carnival score")
	check(mix.VOICES.size() >= 19,"Ringmaster has a call")
	if mix.VOICES.size() >= 19:
		mix.growl(19,20.0,true)
		var voice = mix.monster.stream
		check(mix.monster.playing and voice.resource_path == "res://audio/undead/19.ogg" and not voice.loop and voice.get_length() > 0.2,"Ringmaster laugh plays once")
	game.mode = "pause"
	mix.pause(true)
	mix.update(game,0.1)
	for player in mix.layers:
		check(player.stream_paused and player.stream.resource_path.contains("carnival"),"Pause holds the current score")
	game.title()
	mix.update(game,0.1)
	for i in mix.layers.size():
		check(mix.layers[i].stream == mix.SCORE[i] and mix.layers[i].playing,"Returning to title restores the original score")
	mix.mute(true,false)
	game.mode = "play"
	game.endless.active = true
	mix.update(game,0.1)
	for player in mix.layers:
		check(player.stream_paused and player.stream.resource_path.contains("carnival"),"Muted Endless switches scores without unmuting")
	mix.mute(false,false)
	game.level = 3
	mix.update(game,0.1)
	for i in mix.layers.size():
		check(mix.layers[i].stream == mix.SCORE[i] and not mix.layers[i].stream_paused,"Downtown keeps its original score")
	game.title()
	# Audio cleanup runs on real time, not the headless simulation clock.
	var freed_at := Time.get_ticks_msec()
	game.queue_free()
	await process_frame
	while Time.get_ticks_msec() - freed_at < 200:
		await process_frame
	print("Carnival audio: ", "FAILED" if failed else "OK")
	quit(1 if failed else 0)
