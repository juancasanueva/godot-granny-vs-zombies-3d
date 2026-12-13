extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func check_gain(bus, percent):
	var index := AudioServer.get_bus_index(bus)
	check(AudioServer.is_bus_mute(index) == (percent == 0),"%s mute" % bus)
	if percent > 0:
		check(is_equal_approx(AudioServer.get_bus_volume_linear(index),percent/100.0),"%s gain" % bus)

func run():
	var script = load("res://audio_levels.gd")
	if not script:
		quit(1)
		return
	var count := AudioServer.bus_count
	var master_db := AudioServer.get_bus_volume_db(0)
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var levels = script.new()
	levels.setup(game)
	# Headless skips all players, including the synthesized effects.
	game.weather.setup_audio(game)
	var mix = game.mix
	mix.setup(game)
	var effect := AudioStreamPlayer.new()
	game.add_child(effect)
	game.sounds["ready"] = effect
	var installed := AudioServer.bus_count
	levels.setup(game)
	check(AudioServer.bus_count == installed,"Rebinding players reuses the same buses")
	var groups = {
		"music": mix.layers,
		"voices": [mix.line,mix.monster],
		"ambience": [mix.night,mix.rotor,game.weather.thunder,game.weather.rain_sound],
		"effects": [effect],
	}
	var values = {"master":75,"music":20,"voices":0,"ambience":40,"effects":60}
	levels.apply(values)
	mix.update(game,0.2)
	var master = AudioServer.get_bus_send(AudioServer.get_bus_index(mix.music.bus))
	check(master != AudioServer.get_bus_name(0),"Game master is separate from system master")
	check_gain(master,75)
	for group in groups:
		for player in groups[group]:
			check_gain(player.bus,values[group])
			check(AudioServer.get_bus_send(AudioServer.get_bus_index(player.bus)) == master,"All groups use game master")
	check(is_equal_approx(mix.music.volume_linear,0.32),"Title mix still sets player gain")
	mix.mute(true,false)
	levels.apply({"master":0,"music":150})
	check_gain(master,0)
	check_gain(mix.music.bus,100)
	check_gain(mix.line.bus,100)
	check(mix.music.stream_paused,"Changing levels never overrides mute")
	mix.mute(false,false)
	check_gain(master,0)
	check(AudioServer.get_bus_volume_db(0) == master_db,"System master is unchanged")
	for player in game.find_children("*","AudioStreamPlayer",false,false):
		player.stop()
	await create_timer(0.15).timeout
	game.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	check(AudioServer.bus_count == count,"No buses leak when the scene exits")
	print("Audio levels: ", "FAILED" if failed else "OK")
	quit(1 if failed else 0)
