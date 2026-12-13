extends SceneTree

var failed := false

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func _initialize():
	run.call_deferred()

class Cars:
	func train_car(parent, _engine):
		var car = MeshInstance3D.new()
		parent.add_child(car)
		return car

class Sounds:
	var warnings = 0
	var horns = 0
	var passes = 0
	func station_warning():
		warnings += 1
	func train_horn():
		horns += 1
	func train_pass():
		passes += 1
	func say(_line):
		pass

func run():
	var rail_script = load("res://railway.gd")
	if not rail_script:
		quit(1)
		return
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.start()
	game.clear_round()
	var old_mix = game.mix
	game.mix = Sounds.new()
	var rail = rail_script.new()
	rail.build(game.district,Cars.new())
	var line = rail.LINES[0]
	check(rail.depth(Vector2(line.x,line.y)) > 2.5,"Steps descend below the bridge")
	check(rail.depth(Vector2(line.x,line.y+7)) == 0,"Tunnel rejoins the surface")
	check(rail.depth(Vector2(0,line.y)) == 0,"Platform crossing is level")
	var victims = []
	for kind in [1,game.ARMORED,1,1,game.GARDENER,1]:
		game.add_enemy(Vector3(victims.size(),0,line.y),kind)
		var e = game.enemies.back()
		e.rising = 0.0
		victims.append(e)
	victims[2].node.position = Vector3(line.x,-2.8,line.y)
	victims[3].node.position.z += 2.2
	victims[5].rising = 1.0
	var before = game.remaining
	rail.step(game,4.0)
	check(game.mix.warnings == 1 and game.mix.horns == 0 and not rail.train.visible,"PA precedes approach")
	rail.step(game,2.4)
	check(game.mix.horns == 1 and not rail.train.visible,"Horn before movement")
	rail.step(game,0.8)
	var x = rail.train.position.x
	check(game.mix.passes == 1 and rail.train.visible,"Train launched")
	rail.step(game,0.2)
	check(rail.train.position.x > x,"Train moves along the line")
	rail.step(game,5.0)
	check(game.enemies.size() == 4 and victims[0].hp <= 0 and victims[1].hp <= 0,"Swept train clears exposed zombies")
	check(game.remaining == before and game.score > 0,"Train hits use ordinary defeat accounting")
	check(game.enemies.has(victims[2]) and game.enemies.has(victims[3]),"Passage and platform are safe")
	check(game.enemies.has(victims[4]) and game.enemies.has(victims[5]),"Boss and emerging zombies are exempt")
	rail.step(game,4)
	check(not rail.train.visible,"Carriages leave the station")
	game.hero.position.z = rail.LINES[1].y
	rail.call_train(game)
	check(game.mix.warnings == 2 and rail.line == 1,"Called train uses nearest line")
	rail.reset()
	check(not rail.train.visible and rail.warning == 0,"Restart clears the approach")
	game.mix = old_mix
	game.free()
	await create_timer(0.2).timeout
	print("Railway: ", "FAILED" if failed else "OK")
	quit(int(failed))
