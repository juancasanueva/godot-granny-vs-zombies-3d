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

func click(rect):
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = rect.get_center()
	event.pressed = true
	game._unhandled_input(event)

func _initialize():
	call_deferred("run")

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var folder = OS.get_cache_dir().path_join("companion-profile-%d" % OS.get_process_id())
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		push_error("Could not prepare isolated test profile")
		quit(1)
		return
	var path = folder.path_join("armory.cfg")
	var cfg := ConfigFile.new()
	cfg.set_value("shop","cash",200)
	cfg.set_value("shop","owned",[1,2])
	cfg.set_value("shop","perks",{"cash":1})
	cfg.set_value("shop","drink",1)
	cfg.save(path)
	game.progress_store.open(game,folder)
	key(KEY_C)
	check(game.hud.career_open,"C at the title still opens Career")
	key(KEY_ESCAPE)
	check(game.armory.companions.active == 0,"Old profiles begin solo")
	cfg.set_value("companions","active",-1)
	cfg.set_value("companions","tier1",4)
	cfg.set_value("companions","color2","invalid")
	cfg.save(path)
	game.progress_store.open(game,folder)
	game.visit_depot()
	key(KEY_C)
	var menu = game.companions
	var roster = game.armory.companions
	check(menu.is_open and not menu.buddy and roster.tiers[1] == 1 and roster.colors[2] == 0,"Invalid values fall back safely")
	var before = game.hero.position
	key(KEY_E)
	key(KEY_R)
	key(KEY_TAB)
	game.step(1,Vector2.UP,false,false)
	check(menu.is_open and game.mode == "depot" and game.hero.position == before and game.level == 0,"Roster owns input")
	key(KEY_1)
	key(KEY_X)
	key(KEY_U)
	key(KEY_U)
	check(roster.tiers[1] == 2 and roster.colors[1] == 1 and game.armory.cash == 50,"One upgrade, one free color; refuse unaffordable upgrade")
	key(KEY_ENTER)
	check(roster.active == 1 and menu.buddy and not menu.is_open,"Dog joins Granny in depot")
	game.title()
	game.progress_store.open(game,folder)
	roster = game.armory.companions
	check(roster.active == 1 and roster.tiers[1] == 2 and roster.colors[1] == 1,"Companion choice and style survive reload")
	check(game.armory.cash == 50 and game.armory.owned == [1,2],"Shared wallet and old loadout survive reload")
	check(game.armory.queued_drink == 1 and game.armory.ranks.cash == 1,"Drinks and perks survive upgrades")
	game.visit_depot()
	click(menu.button(game.hud))
	click(menu.card(game.hud,2))
	click(menu.swatch(game.hud,3))
	click(menu.confirm(game.hud))
	check(roster.active == 2 and roster.colors[2] == 3 and roster.colors[1] == 1,"Cat replaces Dog, colors independent")
	key(KEY_C)
	key(KEY_RIGHT)
	key(KEY_ESCAPE)
	check(not menu.is_open and roster.active == 2,"Back cancels browsing without switching")
	game.armory.cash = 600
	key(KEY_C)
	for i in 2:
		click(menu.upgrade(game.hud))
	var snapshot = FileAccess.get_sha256(path)
	click(menu.upgrade(game.hud))
	check(FileAccess.get_sha256(path) == snapshot,"No writes at max tier")
	check(roster.tiers[2] == 3 and game.armory.cash == 150,"Upgrades cap at tier three")
	key(KEY_ESCAPE)
	game.armory.cash = 1200
	for id in range(1,5):
		key(KEY_C)
		key(KEY_1+id-1)
		key(KEY_X)
		key(KEY_U)
		key(KEY_U)
		key(KEY_ENTER)
		game.progress_store.open(game,folder)
		roster = game.armory.companions
		check(roster.tiers[id] == 3 and roster.colors[id] > 0,"Each upgraded color and tier survives reload")
		game.endless.active = id % 2 == 0
		game.start()
		var model = game.sidekick.model
		check(not menu.buddy and model.get_meta("kind") == id and roster.active == id,"One active companion on landing")
		var dyed = false
		for mesh in model.find_children("*","MeshInstance3D",true,false):
			if mesh.material_override and mesh.material_override.albedo_color.is_equal_approx(roster.tint(id)):
				dyed = true
		check(dyed,"The equipped rig uses its saved color")
		check_assist(id,model)
		game.step(0.1,Vector2.ZERO,false,false)
		game.visit_depot()
		check(model.is_queued_for_deletion() and not game.sidekick.model and menu.buddy,"Return clears run model and restores depot model")
	key(KEY_C)
	key(KEY_ENTER)
	game.progress_store.open(game,folder)
	game.start()
	check(not game.sidekick.model and game.armory.companions.active == 0,"Taking a companion off persists solo")
	game.title()
	check(game.progress_store.reset(game).begins_with("Progress reset."),"Progress reset succeeds")
	check(game.armory.companions.tiers[2] == 1 and game.armory.companions.colors[2] == 0,"Reset includes companions")
	DirAccess.remove_absolute(folder)
	game.free()
	await create_timer(0.2).timeout
	print("Companion integration: ", "FAILED" if failed else "OK")
	quit(int(failed))

func check_assist(id,model):
	match id:
		1,3:
			var target = game.enemies[0]
			target.node.position = model.position + Vector3.RIGHT*0.4
			target.hp = 20
			game.sidekick.step(game,0.01)
			check(target.hp == 20,"No hits during emergence")
			target.rising = 0.0
			game.sidekick.step(game,0.01)
			var damage = 4 if id == 1 else 3
			check(target.hp == 20-damage,"First hit uses equipped tier")
			game.sidekick.step(game,1.4)
			check(target.hp == 20-damage,"Cooldown")
			game.sidekick.step(game,0.41)
			check(target.hp == 20-2*damage,"Second hit")
		2:
			var cash = game.armory.cash
			game.loot.drop(game,Vector3(3,0,0),25,true)
			for i in 20:
				game.step(1.0/60,Vector2.ZERO,false,false)
			check(game.armory.cash == cash,"Airborne")
			for i in 90:
				game.step(1.0/60,Vector2.ZERO,false,false)
			check(game.armory.cash == cash+30 and game.loot.items.is_empty(),"Gameplay drives one Cat pickup with the cash perk")
		4:
			game.health -= 9
			game.sidekick.step(game,5.9)
			game.mode = "pause"
			game.sidekick.step(game,6.1)
			check(game.health == game.max_health-9,"Paused seconds don't count toward healing")
			game.mode = "play"
			game.sidekick.step(game,0.11)
			check(game.health == game.max_health-1,"Healing resumes")
