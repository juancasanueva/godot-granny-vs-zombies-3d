extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var weather = game.weather
	if not "sky_bolt" in weather or not "paving_materials" in game.neighborhood:
		push_error("Missing visible bolts or responsive paving")
		quit(1)
		return
	var bolt = weather.sky_bolt
	check(not bolt.visible,"No strike between flashes")
	var env = game.get_world_3d().environment
	for quality in [2,0,1,2]:
		game.settings.video.apply(quality)
		check(env.ssr_enabled == (quality == 2),"Screen-space reflections only on High")
	for level in range(-1,game.District.LEVELS.size()):
		var map = game.neighborhood
		if level >= 0:
			game.level = level
			game.start()
			map = game.district
		check(map.paving_materials.size() >= (2 if level == 0 else 1),"Road and parking surfaces registered")
		weather.elapsed = weather.strike_at-0.05
		weather.step(0.1,map,true)
		var mesh = bolt.mesh
		check(bolt.visible and mesh != null and mesh.get_surface_count() > 0,"Forked bolt during near strike")
		for material in map.paving_materials:
			check(material.get_shader_parameter("downpour") > 0.9,"Rain reaches road and parking lots")
		weather.step(0.07,map,true)
		check(bolt.mesh == mesh,"No geometry jitter during a pulse")
		weather.set_flashes(false)
		check(not bolt.visible,"Accessibility hides a paused strike")
		weather.set_flashes(true)
		check(bolt.visible and bolt.mesh == mesh,"Re-enable without generating a new bolt")
		weather.step(0.6,map,true)
		check(not bolt.visible and weather.power_cut,"Bolt disappears while outage continues")
		weather.elapsed = weather.duration-4.15
		weather.step(0.1,map,true)
		check(bolt.visible and bolt.mesh != mesh,"Second strike has its own shape")
		weather.reset(map)
		check(not bolt.visible,"Leaving map clears lightning")
		for material in map.paving_materials:
			check(material.get_shader_parameter("downpour") == 0.0,"Paving resets between runs")
	game.free()
	await create_timer(0.15).timeout
	print("Storm polish: ", "FAILED" if failed else "OK")
	quit(int(failed))
