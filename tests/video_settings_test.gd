extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func run():
	if not ResourceLoader.exists("res://video_settings.gd"):
		push_error("Missing video settings")
		quit(1)
		return
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	var video = game.settings.video
	check_presets(game,video)
	await check_lightning(game,video)
	game.queue_free()
	await process_frame
	await create_timer(0.15).timeout
	print("Video settings: ", "FAILED" if failed else "OK")
	quit(1 if failed else 0)

func check_presets(game, video):
	var env = game.get_world_3d().environment
	var lights = [game.weather.moon,game.weather.lightning]
	var distance = game.weather.moon.directional_shadow_max_distance
	var aa = root.msaa_3d
	check(aa == Viewport.MSAA_4X and env.ssao_enabled and env.glow_enabled,
		"Default matches the original high preset")
	video.apply(0)
	check(root.msaa_3d == Viewport.MSAA_DISABLED and not env.ssao_enabled and not env.glow_enabled,
		"Low disables MSAA, ambient occlusion and glow")
	for light in lights:
		check(not light.shadow_enabled,"Low disables directional shadows")
	video.apply(1)
	check(root.msaa_3d == Viewport.MSAA_2X and not env.ssao_enabled and env.glow_enabled,
		"Medium uses 2x MSAA and glow without ambient occlusion")
	for light in lights:
		check(light.shadow_enabled and light.directional_shadow_max_distance < distance,
			"Medium limits shadow range")
	video.apply(2)
	check(root.msaa_3d == aa and env.ssao_enabled and env.glow_enabled,
		"High restores MSAA, ambient occlusion and glow")
	for light in lights:
		check(light.shadow_enabled and light.directional_shadow_max_distance == distance,
			"High restores the original shadow range")

func check_lightning(game, video):
	var storm = game.weather
	storm.rng.seed = 123
	storm.setup_audio(game)
	game.start()
	storm.elapsed = storm.strike_at-0.05
	storm.step(0.1,game.district,false)
	storm.pause(true)
	var now = storm.elapsed
	var delay = storm.thunder_in
	var energy = storm.lightning.light_energy
	check(energy > 0.0 and delay > 0.0,"First bolt precedes thunder by default")
	video.apply(2,false)
	check_dark(storm)
	video.apply(2,true)
	check(storm.lightning.light_energy == energy and storm.flash > 0.0,"Paused bolt returns immediately")
	video.apply(0,false)
	check(storm.elapsed == now and storm.thunder_in == delay,"Display changes do not advance the storm")
	storm.pause(false)
	storm.step(0.3,game.district,false)
	check_dark(storm)
	check(storm.power_cut and not game.district.streetlights[0].light.visible,"Grid still goes down")
	storm.step(storm.thunder_in+0.01,game.district,false)
	await process_frame
	check(storm.thunder.playing and storm.rain_sound.playing,"Thunder and rain still play")
	storm.elapsed = storm.duration-4.15
	storm.step(0.1,game.district,false)
	check_dark(storm)
	check(not storm.power_cut and storm.thunder_in > 0.0,"Power returns and distant thunder is scheduled")

func check_dark(storm):
	check(storm.flash == 0.0 and not storm.lightning.visible and storm.lightning.light_energy == 0.0,
		"No HUD rain flash or lightning pulse")
	check(is_equal_approx(storm.moon.light_energy,storm.moon_energy*(1.0-0.18*storm.intensity)),
		"Storm dims the moon without a fill flash")
