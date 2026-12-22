extends SceneTree

var game
var failed := false

func _initialize():
	run.call_deferred()

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func roster(wave):
	game.clear_round()
	game.wave = wave
	game.remaining = game.wave_size()
	while game.remaining > 0:
		game.approach()
	return game.enemies.map(func(e): return e.kind)

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.endless.save_path = ""
	game.career.save_path = ""
	campaign()
	advance()
	blackout()
	repair()
	endless()
	game.queue_free()
	await process_frame
	print("Wave themes: ", "FAILED" if failed else "OK")
	quit(int(failed))

func campaign():
	for level in game.WAVE_SETS.size():
		game.level = level
		game.start()
		var where = game.District.LEVELS[level].title
		var finale = game.WAVES.size()
		var titles := []
		var endings := {}
		for wave in range(1,finale+1):
			game.wave = wave
			var theme = game.theme()
			check(theme.is_empty() == (wave < 5 or wave == finale),"Only the middle waves are themed: %s %d" % [where,wave])
			if wave < 4 or wave == finale:
				continue
			var kinds = roster(wave)
			check(kinds.size() == game.wave_size(),"%s wave %d keeps its size" % [where,wave])
			endings[str(kinds.slice(-19))] = wave
			if theme.is_empty():
				continue
			titles.append(theme.title)
			for kind in theme.stars:
				# Every star shows up often enough for the name to make sense.
				check(kinds.count(kind) >= 3,"%s needs more of kind %d in %s" % [theme.title,kind,where])
			check(kinds.has(game.MEDIC) and kinds.has(3),"%s keeps a Medic and its Brutes" % theme.title)
			check(kinds.count(1)+kinds.count(2) >= kinds.size()*0.35,"%s still has an ordinary crowd" % theme.title)
		check(endings.size() == finale-4,"No repeated wave ending in %s" % where)
		for title in titles:
			check(titles.count(title) == 1,"%s appears once in %s" % [title,where])

func advance():
	game.level = 1
	game.start()
	game.clear_round()
	game.wave = 4
	game.remaining = 0
	game.step(1.0/60,Vector2.ZERO,false,false)
	check(game.wave == 5 and game.theme().title == "DOG PACK","Motor Row's fifth wave is the Dog Pack")
	check(not game.weather.power_cut,"An ordinary theme leaves the lights on")

func dark_wave():
	for level in game.WAVE_SETS.size():
		game.level = level
		for wave in range(5,game.WAVE_SETS[level].size()):
			game.WAVES = game.WAVE_SETS[level]
			game.wave = wave
			if game.theme().get("dark",false):
				return Vector2i(level,wave)
	return Vector2i(-1,-1)

func enter(wave):
	# clear_round() would also drop the mission and reset the storm.
	for enemy in game.enemies:
		enemy.node.free()
	game.enemies.clear()
	game.wave = wave-1
	game.remaining = 0
	game.step(1.0/60,Vector2.ZERO,false,false)
	game.delay = 500.0
	game.remaining = maxi(1,game.remaining)
	for i in 5:
		game.step(1.0/60,Vector2.ZERO,false,false)

func blackout():
	var at = dark_wave()
	check(at.x >= 0,"The campaign has a blackout wave")
	if at.x < 0:
		return
	game.level = at.x
	game.mission.choice = game.mission.OFF
	game.start()
	enter(at.y)
	check(game.wave == at.y and game.weather.power_cut and not game.district.streetlights[0].light.visible,"The blackout wave cuts the power")
	# Outlast a complete storm: its own recovery must not turn the lights back on.
	for i in 600:
		game.weather.step(0.1,game.district,true)
		if not game.weather.power_cut:
			check(false,"The blackout lasts for the whole wave")
			break
	enter(at.y+1)
	check(not game.weather.power_cut and game.district.streetlights[0].light.visible,"Power returns with the next wave")
	enter(at.y)
	game.start()
	game.step(1.0/60,Vector2.ZERO,false,false)
	check(not game.weather.power_cut,"A restart clears the blackout")

func repair():
	var at = dark_wave()
	if at.x < 0:
		return
	game.level = at.x
	game.mission.choice = game.mission.POWER
	game.start()
	enter(at.y)
	var m = game.mission
	game.hero.position = m.points[0]
	for i in 100:
		game.step(1.0/60,Vector2.ZERO,false,false)
		if m.index == 1:
			break
	game.step(1.0/60,Vector2.ZERO,false,false)
	check(m.index == 1 and not game.weather.power_cut,"A Lights On repair ends the blackout")
	game.mission.choice = game.mission.OFF

func endless():
	game.endless.active = true
	game.level = 7
	game.start()
	for wave in range(1,13):
		game.wave = wave
		check(game.theme().is_empty(),"Endless stays random")
	game.endless.active = false
