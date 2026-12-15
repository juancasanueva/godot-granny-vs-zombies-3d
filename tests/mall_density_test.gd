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
	game.level = game.District.MALL
	game.start()
	game.clear_round()
	var map = game.district
	check(map.streetlights.is_empty(),"Indoor lighting has no street fixtures")
	for kind in ["Lantern","StreetLamp"]:
		for node in map.street.find_children("*","MeshInstance3D",true,false):
			if node.mesh == map.models.get(kind):
				check(false,"Remove "+kind+" geometry too")
				break
	var rooms = map.interiors
	if not "rewards" in rooms.mall:
		push_error("Missing interactive shops and concourse kiosks")
		quit(1)
		return
	var targets = rooms.mall.rewards.targets
	var counts = {"Cash":0,"Medkit":0,"Jam":0}
	for t in targets:
		var at = t.node.position
		var spot = at+Vector3.BACK*(1.55 if t.sign else 0.65)
		var dest = Vector2(spot.x,spot.z)
		check(not map.route(Vector2.ZERO,dest).is_empty() and not map.grid.is_point_solid(map._cell_projection(dest)),
			"Reach reward from spawn without breaking glass at "+str(dest))
		check(not rooms.nearby(at+Vector3.FORWARD*1.6),"No use through back wall")
		if t.sign:
			check(rooms.blocked(spot,at),"Booth counter blocks shots")
		game.hero.position = spot
		game.health = 50
		game.jam = 5
		var wallet = game.armory.cash
		var prompt = rooms.nearby(spot)
		check(prompt and prompt.action == t and prompt.title == t.title,"Prompt selects the right reward")
		game._interact(false)
		game._interact(false)
		check(not rooms.nearby(spot) and game.loot.items.size() == 1,"One reward per run")
		check(t.sign.text == "SOLD OUT" if t.sign else not t.node.visible,"Show spent state")
		if game.loot.items.size() != 1:
			break
		var drop = game.loot.items[0].kind
		counts[drop] += 1
		game.loot.step(game,0.5)
		check(game.loot.items.is_empty(),"Collect reward")
		match drop:
			"Cash": check(game.armory.cash == wallet+10,"Gift pays cash")
			"Medkit": check(game.health == 65,"Popcorn restores health")
			"Jam": check(game.jam == 0,"Soda recharges burst")
	check(counts == {"Cash":9,"Medkit":6,"Jam":6},"One present per shop, six of each kiosk")
	game.start()
	for t in targets:
		check(not t.used and t.node.visible and (not t.sign or t.sign.text != "SOLD OUT"),"Replay restocks every reward")
	print("Midnight Mall shops and kiosks: ", "FAILED" if failed else "OK")
	quit(int(failed))
