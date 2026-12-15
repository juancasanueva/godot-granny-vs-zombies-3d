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
	game.career.save_path = ""
	game.level = game.District.MALL
	game.start()
	game.clear_round()
	game.hud.hide()
	var map = game.district
	check_stores(map)
	check_glass(game,map)
	check_carts(game,map.traffic.props)
	check_arcade(game,map.interiors)
	game.start()
	check_replay(game,map)
	print("Midnight Mall interactions: ", "FAILED" if failed else "OK")
	quit(1 if failed else 0)

func check_stores(map):
	var stores = map.interiors.mall.stores
	check(stores.size()==9,"Three anchor stores and six boutiques")
	var stock = []
	var titles = []
	for store in stores:
		var front = store.front
		var signs = map.mall.signs.filter(func(sign): return sign.label.get_parent()==front)
		check(signs.size()==1 and signs[0].label.text not in titles,"A distinct neon sign for "+front.name)
		if signs:
			titles.append(signs[0].label.text)
		check(store.displays.size()>=2 and store.displays[0].mesh.mesh not in stock,
			"Distinct stocked displays in "+front.name)
		if store.displays:
			stock.append(store.displays[0].mesh.mesh)
		var anchor = front.name in ["DiscsFront","PhotoFront","SkatesFront"]
		check(store.windows.size()==(3 if anchor else 1),"Breakable display at "+front.name)
		var doorway = front.position + Vector3.RIGHT*(5.36 if anchor else 1.76)
		for step in range(-4,5):
			var point = doorway + Vector3.BACK*step*0.5
			point.y = 0
			check(map.constrain(point).is_equal_approx(point),"Walk in without breaking glass at "+front.name)
		var inside = doorway+Vector3.FORWARD*2
		map.interiors.sight_lines(inside,inside+Vector3(12,10,14))
		check(map.interiors.indoor and not front.visible and store.windows.all(func(w): return not w.visible),
			"Cut away the storefront inside "+front.name)
		var approach = store.gift + Vector2.DOWN*1.4
		var point = Vector3(approach.x,0,approach.y)
		check(store.area.has_point(approach) and map.constrain(point).is_equal_approx(point)
			and map.route(Vector2.ZERO,approach).size()>1,"Reach the rear aisle of "+front.name)

func check_glass(game,map):
	if not map.interiors.glass:
		check(false,"Missing breakable storefronts")
		return
	var panes = map.interiors.glass.panes
	check(panes.size()==15,"Three glass bays per anchor store, one per boutique")
	for pane in panes:
		var at = pane.rect.get_center()
		var cell = map._cell_projection(at)
		var point = Vector3(at.x,0,at.y)
		var eye = point+Vector3.UP
		var hit = map.traffic.first_hit(eye+Vector3.BACK,eye+Vector3.FORWARD)
		check(hit and hit.gate==pane and map.grid.is_point_solid(cell),"Intact window blocks shots and movement")
		check(not map.route(at+Vector2.DOWN*2,at+Vector2.UP*2).is_empty(),"Walk around the glass before breaking it")
		map.traffic.hit(game,pane,1)
		check(pane.cracks.visible and pane.rect in map.obstacles,"Cracked pane remains solid")
		map.traffic.hit(game,pane,1)
		check(not pane.node.visible and not map.grid.is_point_solid(cell),"Broken glass opens navigation")
		check(map.constrain(point).is_equal_approx(point) and not map.interiors.blocked(point+Vector3.BACK,point+Vector3.FORWARD),"Walk and shoot through the opening")
		map.interiors.reset(map)
		check(pane.node.visible and not pane.cracks.visible and map.grid.is_point_solid(cell),"Repair on replay")
	map.traffic.blast(game,panes[0].node.position,1.0)
	check(not panes[0].node.visible,"A nearby blast shatters the window")
	map.interiors.reset(map)

func check_carts(game,props):
	if props.carts.size()<4:
		check(false,"Missing shopping carts by shops and arcade")
		return
	var cart = props.carts[0]
	game.hero.position = cart.home+Vector3.BACK*1.04
	props.step(game,0.05,Vector3.FORWARD*0.18)
	var pushed = cart.root.position
	props.step(game,0.05,Vector3.ZERO)
	check(pushed.z<cart.home.z and cart.root.position.z<pushed.z,"Contact pushes the cart and it rolls on")
	check(not cart.wheels[0].basis.is_equal_approx(Basis.IDENTITY),"Casters roll with the cart")
	for i in 45:
		props.step(game,0.05,Vector3.ZERO)
		check(cart.root.position.z > -45,"Intact storefront stops the cart")
	props.reset()
	check(cart.root.position==cart.home and cart.speed.is_zero_approx(),"Replay parks the cart")

func check_arcade(game,rooms):
	var spot = Vector3(0,0.124,-13)
	if not rooms.nearby(spot):
		check(false,"Missing interactive arcade")
		return
	check(not rooms.nearby(spot+Vector3.FORWARD*3.0),"Use from the front only")
	game.hero.position = spot
	game.jam = 3.0
	check("BURST" in rooms.nearby(spot).title and rooms.interact(game),"Use prompt describes the prize")
	check(game.shots.size()==24 and game.jam==0,"Free Jam Burst even on cooldown")
	check(not rooms.nearby(spot) and not rooms.interact(game) and game.shots.size()==24,"Cannot replay a spent cabinet")
	game.hero.position.x += 1.68
	check(rooms.interact(game) and game.shots.size()==48,"Other cabinets remain playable")
	rooms.reset(game.district)
	check(not rooms.nearby(spot).is_empty(),"Replay restores arcade credits")

# Exercise all instances through the live game, not just individual prop handlers.
func check_replay(game,map):
	var mall = map.interiors.mall
	for m in mall.games:
		game.hero.position = m.node.position + Vector3.BACK*1.8
		game.jam = 5
		var count = game.shots.size()
		game._interact(false)
		game._interact(false)
		check(game.jam == 0 and game.shots.size()==count+24 and m.used and m.screen.text=="OVER","free credit")
	game.start()
	for m in mall.games:
		check(not m.used and m.screen.text=="PLAY","credit reset")
	for pane in mall.glazing.panes:
		var at = pane.node.position
		game.hero.position = at+Vector3.BACK*2
		check(map.interiors.blocked(game.hero.position,at+Vector3.FORWARD),"intact")
		for i in 2:
			game.fire(Vector3.FORWARD,true)
			for j in 15:
				game.update_shots(1./60.)
		check(not map.interiors.blocked(game.hero.position,at+Vector3.FORWARD) and not map.obstacles.has(pane.rect),"walkable")
	game.start()
	for pane in mall.glazing.panes:
		check(pane.hp == 2 and map.obstacles.count(pane.rect)==1,"repaired")
	for cart in map.traffic.props.carts:
		var at = cart.root.position
		game.hero.position = at + Vector3.LEFT*.91
		map.traffic.step(game,.05,Vector3.RIGHT*.15)
		for j in 8:
			map.traffic.step(game,.05,Vector3.ZERO)
		check(cart.root.position.x > at.x+.2,"push and coast")
	for flashes in [true,false]:
		var flickered = false
		for j in 70:
			map.mall.step(j*.1,flashes)
			for sign in map.mall.signs:
				flickered = flickered or not sign.label.visible
				check(sign.label.visible == sign.bulb.visible,"light sync")
		check(flickered == flashes,"flash preference")
