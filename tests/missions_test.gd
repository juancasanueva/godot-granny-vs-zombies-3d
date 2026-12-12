extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func key(game, code):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_input(event)

func tick(game, seconds):
	for i in roundi(seconds*10):
		game.step(0.1,Vector2.ZERO,false,false)

func run():
	var profile_path = "user://career.cfg"
	var before_profile = FileAccess.get_sha256(profile_path) if FileAccess.file_exists(profile_path) else ""
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	# A graphical launch loads the player's profile in _ready(). Keep all progress in memory.
	game.armory = game.armory.get_script().new()
	game.career = game.career.get_script().new()
	game.endless = game.endless.get_script().new()
	game.visit_depot()
	if not "mission" in game:
		push_error("Missing depot missions")
		quit(1)
		return
	var m = game.mission
	key(game,KEY_TAB)
	check(m.choice == m.DEFEND,"Tab changes the selected contract")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = game.hud.mission_button().get_center()
	click.pressed = true
	game._unhandled_input(click)
	check(m.choice == m.SUPPLIES,"Click cycles the same contracts")
	for level in game.District.LEVELS.size():
		game.level = level
		for task in range(m.OFF):
			m.choice = task
			game.start()
			check(m.active and m.marker.visible,"Physical objective placed")
			for point in m.points:
				var p = Vector2(point.x,point.z)
				check(not game.district.route(Vector2.ZERO,p).is_empty(),"Route to objective")
				check(game.district.constrain(point).distance_to(point) < 0.2,"Target outside walls")
			if level != 0:
				continue
			for enemy in game.enemies:
				enemy.node.queue_free()
			game.enemies.clear()
			game.delay = 200
			var before = game.armory.cash
			game.hero.position = m.points[0]
			await process_frame
			match task:
				m.RESCUE:
					tick(game,1.0)
					game.hero.position = Vector3.ZERO
					tick(game,0.2)
					check(m.progress == 0,"Leaving interrupts rescue")
					for point in m.points:
						game.hero.position = point
						tick(game,2.1)
				m.DEFEND:
					tick(game,30)
					game.hero.position = Vector3.ZERO
					tick(game,2)
					check(abs(m.progress-30) < 0.01,"Defense pauses away from the building")
					game.hero.position = m.points[0]
					tick(game,29.9)
					check(m.active,"Defense requires all 60 seconds")
					tick(game,0.2)
				m.SUPPLIES:
					for point in m.points:
						game.hero.position = point
						tick(game,0.2)
				m.POWER:
					tick(game,2)
					check(m.active and m.progress == 0,"Cannot repair a working grid")
					game.weather.elapsed = game.weather.strike_at+0.4
					tick(game,0.5)
					check(game.weather.power_cut,"Blackout during repair")
					tick(game,1.3)
					check(not game.weather.power_cut and game.district.streetlights[0].light.visible,"Repair restores power early")
				m.EXTRACTION:
					key(game,KEY_ESCAPE)
					var left = m.time_left
					tick(game,2)
					check(m.time_left == left and m.active,"Pause freezes countdown")
					key(game,KEY_ESCAPE)
					tick(game,0.2)
			tick(game,0.3)
			check(m.completed and not m.active and not is_instance_valid(m.marker),"Objective retires after completion")
			check(game.armory.cash == before + m.reward() and game.mode == "play","Pay once without ending the run")
		await process_frame
	m.choice = m.EXTRACTION
	game.start()
	var cash = game.armory.cash
	game.shield = 100
	tick(game,m.time_left+1)
	check(not m.active and not m.completed and game.armory.cash == cash,"Timeout pays nothing")
	for enemy in game.enemies:
		enemy.node.queue_free()
	game.enemies.clear()
	game.remaining = 0
	tick(game,0.1)
	check(game.wave == 2,"Missed mission does not block a wave")
	game.visit_depot()
	check(not m.active and not m.completed,"Depot clears progress")
	key(game,KEY_TAB)
	game.start()
	check(m.choice == m.OFF and not m.active,"Opt out of a side mission")
	m.choice = m.RESCUE
	game.endless.active = true
	game.start()
	check(not m.active and not is_instance_valid(m.marker),"No missions in Endless")
	var after_profile = FileAccess.get_sha256(profile_path) if FileAccess.file_exists(profile_path) else ""
	check(before_profile == after_profile and game.career.save_path.is_empty(),"Test missions leave player XP untouched")
	game.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	print("Missions: ", "FAILED" if failed else "OK")
	quit(1 if failed else 0)
