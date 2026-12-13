extends SceneTree

var failed := false

func _initialize():
	call_deferred("_probe")

func check(ok: bool, label: String):
	if not ok:
		push_error(label)
		failed = true

func _probe():
	var game = preload("res://street.tscn").instantiate()
	root.add_child(game)
	var weather = game.weather
	var video = game.settings.video
	for level in [0,2,5,0]:
		game.level = level
		game.start()
		var district = game.district
		var wind = district.foliage
		var pos = game.hero.position
		weather.elapsed = weather.strike_at
		weather.step(0.055,district,true)
		wind.step(0.055,pos,weather.intensity)
		check(weather.sky_bolt.visible and weather.flash > 0.9,"near strike")
		for quality in [2,0,1,2]:
			video.apply(quality,quality == 1)
			check(video.environment.ssr_enabled == (quality == 2),"reflection quality")
			check(weather.sky_bolt.visible == (quality == 1),"paused visibility")
		video.apply(2,true)
		weather.elapsed = weather.duration - 4.1
		weather.step(0.055,district,true)
		check(weather.sky_bolt.visible and is_equal_approx(weather.flash,0.55),"far strike")
		for mat in district.paving_materials:
			check(mat.get_shader_parameter("downpour") == 1.0,"wet paving")
			check(mat.get_shader_parameter("damage_mask") != null,"mark binding")
		for paint in wind.paints.values():
			check(paint.get_shader_parameter("strength") == 1.0,"wind gust")
		var before = wind.positions.duplicate()
		wind.step(0.0,pos,0.0)
		check(before == wind.positions,"frozen leaves")
		wind.step(0.05,pos,0.0)
		var lower := 0
		for i in before.size():
			if wind.positions[i].y < before[i].y:
				lower += 1
		check(lower > before.size()/2,"falling leaves")
		game.effects.rng.seed = 83
		game.effects.impact(pos,Vector3.RIGHT,true)
		game.effects.step(1.0)
		game.add_enemy(pos - Vector3.RIGHT,1)
		var enemy = game.enemies.back()
		enemy.rising = 0
		for i in 30:
			game.footsteps.step(game,0.05)
			enemy.node.position.x += 0.15
		check(game.footsteps.prints.any(func(m): return m.blood == 1.0),"blood transfer")
		check(game.footsteps.prints.any(func(m): return m.blood > 0 and m.blood < 1),"blood trail")
		game.effects.detonate(pos,2.0)
		game.effects.step(0.1)
		check(game.effects.debris.any(func(b): return b.kind == "fragments"),"debris")
		game.title()
		check(not wind.leaves.visible and wind.positions.is_empty(),"leaf cleanup")
		check(not weather.sky_bolt.visible and game.effects.debris.is_empty(),"storm/debris cleanup")
		check(game.footsteps.prints.is_empty() and not game.effects.blood_at(pos),"print cleanup")
	game.free()
	print("Storm transitions: ", "FAILED" if failed else "OK")
	quit(int(failed))
