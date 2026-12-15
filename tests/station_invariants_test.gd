extends SceneTree

var failed := false

func check(ok,rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.endless.save_path = ""
	if not game.mix.pa:
		game.mix.setup(game)
	var profile = "user://station_test_%d.cfg" % OS.get_process_id()
	var old = ConfigFile.new()
	old.set_value("stars","4",3)
	old.save(profile)
	game.career.open(profile)
	game.level = 5
	game.start()
	var map = game.district
	var rail = map.railway
	for passage in rail.LINES:
		for i in range(-60,61):
			var pos = Vector3(passage.x,0,passage.y+i*0.1)
			check(map.constrain(pos).is_equal_approx(pos),"Blocked underpass at "+str(pos))
		game.hero.position.z = passage.y
		game.add_enemy(Vector3(-passage.x,0,passage.y),1)
		var exposed = game.enemies.back()
		exposed.rising = 0
		game.add_enemy(Vector3(passage.x,0,passage.y),1)
		var sheltered = game.enemies.back()
		sheltered.rising = 0
		rail.call_train(game)
		check(game.mix.pa.playing,"Dispatch triggers the PA")
		rail.step(game,2.1)
		check(game.mix.horn.playing and exposed.hp>0,"Horn precedes impact")
		rail.step(game,1.0)
		check(game.mix.rails.playing,"Train passes with rail sound")
		rail.step(game,8.0)
		check(exposed.hp<=0 and sheltered.hp>0,"Only the exposed walker is hit at "+str(passage))

	for booth in map.station.booths:
		map.traffic.hit(game,booth,booth.hp)
		check(not map.obstacles.has(booth.rect),"Destroyed booth clears collision")
	game.start()
	check(not game.mix.rails.playing,"Restart silences the express")
	for booth in map.station.booths:
		check(map.obstacles.count(booth.rect)==1,"Restore booth collision once")
	game.finish("won")
	game.career.open(profile)
	check(game.career.stars.slice(4)==[3,2,0,0],"Saving station victory preserves Carnival rating")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	for choice in game.mission.OFF:
		game.mission.choice = choice
		game.start()
		for p in game.mission.points:
			check(not map.route(Vector2.ZERO,Vector2(p.x,p.z)).is_empty(),"Reach mission at "+str(p))
	rail.call_train(game)
	game.level = 4
	game.start()
	check(not game.district.railway and not game.mix.pa.playing and game.mix.station_caption()=="",
		"Leaving the station cancels the last announcement")
	game.queue_free()
	await process_frame
	await create_timer(0.35).timeout
	print("Station invariants: ","FAILED" if failed else "OK")
	quit(int(failed))
