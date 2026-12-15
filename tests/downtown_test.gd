extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.endless.save_path = ""
	if game.District.LEVELS.size() < 4:
		push_error("Missing fourth district")
		quit(1)
		return
	game.level = 3
	game.start()
	var map = game.district
	var city = map.city
	check(game.District.LEVELS[3].title == "Downtown","Select Downtown")
	for model in ["Market","Shutter","FuelIsland","FuelSign","PoliceCruiser","Ambulance","BuildingSite","Digger","CityTower"]:
		check(map.street.find_child(model+"*",true,false) != null,"Missing "+model)
	check(not map.street.find_child("Cottage*",true,false),"No suburban facades")
	var cars = map.traffic.cars
	check(cars.size() > 9,"Extra traffic beyond the nine emergency vehicles")
	var wrecks = cars.filter(func(car): return car.name.begins_with("Burnt"))
	for model in ["BurntCar","BurntVan","BurntPickup"]:
		check(wrecks.any(func(car): return car.name.begins_with(model)),"Distinct wreck: "+model)
	for wreck in wrecks:
		check(wreck.find_children("*","OmniLight3D",true,false).is_empty(),"No working lights on wrecks")
		var at = Vector2(wreck.position.x,wreck.position.z)
		check(map.grid.is_point_solid(map._cell_projection(at)),"Wrecks block zombie paths")
		for vertex in wreck.mesh.get_faces():
			var p = wreck.transform * vertex
			if map.elevation(Vector2(p.x,p.z)) > 0.01:
				check(false,"Burnt car crosses the curb")
				break
		for other in cars:
			if other != wreck:
				check(other.position.distance_to(wreck.position) > 5.0,"Separate wreck and parked car")
	check(map.streetlights.size()>6 and city.signs.size()>=4,"Neon shopping streets")
	check(city.beacons.size() >= 3,"Emergency lights connected")
	var flashes = 0
	for i in 100:
		city.step(i*0.1)
		if not city.signs[0].visible:
			flashes += 1
	check(flashes > 0 and flashes < 35,"Neon occasionally flickers")
	map.set_power(false)
	city.step(1.0)
	check(city.signs.all(func(sign):return not sign.visible),"Outage overrides neon")
	map.set_power(true)
	city.step(1.0)
	check(city.signs.any(func(sign):return sign.visible),"Power restored")
	game.clear_round()
	var pane = city.panes[0]
	var point = pane.node.position * Vector3(1,0,1)
	var cell = map._cell_projection(pane.rect.get_center())
	check(map.grid.is_point_solid(cell),"Intact window blocks navigation")
	game.hero.position = point + Vector3.BACK*0.52
	game.track(1.0)
	check(pane.node.is_visible_in_tree(),"Approaching the shop does not hide intact glass")
	game.hero.position = point + Vector3.BACK*1.6
	for i in 2:
		game.fire(Vector3.FORWARD)
		game.update_shots(0.13)
		check(game.shots.is_empty() and pane.hp == 1-i,"Projectile damages window once")
	check(not pane.node.visible and not map.grid.is_point_solid(cell),"Shattered pane opens a route")
	check(map.constrain(point).is_equal_approx(point),"Walk through the broken window")
	var shared_edge = map._cell_projection(Vector2(pane.rect.end.x,point.z))
	check(city.panes[1].node.visible and map.grid.is_point_solid(shared_edge),"Neighbour stays intact")
	var neighbour = city.panes[1].node.position * Vector3(1,0,1)
	check(not map.constrain(neighbour).is_equal_approx(neighbour),"Intact neighbour blocks movement")
	game.district.traffic.blast(game,city.panes[1].node.position,1.5)
	check(not city.panes[1].node.visible,"Blasts destroy adjacent glass")
	game.start()
	check(pane.hp == 2 and pane.node.visible and map.grid.is_point_solid(cell),"Replay repairs glass and collision")
	game.clear_round()
	game.wave = game.WAVES.size()
	game.remaining = 1
	game.approach()
	check(game.enemies[0].kind == game.FOREMAN,"The Foreman closes the Downtown campaign")
	game.endless.active = true
	game.start()
	check(game.wave == 1 and game.district == map,"Endless starts on the same streets")
	game.clear_round()
	game.wave = 10
	game.remaining = 1
	game.approach()
	check(game.enemies[0].kind == game.RINGMASTER,"Endless continues to the carnival boss")
	game.clear_round()
	game.wave = 15
	game.remaining = 1
	game.approach()
	check(game.enemies[0].kind == game.CONDUCTOR,"Conductor follows the Ringmaster")
	game.clear_round()
	game.wave = 20
	game.remaining = 1
	game.approach()
	check(game.enemies[0].kind == game.CAPTAIN,"Captain follows the Conductor")
	game.clear_round()
	game.wave = 25
	game.remaining = 1
	game.approach()
	check(game.enemies[0].kind == 31,"Mascot follows the Captain")
	game.clear_round()
	game.wave = 30
	game.remaining = 1
	game.approach()
	check(game.enemies[0].kind == game.GARDENER,"Endless wraps after the mall")
	game.level = 0
	game.start()
	check(not game.district.city,"Normal streets remain intact")
	print("Downtown: ", "FAILED" if failed else "OK")
	quit(1 if failed else 0)
