extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func run():
	var cottage = load("res://cottage.gd")
	if not cottage:
		quit(1)
		return
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.start()
	game.clear_round()
	var map = game.district
	var house
	if "interiors" in map:
		house = map.interiors.house
	else:
		house = cottage.new()
		house.build(map,Vector2(-6,-20.5))
		map._build_grid()
	var door = Vector3(house.at.x,0,house.at.y)
	var camera = door + Vector3(12,10,14)
	house.sight_lines(door+Vector3.BACK,camera)
	check(not house.inside.visible and house.roof.visible,"Exterior when approaching")
	for i in range(-4,5):
		var spot = door+Vector3.BACK*0.4*i
		check(map.constrain(spot).is_equal_approx(spot),"Walk through the front door")
	check(map._clear(house.at+Vector2.UP,house.at+Vector2.DOWN),"Open doorway")
	check(not map.grid.is_point_solid(map._cell_projection(house.at)),"Open doorway on grid")
	house.sight_lines(door+Vector3.FORWARD,camera)
	check(house.inside.visible and not house.roof.visible,"Cut away the roof inside")

	var pane = house.glazing.panes[0]
	var point = pane.node.position*Vector3(1,0,1)
	var cell = map._cell_projection(pane.rect.get_center())
	var origin = point+Vector3.UP
	check(map.grid.is_point_solid(cell) and not map.constrain(point).is_equal_approx(point),"Intact window")
	var hit = house.glazing.first_hit(origin+Vector3.BACK,origin+Vector3.FORWARD,null)
	check(hit and hit.gate==pane,"Window hit test in world space")
	house.glazing.hit(game,pane,1)
	check(pane.cracks.visible and pane.rect in map.obstacles,"Cracked pane still blocks")
	house.glazing.hit(game,pane,1)
	check(not pane.node.visible and not map.grid.is_point_solid(cell),"Broken window clears path")
	check(map.constrain(point).is_equal_approx(point),"Climb through broken window")

	var center = house.gate.get_center()
	var sill = Vector3(center.x,0,center.y)
	var threshold = map._cell_projection(center)
	check(house.prompt(door).is_empty() and not house.toggle(game),"Cannot operate from far away")
	game.hero.position = sill+Vector3.BACK
	check(house.prompt(game.hero.position)=="OPEN GARAGE" and house.toggle(game),"Open from street")
	house.step(game,0.2)
	check(house.shutter.position.y>0 and house.gate in map.obstacles,"Keep movement blocked while lifting")
	house.step(game,1.0)
	check(not map.grid.is_point_solid(threshold) and map.constrain(sill).is_equal_approx(sill),"Open garage route")
	check(map.grid.is_point_solid(map._cell_projection(house.gate.position+Vector2.DOWN*0.46)),"Intact jamb")
	game.hero.position = sill
	check(not house.toggle(game),"Cannot close on Granny")
	game.hero.position = sill+Vector3.FORWARD
	game.add_enemy(sill,1)
	check(not house.toggle(game),"Cannot close on a zombie")
	game.clear_round()
	var actor = game.mission.crew.recruit(game,sill,0)
	check(not house.toggle(game),"Cannot close on a survivor")
	game.mission.crew.release(actor)
	game.sidekick.begin(game,1,1,Color.WHITE,game.companions.art)
	game.sidekick.model.position = sill
	check(not house.toggle(game),"Cannot close on companion")
	game.sidekick.clear()
	check(house.prompt(game.hero.position)=="CLOSE GARAGE" and house.toggle(game),"Close from inside")
	house.step(game,1.0)
	check(map.grid.is_point_solid(threshold) and not map.constrain(sill).is_equal_approx(sill),"Closed garage")
	house.toggle(game)
	house.step(game,1.0)
	house.reset(map)
	check(map.grid.is_point_solid(threshold) and house.shutter.position.y==0,"Replay closes garage")
	check(map.grid.is_point_solid(cell) and pane.node.visible and pane.hp==2,"Replay repairs glass")
	print("Cottage: ", "FAILED" if failed else "OK")
	quit(1 if failed else 0)
