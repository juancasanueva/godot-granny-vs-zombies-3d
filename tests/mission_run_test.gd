extends SceneTree

var game
var failed := false

func _initialize():
	run.call_deferred()

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func key(code):
	var event = InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_input(event)

func tick(seconds):
	for i in roundi(seconds*10):
		game.step(0.1,Vector2.ZERO,false,false)

func start(primary, extra):
	game.mission.choice = primary
	game.mission.extra = extra
	game.start()
	for enemy in game.enemies:
		enemy.node.queue_free()
	game.enemies.clear()
	game.delay = 500

func finish_wave():
	game.remaining = 0
	game.wave = game.WAVES.size()
	tick(0.1)

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.career.save_path = ""
	var m = game.mission
	if not "extra" in m:
		push_error("Missing second contract")
		game.free()
		quit(1)
		return
	game.career.stats.daily_day = m.daily.today()
	start(m.RESCUE,m.DEFEND)
	var other = m.secondary
	check(other.active and other.marker != m.marker,"Two independent markers")
	game.hero.position = m.points[0]
	tick(10)
	check(m.crew.members.size() == 1 and m.index == 1,"First rescue joins Granny")
	var first = m.crew.members.front()
	var at = first.position
	game.hero.position += Vector3.RIGHT*4
	tick(1)
	check(first.position.distance_to(at)>1,"Rescued survivor follows in play")
	game.hero.position = other.points[0]
	tick(0.5)
	check(other.progress>0 and m.index==1,"Both contracts track progress")
	finish_wave()
	check(game.mode=="play" and game.collection_time>=90,"Overtime without cash")
	key(KEY_ESCAPE)
	var frozen = game.collection_time
	tick(1)
	check(game.collection_time==frozen,"Pause freezes overtime")
	key(KEY_ESCAPE)
	game.armory.stock[game.armory.current()] = 0
	tick(60)
	check(other.completed and m.active and game.armory.ammo_left(game.armory.current())>0,"Fort alone pays and refills ammo")
	key(KEY_ENTER)
	check(game.mode=="won" and game.career.run_stars==3,"Any successful contract earns one star")
	start(m.ESCORT,m.OFF)
	check(not first.visible and m.secondary==null,"Replay clears old party and secondary state")
	game.hero.position = m.points[0]
	tick(0.2)
	check(m.index==1 and m.crew.members.size()==1,"Pick up escort")
	game.hero.position = m.points[1]
	tick(0.1)
	check(m.active and not m.completed,"Arriving alone does not count")
	finish_wave()
	for i in 200:
		tick(0.1)
		if game.mode == "won":
			break
	check(game.mode=="won" and m.completed and m.crew.members.is_empty(),"Escort arrives in overtime and boards")
	start(m.DEFEND,m.OFF)
	finish_wave()
	game.collection_time = 0.1
	tick(0.2)
	check(game.mode=="won" and not m.completed,"Overtime expiry preserves victory")
	start(m.OFF,m.OFF)
	finish_wave()
	check(game.mode=="won","No unnecessary overtime")
	start(m.POWER,m.EXTRACTION)
	tick(23)
	check(not m.secondary.active and m.active,"Extraction timeout leaves repairs active")
	finish_wave()
	check(game.collection_time>=180,"Allow enough time for five outages")
	key(KEY_ENTER)
	for level in game.District.LEVELS.size():
		game.level = level
		for pair in [[m.RESCUE,m.POWER],[m.POWER,m.SUPPLIES],[m.SUPPLIES,m.RESCUE],[m.RESCUE,m.ESCORT]]:
			start(pair[0],pair[1])
			for point in m.secondary.points:
				check(game.district.constrain(point).distance_to(point)<0.2,"Reachable second marker")
				for first_point in m.points:
					check(point.distance_to(first_point)>=3.0,"Separate paired targets in district "+str(level))
		await process_frame
	game.career.stats.daily_day = 0
	start(m.DEFEND,m.EXTRACTION)
	# Simulate a day featuring the second contract regardless of the host clock.
	m.secondary.day = m.OFF*3000 + m.EXTRACTION
	var wallet = game.armory.cash
	game.hero.position = m.secondary.points[0]
	tick(0.3)
	check(m.active and m.secondary.daily_paid and game.armory.cash==wallet+m.PAY[m.EXTRACTION]+250,
		"Completing the featured second contract pays the bonus once")
	start(m.RESCUE,m.ESCORT)
	game.endless.active = true
	game.start()
	check(not m.active and not m.secondary and not m.ongoing(),"No side missions in Endless")
	game.free()
	await create_timer(0.35).timeout
	print("Mission run: ","FAILED" if failed else "OK")
	quit(int(failed))
