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
	game.level = game.District.MALL
	game.start()
	game.clear_round()
	var map = game.district
	var props = map.traffic.props
	check(props.uprights.is_empty(),"No street lamps on the mall floor")
	check(props.carts.size() >= 8 and props.carts.slice(0,8).all(
		func(item): return item.model.name == "ShoppingCart"),"Keep the eight original shopping carts")
	var found = {}
	for item in props.loose:
		if item.model.name == "ShoppingCart":
			continue
		var kind = String(item.model.name)
		found[kind] = found.get(kind,0)+1
		var here = item.home * Vector3(1,0,1)
		check(map.constrain(here).is_equal_approx(here),"Unobstructed placement: %s" % here)
		for crate in game.loot.crates:
			check(crate.node.position.distance_to(here)>2,"Clear of supplies: %s" % here)
		game.hero.position = item.home + Vector3.LEFT*.9
		map.traffic.step(game,.05,Vector3.RIGHT*.16)
		map.traffic.step(game,.05,Vector3.ZERO)
		check(item.root.position.x > here.x+.25,"Push and coast: %s at %s" % [kind,here])
		if item.has("wheels"):
			check(not item.wheels[0].basis.is_equal_approx(Basis.IDENTITY),"Rolling wheels: "+kind)
		elif item.ball:
			check(item.height>0 and item.lift>0,"A kicked basketball bounces")
		else:
			check(item.tilt>.5,"A bumped sale board starts falling")
		props.reset()
		map.traffic.blast(game,item.home,.4)
		map.traffic.step(game,.05,Vector3.ZERO)
		check(item.root.position.x>here.x+.1,"Blast displaces "+kind)
		props.reset()
	for kind in ["RideOn","ValetCart","Basketball","SaleBoard"]:
		check(found.get(kind,0)>=4,"Missing movable mall props: "+kind)

	for item in props.loose:
		props.blast(item.home,.4)
	map.traffic.step(game,.05,Vector3.ZERO)
	game.start()
	for item in props.loose:
		check(item.root.position==item.home and item.speed.is_zero_approx()
			and item.model.basis.is_equal_approx(Basis.IDENTITY)
			and item.tilt==0 and item.height==0,"Replay restores "+String(item.model.name))
	print("Mall movers: ", "FAILED" if failed else "OK")
	quit(1 if failed else 0)
