extends SceneTree

var failed := false

func _initialize():
	run.call_deferred()

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func of_kind(b, kind):
	return b.items.filter(func(i): return i.kind == kind)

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
	var map = game.district
	var beach = map.beach
	var b = beach.get("breakers")
	if b == null:
		push_error("Missing beach breakables")
		game.free()
		quit(1)
		return

	var castles = of_kind(b,"Sandcastle")
	check(castles.size()==5,"Keep all five sandcastles")
	for item in castles:
		var bounds = item.node.global_transform*item.node.get_aabb()
		var footprint = Rect2(bounds.position.x,bounds.position.z,bounds.size.x,bounds.size.z)
		check(map.blocks.any(func(block): return block.kind=="beach" and block.rect.encloses(footprint)),
			"Entire sandcastle must sit on sand, not the road: "+str(footprint))
		check(not map.obstacles.any(func(rect): return rect.intersects(footprint)),
			"Keep the sandcastle clear of other scenery: "+str(footprint))
	var castle = castles.front()
	game.hero.position = castle.node.position + Vector3.LEFT
	b.step(game,0.2,Vector3.RIGHT*2)
	check(not castle.node.visible and game.effects.debris.any(func(d): return d.kind == "puff"),
		"Crossing sandcastles throws up sand")
	var rewards = []
	for cooler in of_kind(b,"Cooler"):
		var count = game.loot.items.size()
		map.traffic.hit(game,cooler,1)
		map.traffic.hit(game,cooler,1)
		check(not cooler.node.visible and game.loot.items.size() == count+1,"One reward per cooler")
		rewards.append(game.loot.items.back().kind)
	check(rewards.has("Cash") and rewards.has("Medkit") and game.loot.defeats == 0,
		"Coolers pay cash or health without advancing enemy drops")

	var fruit = of_kind(b,"Coconut").front()
	var trunk = fruit.rect.get_center()
	var near = Vector3(trunk.x+1,0,trunk.y)
	game.add_enemy(near,1)
	var enemy = game.enemies.back()
	enemy.rising = 0.
	var impact = map.traffic.first_hit(near+Vector3.UP,near+Vector3.UP-Vector3.RIGHT)
	check(impact and impact.gate == fruit,"Strike the palm trunk to shake down a coconut")
	map.traffic.hit(game,fruit,1)
	b.step(game,0.25,Vector3.ZERO)
	check(fruit.node.visible and enemy.get("stun",0.) == 0.,"Coconuts fall before striking")
	b.step(game,0.5,Vector3.ZERO)
	check(not fruit.node.visible and enemy.stun > 0.,"Falling coconut stuns a nearby zombie")

	for kind in ["PatioTable","PatioChair"]:
		var seat = of_kind(b,kind).front()
		var count = b.driftwood.size()
		map.traffic.hit(game,seat,1)
		check(not seat.node.visible and b.driftwood.size() > count,kind+" shatters into wood")
	var tower = of_kind(b,"Lifeguard").front()
	var mid = tower.rect.get_center()
	var origin = tower.node.position+Vector3.UP
	var hit = map.traffic.first_hit(origin+Vector3.BACK*2.7,origin)
	check(hit and hit.gate == tower and map.grid.is_point_solid(map._cell_projection(mid)),
		"Tower blocks shots and paths")
	map.traffic.blast(game,origin,0.75)
	check(not tower.node.visible and not map.grid.is_point_solid(map._cell_projection(mid))
		and map._clear(mid+Vector2.UP*1.6,mid+Vector2.DOWN*1.6),"Collapse opens a shortcut")
	var stand = of_kind(b,"IceStand").front()
	enemy.node.position = stand.node.position+Vector3.RIGHT*1.52
	map.traffic.blast(game,stand.node.position,0.7)
	b.step(game,0.3,Vector3.ZERO)
	check(not stand.node.visible and enemy.chill > 0 and b.puddles.size()==1,
		"Frozen spill chills zombies")
	b.step(game,12.,Vector3.ZERO)
	check(b.puddles.is_empty(),"Ice melts")

	var treasure = of_kind(b,"Treasure").front()
	check(not treasure.node.visible,"No treasure on arrival")
	beach.advance(game,12.)
	check(of_kind(b,"Sandcastle").all(func(i): return not i.node.visible),"High tide washes castles away")
	beach.advance(game,8.)
	check(treasure.node.visible and b.driftwood.size() >= 4,"Ebb exposes treasure and wreckage")
	for plank in b.driftwood:
		var at = Vector2(plank.position.x,plank.position.z)
		check(beach.channels.any(func(r): return r.grow(1.7).has_point(at) and not r.has_point(at))
			and not map.route(Vector2.ZERO,at).is_empty(),"Wood settles on reachable shore")
	var before = game.loot.items.size()
	game.hero.position = treasure.node.position
	b.step(game,0.1,Vector3.ZERO)
	check(not treasure.node.visible and game.loot.items.size() == before+1
		and game.loot.items.back().kind == "Cash","Collect washed-up chest")
	for i in 12:
		beach.advance(game,12.)
		beach.advance(game,8.)
	check(not treasure.node.visible and game.loot.items.size() == before+1
		and b.driftwood.size() <= 6+3*beach.channels.size(),"No repeated payouts or unlimited debris")
	game.start()
	check(tower.node.visible and map.grid.is_point_solid(map._cell_projection(mid))
		and b.driftwood.is_empty() and castle.node.visible and fruit.node.visible and not treasure.node.visible,
		"Replay restores the beach and its navigation")
	game.free()
	await create_timer(0.2).timeout
	print("Beach breakables: ", "FAILED" if failed else "OK")
	quit(int(failed))
