extends SceneTree

var game
var failed := false

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func key(code):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_input(event)

func click(point):
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = point
	event.pressed = true
	game._unhandled_input(event)

func _initialize():
	call_deferred("run")

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory = game.armory.get_script().new()
	game.career = game.career.get_script().new()
	game.endless = game.endless.get_script().new()
	game.visit_depot()
	if not "stations" in game:
		push_error("Missing interactive depot stations")
		quit(1)
		return
	var hub = game.stations
	var path = "user://test-drink-%d.cfg" % OS.get_process_id()
	var outfit_path = "user://test-outfit-%d.cfg" % OS.get_process_id()
	hub.wardrobe.open(outfit_path,game.career,game.hero)
	game.armory.open(path)
	var home = game.hero.position
	var hud = game.hud
	click(hud.shop_button().get_center())
	check(game.mode == "shop","Armory label opens the shop")
	key(KEY_ESCAPE)
	click(hud.perks_button().get_center())
	check(game.mode == "perks","Perks label opens the perks stand")
	key(KEY_ESCAPE)
	click(hud.board_button().get_center())
	check(game.boarding < 3 and game.hero.position == game.depot.position+game.depot.BOARDING,"Board label starts the countdown")
	game.hero.position = home
	game.depot_step(0.01,Vector2.ZERO)
	var level = game.level
	var contract = game.mission.choice
	click(hud.level_arrow(1).get_center())
	check(game.level == level+1,"Right footer arrow selects the next level")
	click(hud.level_arrow(-1).get_center())
	check(game.level == level and game.mission.choice == contract,"Left footer arrow returns without changing missions")
	click(hud.mission_button().get_center())
	check(game.mission.choice == game.mission.DEFEND,"Footer mission card changes the contract")
	check(game.mode == "depot" and game.boarding == 3 and hub.current == -1,"Footer clicks do not open stands or board")
	game.mission.choice = contract
	for id in 4:
		var pos = hub.roots[id].global_position + Vector3.UP*1.35
		click(game.camera.unproject_position(pos))
		check(hub.current == id,"Physical station %d opens" % id)
		game.step(0.1,Vector2.ONE,false,false)
		await process_frame
		key(KEY_ESCAPE)
		check(hub.current == -1 and game.mode == "depot" and game.hero.position == home,"Exit restores position")
		click(hub._tag(game.hud,id).get_center())
		check(hub.current == id,"Label opens the right station")
		key(KEY_ESCAPE)
		game.hero.position = hub.roots[id].global_position + Vector3.RIGHT*(1.6 if id < 2 else -1.6)
		key(KEY_SPACE)
		check(hub.current == id,"Space interacts up close")
		key(KEY_ESCAPE)
		game.hero.position = home
	key(KEY_G)
	key(KEY_DOWN)
	key(KEY_ENTER)
	check(hub.wardrobe.equipped == 0 and hub.current == 0,"Locked look only previews")
	key(KEY_ESCAPE)
	check(not game.hero.has_node("Body/Chest/Head/Headwear"),"Cancel restores original clothing")
	for i in 10:
		game.career.defeat(game,false)
	key(KEY_G)
	key(KEY_DOWN)
	key(KEY_ENTER)
	hub.wardrobe.open(outfit_path,game.career,game.hero)
	check(hub.wardrobe.equipped == 1 and hub.current == -1,"Earned outfit selected")
	var saved = FileAccess.get_sha256(outfit_path)
	key(KEY_G)
	key(KEY_DOWN)
	key(KEY_ENTER)
	check(FileAccess.get_sha256(outfit_path) == saved,"Rejected outfit preserves save")
	key(KEY_ESCAPE)
	key(KEY_B)
	key(KEY_DOWN)
	key(KEY_ENTER)
	check(game.mission.choice == game.mission.DEFEND and hub.displays.highlights[1].visible,"Board selects a contract")
	key(KEY_TAB)
	check(game.mission.choice == game.mission.SUPPLIES,"Tab still cycles")
	key(KEY_V)
	var balance = game.armory.cash
	game.armory.cash = 29
	game.armory.save()
	saved = FileAccess.get_sha256(path)
	key(KEY_ENTER)
	check(FileAccess.get_sha256(path) == saved and hub.current == 1,"Insufficient cash leaves wallet intact")
	game.armory.cash = balance
	click(hub.confirm_rect(game.hud).get_center())
	var wallet = game.armory.get_script().new()
	wallet.open(path)
	check(wallet.queued_drink == 0 and wallet.cash == balance-30,"Purchase survives reload")
	game.armory = wallet
	saved = FileAccess.get_sha256(path)
	key(KEY_V)
	key(KEY_DOWN)
	key(KEY_ENTER)
	check(FileAccess.get_sha256(path) == saved and hub.current == 1,"Reject a second drink without saving")
	key(KEY_ESCAPE)
	game.step(1,Vector2.ZERO,false,false)
	check(hub.vending.active == -1,"No time lost in depot")
	key(KEY_ENTER)
	game.step(3.1,Vector2.ZERO,false,false)
	check(game.mode == "play" and game.mission.active,"Boarding starts the selected contract")
	wallet = game.armory.get_script().new()
	wallet.open(path)
	check(wallet.queued_drink == -1 and hub.vending.remaining == 45,"Consumed on landing")
	check(game.hero.has_node("Body/Chest/Head/Headwear"),"Outfit carried into run")
	game.step(0.1,Vector2.UP,false,false)
	check(is_equal_approx(game.hero.position.length(),game.walk_speed*1.25*0.1),"Drink boosts movement")
	key(KEY_P)
	game.step(1.0,Vector2.ZERO,false,false)
	check(is_equal_approx(hub.vending.remaining,44.9),"Pause freezes drink timer")
	key(KEY_P)
	hub.vending.remaining = 0.02
	game.step(0.1,Vector2.ZERO,false,false)
	check(hub.vending.active == -1,"Drink expires")
	for i in 15:
		game.career.defeat(game,false)
	game.finish("won")
	key(KEY_ENTER)
	key(KEY_T)
	check(hub.displays.cups[0].visible and hub.displays.cups[3].visible and not hub.displays.cups[1].visible,"Live badge progress")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	key(KEY_E)
	key(KEY_B)
	key(KEY_DOWN)
	key(KEY_ENTER)
	check(game.mission.choice == game.mission.SUPPLIES and hub.current == 2,"Endless blocks contracts")
	key(KEY_ESCAPE)
	key(KEY_E)
	check(game.mode == "shop","Armory still opens")
	key(KEY_ESCAPE)
	key(KEY_F)
	check(game.mode == "perks","Perks still open")
	key(KEY_ESCAPE)
	game.start()
	check(hub.vending.active == -1 and not game.mission.active,"No second drink or Endless contract")
	game.wave = 10
	game.career.wave_done(game)
	game.finish("lost")
	key(KEY_ENTER)
	key(KEY_T)
	check(hub.displays.cups[4].visible,"Endless trophy appears after returning")
	key(KEY_ESCAPE)
	for i in [1,2]:
		key(KEY_V)
		click(hub.row_rect(game.hud,i).get_center())
		key(KEY_ENTER)
		game.start()
		if i == 1:
			game.burst()
			check(game.jam == game.jam_delay*0.5,"Berry Rush halves Jam cooldown")
		else:
			var pos = game.hero.position + Vector3.RIGHT*(game.armory.perk_value("magnet")+1.0)
			var cash = game.armory.cash
			game.loot._spawn(game,pos,pos,"Cash",10)
			game.loot.step(game,0.5)
			check(game.armory.cash == cash+10,"Peach Pull extends collection range")
		game.finish("lost")
		var remaining = hub.vending.remaining
		game.step(2,Vector2.ZERO,false,false)
		check(remaining == hub.vending.remaining,"Results freeze the timer")
		key(KEY_ENTER)
		check(hub.vending.active == -1,"Unused drink time does not carry over")
	click(Vector2(hud.size.x-90,49))
	check(game.mode == "title" and not game.endless.active,"Depot Back button exits Endless to the title")
	key(KEY_ENTER)
	key(KEY_ESCAPE)
	check(game.mode == "title","Escape still returns from the depot to the title")
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(outfit_path)
	game.free()
	await create_timer(0.2).timeout
	print("Depot stations: ", "FAILED" if failed else "OK")
	quit(int(failed))
