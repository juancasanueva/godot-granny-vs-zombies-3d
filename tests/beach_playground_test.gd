extends SceneTree

var failed := false

func _initialize():
	run.call_deferred()

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.career.save_path = ""
	game.endless.save_path = ""
	game.level = game.District.BEACH
	game.start()
	game.clear_round()
	game.delay = 45.0
	var map = game.district
	check(map.interiors.glass != null,"The beach routes hits through hotel glazing")
	check("movers" in map.beach and "breakers" in map.beach,"Both sets of props are active")
	check(game.has_method("stun_enemy"),"Impact can interrupt a zombie")
	if not failed:
		check_stuns(game)
		check_windows(game)
		check_restart(game)
	game.free()
	await create_timer(0.25).timeout
	print("Beach playground: ", "FAILED" if failed else "OK")
	quit(int(failed))

func check_stuns(game):
	game.add_enemy(Vector3(0,0,-1.8),1)
	var enemy = game.enemies.back()
	enemy.rising = 0.0
	var body = enemy.node.get_node("Body")
	body.position.y = 0.0
	var start = enemy.node.position
	game.stun_enemy(enemy,0.65,true)
	game.update_enemies(0.25)
	check(absf(body.rotation.z)>1.0 and enemy.node.position == start,"A knockdown puts the zombie on its side")
	game.mode = "pause"
	game.step(1.0,Vector2.ZERO,false,false)
	check(enemy.stun>0,"Pause keeps the remaining stun")
	game.mode = "play"
	game.update_enemies(0.45)
	game.update_enemies(0.05)
	check(absf(body.rotation.z)<0.2 and enemy.node.position!=start,"The zombie stands and resumes pursuit")
	enemy.node.position = Vector3(0,0,-0.83)
	game.stun_enemy(enemy,0.5)
	game.update_enemies(0.1)
	check(game.health==game.max_health,"A stunned zombie cannot deal contact damage")
	game.clear_round()

func check_windows(game):
	var map = game.district
	var traffic = map.traffic
	var pane = map.interiors.glass.panes.front()
	var center = pane.node.position+Vector3.UP*1.1
	var from = center+Vector3.BACK*2
	var to = center+Vector3.FORWARD*2
	for expected_hp in [1,0]:
		var hit = traffic.first_hit(from,to)
		if not hit or not hit.gate.has("pane"):
			check(false,"Hit the glass instead of the solid hotel shell")
			return
		traffic.hit(game,hit.gate,1)
		check(pane.hp == expected_hp,"Forward hits to the hotel window")
	check(not map.interiors.blocked(from-Vector3.UP,to-Vector3.UP),"A broken window opens line of sight")
	var before = map.obstacles.size()
	game.start()
	check(pane.hp==2 and map.obstacles.size()>before,"Restart closes the breach")

func check_restart(game):
	var map = game.district
	var count = map.obstacles.size()
	var nodes = map.street.get_child_count()
	for i in 2:
		map.beach.advance(game,12.0)
		map.beach.advance(game,8.0)
		game.start()
		check(map.obstacles.size()==count,"No extra obstacles on replay")
		check(map.street.get_child_count()==nodes,"No duplicate scenery on replay")
