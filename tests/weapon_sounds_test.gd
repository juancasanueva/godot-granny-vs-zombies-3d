extends SceneTree

var game
var failed := false

func _initialize():
	run.call_deferred()

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func samples(clip):
	var values := []
	for i in clip.data.size()/2:
		values.append(clip.data.decode_s16(i*2)/32768.0)
	return values

func run():
	var script = load("res://weapon_sounds.gd")
	if not script:
		check(false,"Missing weapon sounds")
		quit(1)
		return
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.career.save_path = ""
	game.endless.save_path = ""
	script.setup(game)
	game.settings.audio.setup(game)
	clips(script)
	firing(script)
	for player in game.find_children("*","AudioStreamPlayer",false,false):
		player.stop()
	game.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	print("Weapon sounds: ", "FAILED" if failed else "OK")
	quit(int(failed))

func clips(script):
	var seen := {}
	for id in game.armory.GEAR:
		var item = game.armory.GEAR[id]
		if item.has("reach"):
			check(not game.sounds.has(script.cue(id)),"The chainsaw keeps its motor")
			continue
		var player = game.sounds.get(script.cue(id))
		check(player != null,"%s has a sound" % item.title)
		if not player:
			continue
		check(player.bus == game.settings.audio.buses.effects,"%s follows the Effects slider" % item.title)
		check(player.stream is AudioStreamRandomizer and player.stream.random_pitch > 1.02
			and player.stream.random_pitch < 1.15,"%s varies its pitch a little" % item.title)
		var clip = player.stream.get_stream(0)
		check(not seen.has(clip.data),"%s sounds like no other weapon" % item.title)
		seen[clip.data] = true
		var wave = samples(clip)
		var peak = maxf(wave.max(),-wave.min())
		check(peak > 0.15 and peak < 0.6,"%s is audible without clipping" % item.title)
		check(absf(wave[0]) < 0.02 and absf(wave[-1]) < 0.02,"%s starts and ends without a click" % item.title)
		check(clip.get_length() < 0.6,"%s stays short" % item.title)
	check(seen.size() == 8,"Eight guns, eight sounds")
	var blitz = game.sounds[script.cue(4)].stream.get_stream(0).get_length()
	check(blitz < game.armory.GEAR[4].interval,"Rapid fire doesn't pile up on itself")

func firing(script):
	for id in game.armory.GEAR:
		game.armory.owned = [id]
		game.armory.slots = [id]
		game.armory.active = 0
		game.start()
		game.clear_round()
		game.delay = 60.0
		for player in game.sounds.values():
			player.stop()
		game.step(1.0/60,Vector2.ZERO,true,false)
		for other in game.armory.GEAR:
			if game.sounds.has(script.cue(other)):
				check(game.sounds[script.cue(other)].playing == (id == other),"Only gear %d is heard, not %d" % [id,other])
	game.muted = true
	for player in game.sounds.values():
		player.stop()
	game.cooldown = 0
	game.armory.owned = [1]
	game.armory.slots = [1]
	game.step(1.0/60,Vector2.ZERO,true,false)
	check(not game.sounds[script.cue(1)].playing,"Mute silences the guns")
	game.muted = false
