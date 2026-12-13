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
	for cue in ["station_warning","train_horn","train_pass"]:
		if not mix.has_method(cue):
			push_error("Missing station cue: " + cue)
			quit(1)
			return
		mix.call(cue) # In headless gameplay the players haven't been created.
	check(not mix.station_caption().is_empty(),"Headless warnings have subtitles")
	mix.setup(game)
	var levels = game.settings.audio
	levels.setup(game)
	check(mix.pa.bus == levels.buses.voices,"Station announcements use the voice slider")
	check(mix.horn.bus == levels.buses.ambience and mix.rails.bus == levels.buses.ambience,
		"Train sounds use the ambience slider")
	mix.station_warning()
	var first = mix.pa.stream
	check(mix.pa.playing and not mix.station_caption().is_empty(),"A voiced warning with a caption")
	mix.station_warning()
	check(mix.pa.stream != first,"Consecutive announcements vary")
	mix.train_horn()
	mix.train_pass()
	mix.growl(20,30.0,true)
	check(mix.monster.stream.resource_path == "res://audio/undead/20.ogg","Conductor voice")
	var players = [mix.pa,mix.horn,mix.rails,mix.monster]
	for player in players:
		check(player.playing and not player.stream.loop and player.stream.get_length() > 0.5,
			"Overlapping station cues play once")
	mix.pause(true)
	game.mode = "pause"
	mix.update(game,2.1)
	check(not mix.station_caption().is_empty(),"Pause holds the announcement caption")
	for player in players:
		check(player.stream_paused,"Pause holds station cues")
	mix.pause(false)
	game.mode = "title"
	for player in players:
		check(not player.stream_paused,"Resume restores station cues")
	mix.mute(true,false)
	mix.station_warning()
	mix.train_horn()
	mix.train_pass()
	check(not mix.station_caption().is_empty(),"Muted warnings have subtitles")
	mix.update(game,2.1)
	check(mix.station_caption().is_empty(),"Subtitles expire")
	mix.mute(false,false)
	for player in players:
		check(not player.playing,"Mute stops cues and suppresses new ones")
	mix.station_warning()
	mix.train_horn()
	mix.train_pass()
	game.title()
	for player in players:
		check(not player.playing,"Returning to title clears station cues")
	check(mix.station_caption().is_empty(),"No stale announcement on title")
	# Audio cleanup runs on real time, not the headless simulation clock.
	var freed_at := Time.get_ticks_msec()
	game.queue_free()
	await process_frame
	while Time.get_ticks_msec() - freed_at < 200:
		await process_frame
	print("Station audio: ", "FAILED" if failed else "OK")
	quit(1 if failed else 0)
