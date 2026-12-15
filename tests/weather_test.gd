extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func key(game, code):
	var event = InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_input(event)

func check_porches(block, powered):
	var cottages = block.street.find_children("Cottage*", "MeshInstance3D", false, false)
	var wired = 0
	for fixture in block.streetlights:
		if not cottages.has(fixture.mesh):
			continue
		wired += 1
		check(fixture.light.visible == powered, "Doorway light follows the grid")
	for house in cottages:
		for i in house.mesh.get_surface_count():
			var glowing = house.get_active_material(i).emission_enabled
			match house.mesh.surface_get_material(i).resource_name:
				"Lantern": check(glowing == powered, "Porch glass follows the grid")
				"Window": check(glowing, "Indoor lights stay on")
	check(wired == cottages.size(), "Every cottage has a wired porch light")

func check_power(game, powered):
	var models = {}
	for fixture in game.district.streetlights:
		var mesh = fixture.mesh
		if not mesh.name.begins_with("Cottage"):
			models[mesh.mesh] = true
		check(fixture.light.visible == powered, "Street light switches with the grid")
		check(mesh.visible and mesh.get_active_material(fixture.surface).emission_enabled == powered,
			"Bulbs switch off without hiding posts")
	if game.district.station:
		for kind in ["ClockHall","TicketBooth","WaitingRoom","VendingMachine"]:
			check(models.erase(game.district.station.models[kind]),kind+" is wired to station power")
	if game.district.beach:
		for kind in ["Hotel","TidePost"]:
			check(models.erase(game.district.models[kind]),kind+" is wired to beach power")
	if game.district.mall:
		var mall = game.district.mall
		check(game.district.streetlights.is_empty(),"No streetlights inside the mall")
		check(mall.powered == powered and mall.signs.any(func(s): return s.bulb.visible) == powered,
			"Mall neon follows the power grid")
	else:
		check(models.size() == 2, "Both lanterns and overhead fixtures are wired")
	check_porches(game.district, powered)
	for light in game.follow.get_children():
		check(light.visible, "Granny's light stays on")

func check_title_storm(game, lamp):
	var storm = game.weather
	var lightning_at = -1
	var thunder_at = -1
	var blackout_at = -1
	var restored_at = -1
	for tick in 160:
		game._physics_process(0.1)
		if storm.lightning.visible and lightning_at < 0:
			lightning_at = tick
		if storm.thunder.playing and thunder_at < 0:
			thunder_at = tick
		if not lamp.get_active_material(1).emission_enabled:
			if blackout_at < 0:
				blackout_at = tick
				check_porches(game.neighborhood, false)
				for fixture in game.neighborhood.streetlights:
					check(not fixture.light.visible, "All title streetlights lose power")
				for light in game.follow.get_children():
					check(light.visible, "Granny stays lit on the title screen")
		elif blackout_at >= 0:
			restored_at = tick
			break
	check(lightning_at > 0 and thunder_at > lightning_at, "Title lightning precedes thunder")
	check(blackout_at > lightning_at and restored_at > blackout_at, "Title lamps go dark and recover")
	check_porches(game.neighborhood, true)
	for fixture in game.neighborhood.streetlights:
		check(fixture.light.visible, "Title streetlights come back on")
	check(game.mode == "title", "Weather doesn't start the game")

	game.title()
	storm.set_flashes(false)
	key(game,KEY_M)
	for tick in 60:
		game._physics_process(0.1)
		check(not storm.lightning.visible and not storm.thunder.playing and not storm.rain_sound.playing,
			"Title respects flash and audio settings")
	check(storm.power_cut and not lamp.get_active_material(1).emission_enabled, "Muted title still loses power")
	key(game,KEY_ENTER)
	check(game.mode == "depot" and not storm.power_cut and lamp.get_active_material(1).emission_enabled,
		"Leaving the title during a blackout restores the neighborhood")
	check(storm.intensity == 0.0 and storm.thunder_in == 0.0, "No storm carries into the depot")
	key(game,KEY_M)
	storm.set_flashes(true)
	game.title()

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	if not "weather" in game:
		push_error("No dynamic weather during play")
		quit(1)
		return
	var storm = game.weather
	storm.rng.seed = 123
	storm.setup_audio(game)
	var moon = game.find_children("*","DirectionalLight3D",false,false)[0]
	var normal = moon.light_energy
	var lightning = game.get_node_or_null("Lightning")
	if not lightning is DirectionalLight3D or not lightning.shadow_enabled:
		push_error("A separate lightning source must cast directional shadows")
		quit(1)
		return
	check(not lightning.visible, "Title starts between lightning strikes")
	var drops = game.hud.rain_count()
	var title_lamp = game.get_node("Neighborhood/Lantern")
	check(drops == 250 and not storm.thunder.playing, "Title opens with ordinary rain")
	check_title_storm(game,title_lamp)
	for district in game.District.LEVELS.size():
		game.level = district
		game.endless.active = district == 1
		game.start()
		game.clear_round()
		game.delay = 120.0
		check_power(game,true)
		var strike = -1
		var thunder = -1
		var cut = -1
		var restored = -1
		var return_to_normal = -1
		var peak = 0
		var directions := []
		for i in 420:
			game.step(0.1,Vector2.ZERO,false,false)
			if storm.flash > 0.0:
				check(lightning.visible and lightning.light_energy > storm.flash, "Strike casts strong light")
				var ray = lightning.global_basis.z
				check(ray.dot(moon.global_basis.z) < 0.75, "Shadows fall away from the moon's bearing")
				if not directions.has(ray):
					directions.append(ray)
			else:
				check(not lightning.visible, "Shadow pass ends with the pulse")
			if i%20 == 0:
				await process_frame
			peak = maxi(peak,game.hud.rain_count())
			if strike == -1 and moon.light_energy > normal+0.15:
				strike = i
			if thunder == -1 and storm.thunder.playing:
				thunder = i
			if cut == -1 and storm.power_cut:
				cut = i
				check_power(game,false)
				check(title_lamp.get_active_material(1).emission_enabled,"Title mesh keeps its own glow")
				key(game,KEY_ESCAPE)
				await process_frame
				var frozen = moon.light_energy
				var bolt_energy = lightning.light_energy
				game.step(25.0,Vector2.ZERO,false,false)
				check(lightning.light_energy == bolt_energy and bolt_energy > 0, "Pause freezes the strike")
				check(moon.light_energy == frozen and storm.rain_sound.stream_paused,"Pause freezes weather")
				check_power(game,false)
				key(game,KEY_ESCAPE)
				await process_frame
			if cut >= 0 and restored < 0 and not storm.power_cut:
				restored = i
				check_power(game,true)
			if restored >= 0 and game.hud.rain_count() == drops and storm.intensity == 0.0:
				return_to_normal = i
				break
		check(peak >= drops*2 and return_to_normal > restored, "Downpour builds then subsides")
		check(directions.size() == 2, "Two stable strike directions per storm")
		check(strike > 0 and thunder > strike and thunder-strike < 25,"Lightning precedes audible thunder")
		check(cut >= strike and restored > cut+20,"Temporary outage follows lightning")
		check(is_equal_approx(moon.light_energy,normal),"Normal lighting returns")
		key(game,KEY_M)
		await process_frame
		check(not storm.thunder.playing and not storm.rain_sound.playing,"Mute stops weather audio")
		for i in 400:
			game.step(0.1,Vector2.ZERO,false,false)
			if i%20 == 0:
				await process_frame
			if storm.power_cut:
				break
		check_power(game,false)
		check(not storm.thunder.playing and not storm.rain_sound.playing,"Muted storms stay silent")
		game.finish("lost")
		check(not lightning.visible, "Finishing mid-strike restores normal shadows")
		check_power(game,true)
		check(game.hud.rain_count() == drops and is_equal_approx(moon.light_energy,normal),"Results reset storm")
		key(game,KEY_M)
		await process_frame
		game.title()
	# After a run, the hidden district must not receive the title's outages.
	var cuts = 0
	var cooled_down = false
	for tick in 500:
		var was_dark = storm.power_cut
		game._physics_process(0.1)
		if cuts == 1 and storm.elapsed < 0 and not storm.lightning.visible:
			cooled_down = true
		if storm.power_cut and not was_dark:
			cuts += 1
			check_power(game,true)
			if cuts == 2:
				break
	check(cuts == 2 and cooled_down, "Title storms repeat after a calm interval")
	key(game,KEY_E)
	check(game.mode == "depot" and game.endless.active and not storm.power_cut and not lightning.visible
		and not storm.thunder.playing and storm.thunder_in == 0.0, "Endless entry cancels the next rumble")
	check(storm.thunder.stream.get_length() > 2.0,"Thunder includes a rolling tail")
	game.queue_free()
	await process_frame
	await create_timer(0.15).timeout
	print("Dynamic weather: ", "FAILED" if failed else "OK")
	quit(1 if failed else 0)
