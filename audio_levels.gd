extends RefCounted

# These buses multiply the existing fades and ducking, without changing
# player volumes or touching the engine's shared Master bus.
var buses := {}

func setup(game):
	if buses.is_empty():
		# Godot sends audio from right to left, so create the master first.
		for key in ["master","music","effects","voices","ambience"]:
			var index := AudioServer.bus_count
			AudioServer.add_bus()
			AudioServer.set_bus_name(index,"Granny " + key)
			buses[key] = AudioServer.get_bus_name(index)
			if key != "master":
				AudioServer.set_bus_send(index,buses.master)
		game.tree_exiting.connect(_release,CONNECT_ONE_SHOT)
	var mix = game.mix
	_route(mix.layers,buses.music)
	_route(game.sounds.values(),buses.effects)
	_route([mix.line,mix.monster,mix.pa],buses.voices)
	_route([mix.night,mix.rotor,mix.horn,mix.rails,game.weather.thunder,game.weather.rain_sound],buses.ambience)

func _route(players, bus):
	for player in players:
		if player:
			player.bus = bus

func apply(values: Dictionary):
	for key in buses:
		var index := AudioServer.get_bus_index(buses[key])
		var level := clampi(values.get(key,100),0,100)
		if level > 0:
			AudioServer.set_bus_volume_linear(index,level/100.0)
		AudioServer.set_bus_mute(index,level == 0)

func _release():
	for bus in buses.values():
		AudioServer.remove_bus(AudioServer.get_bus_index(bus))
	buses.clear()
