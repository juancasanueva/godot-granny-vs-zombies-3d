extends SceneTree

var failed := false

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func _initialize():
	call_deferred("probe")

func probe():
	var game = preload("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.endless.save_path = ""
	var key = InputEventKey.new()
	key.keycode = KEY_P
	key.pressed = true
	for level in range(game.District.LEVELS.size()) + [0]:
		game.level = level
		game.start()
		var traffic = game.district.traffic
		var weather = game.weather
		var vehicles = traffic.vehicles
		weather.elapsed = weather.strike_at - 0.19
		for i in 12:
			game.step(0.02,Vector2.RIGHT,false,false)
		var victim = game.enemies.front().node
		var origin = victim.position
		for e in game.enemies.duplicate():
			game.damage(e,Vector3.LEFT,10,0)
		for car in [vehicles.fleet.front(),vehicles.fleet.back()]:
			var p = car.bounds.get_center()
			var hit = traffic.projectile_hit(p+Vector3.UP*4,p)
			check(hit and hit.gate == car,"Car intercepts hit")
			traffic.hit(game,hit.gate,1)
			check(car.hp > 0 and car.node.material_override,"First hit damages paint")
			traffic.blast(game,p,0.5)
			check(car.hp == 0,"Blast leaves wreck")
		game.remaining = 0
		game.step(0.02,Vector2.ZERO,false,false)
		check(game.wave == 2 and weather.flash > 0,"Lightning spans wave change")
		var energy = weather.flash
		var frozen = victim.position
		game._unhandled_input(key)
		game.step(1.,Vector2.LEFT,false,false)
		check(game.mode == "pause" and weather.flash == energy and victim.position == frozen,"Pause freezes strike and fall")
		game._unhandled_input(key)
		check(weather.lightning.is_visible_in_tree() and weather.lightning.shadow_enabled,"Resume restores cast shadows")
		var mark = game.footsteps.prints[0]
		check(mark.spray and abs(mark.node.position.y-game.ground(mark.node.position)) < 0.04,"Spray at ground level")
		for i in 50:
			game.step(0.02,Vector2.ZERO,false,false)
		check(not weather.lightning.visible and victim.position.x < origin.x,"Recoil outlasts flash")
		check(is_equal_approx(victim.position.y,game.ground(victim.position)),"Fall settles on street")
		check(abs(victim.get_node("Body/Chest/Head").rotation.y) > 0.2,"Head rolls")
		for i in 78:
			game.step(0.02,Vector2.ZERO,false,false)
		check(not is_instance_valid(victim),"Body cleanup")
		var arrivals = 2 if level in [game.District.BEACH,game.District.MALL] else 1
		check(game.health == 100 and game.score == 300 and game.enemies.size() == arrivals, "Wave rewards and enemy timing")
		check(game.footsteps.prints.is_empty(),"Wet steps fade")
		check(game.district.marks.used and vehicles.fleet.front().hp == 0,"Damage persists")
		var first = weather.lightning.rotation
		weather.elapsed = weather.duration-4.1
		game.step(0.04,Vector2.ZERO,false,false)
		check(weather.lightning.is_visible_in_tree() and weather.lightning.rotation != first,"Second strike changes bearing")
		game.start()
		check(not game.district.marks.used and not weather.lightning.visible,"Restart clears storm and scars")
		for car in vehicles.fleet:
			check(car.hp == vehicles.DURABILITY and not car.node.material_override,"Repaired vehicles")
		await process_frame
	game.queue_free()
	await process_frame
	print("Visual lifecycle: ", "FAILED" if failed else "OK")
	quit(int(failed))
