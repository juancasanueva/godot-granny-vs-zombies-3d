extends SceneTree

var failed := false
var game
var menu
var folder = "user://test-progress-%d" % OS.get_process_id()

func _initialize():
	run.call_deferred()

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func key(code, down := true, echo := false):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = down
	event.echo = echo
	game._unhandled_input(event)

func click(rect, down := true):
	var event := InputEventMouseButton.new()
	event.position = menu.origin(game.hud.size)+rect.get_center()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	game._unhandled_input(event)

func tick(frames):
	for frame in frames:
		game.hud._process(0.05)

func hashes():
	var result = []
	for file in game.progress_store.FILES + ["other.cfg","settings.cfg"]:
		result.append(FileAccess.get_sha256(folder+"/"+file))
	return result

func check_defaults():
	var shop = game.armory
	check(shop.cash == 200 and shop.owned == [1] and shop.slots == [1] and shop.current() == 1,"Starting wallet and loadout")
	check(shop.ammo_left(1) == shop.starter_ammo(1) and shop.ranks.is_empty() and shop.gear_tiers.is_empty(),"Fresh ammo, perks and upgrades")
	check(shop.queued_drink == -1 and game.stations.vending.queued == -1,"No purchased drink")
	check(game.career.level() == 1 and game.career.earned() == 0 and game.career.stats.values().max() == 0 and game.career.stars.max() == 0,"No career progress")
	check(game.endless.best_wave(4) == 0 and game.endless.best_score(4) == 0,"No Endless records")
	var records = game.career.records
	check(records.playtime == 0 and records.longest == 0 and records.best_kills == 0 and
		records.favorite() == 0 and records.defeated.is_empty() and records.cleared.is_empty() and
		records.scores.is_empty(),"No gameplay records survive a progress reset")
	check(game.stations.wardrobe.equipped == 0 and not game.hero.has_node("Body/Chest/Head/Headwear"),"Classic outfit")
	check(game.hero.get_node("Body/Chest/Grip/"+game.art.PROPS[0]).material_overlay == null,"No upgraded finish")

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	menu = game.hud.menu
	if not menu.TABS.has("Game Data"):
		push_error("Missing Game Data tab")
		quit(1)
		return
	if DirAccess.make_dir_absolute(folder) != OK:
		push_error("Expected a fresh isolated test profile")
		quit(1)
		return
	game.progress_store.open(game,folder)
	game.settings.load_file(folder+"/settings.cfg")
	game.settings.values.music = 35
	game.settings.values.quality = 1
	game.settings.values.shake = false
	game.settings.bindings.keys.back = KEY_J
	game.settings.save()
	var prefs = FileAccess.get_sha256(game.settings.save_path)
	game.armory.cash = 5000
	game.armory.choose(2)
	game.armory.buy_upgrade(1)
	game.apply_finish(1)
	game.armory.buy_perk("heart")
	game.armory.stock[1] = 0
	game.stations.vending.buy(1,game.armory)
	game.career.stats.kills = 25
	game.career.stats.xp = 500
	game.career.stars[4] = 2
	game.career.records.tick(12)
	game.career.records.attack(1)
	game.career.records.defeat(1)
	game.career.records.cleared[0] = 2
	game.career.records.scores[0] = 500
	game.career.save()
	game.stations.wardrobe.equip(1,game.career,game.hero)
	game.endless.checkpoint(4,1234,11)
	FileAccess.open(folder+"/other.cfg",FileAccess.WRITE).store_string("untouched")
	var before = hashes()
	check(not before.has(""),"All six test files exist")
	game.level = 4
	var cash = game.armory.cash
	key(KEY_F1)
	click(menu.tab_rect(menu.DATA))
	check(menu.tab == menu.DATA,"Open Game Data on title")
	key(KEY_R)
	check(not menu.confirming and not menu.data.confirming,"R never resets progress")
	click(menu.data.RESET)
	click(menu.data.HOLD)
	tick(59)
	click(menu.data.HOLD,false)
	tick(5)
	check(game.armory.cash == cash and menu.data.confirming,"A short hold does not erase anything")
	click(menu.data.HOLD)
	tick(40)
	var move := InputEventMouseMotion.new()
	move.button_mask = MOUSE_BUTTON_MASK_LEFT
	move.position = Vector2.ZERO
	game._unhandled_input(move)
	tick(30)
	click(menu.data.HOLD,false)
	check(game.armory.cash == cash and menu.data.elapsed == 0,"Leaving the button stops the hold")
	click(menu.data.CANCEL)
	check(not menu.data.confirming,"Cancel dismisses confirmation")
	key(KEY_ENTER)
	for i in 65:
		key(KEY_ENTER,true,true)
		tick(1)
	check(hashes() == before and menu.data.confirming,"Key repeats cannot confirm the opening press")
	key(KEY_ENTER,false)
	key(KEY_KP_ENTER)
	tick(58)
	key(KEY_ESCAPE)
	tick(10)
	key(KEY_KP_ENTER,false)
	check(hashes() == before and not menu.data.confirming,"Escape cancels a keypad hold")
	key(KEY_ENTER)
	key(KEY_ENTER,false)
	key(KEY_ENTER)
	tick(30)
	game.notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	tick(65)
	key(KEY_ENTER,false)
	check(game.armory.cash == cash,"Losing focus stops the countdown")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	game.mode = "pause"
	check(game.progress_store.reset(game).begins_with("Reset unavailable") and hashes() == before,"Paused saves cannot be reset")
	key(KEY_F1)
	for i in 4:
		key(KEY_TAB)
	check(menu.tab == menu.AUDIO,"Game Data is excluded from pause navigation")
	click(menu.tab_rect(menu.DATA))
	check(menu.tab != menu.DATA and game.armory.cash == cash,"No paused reset by mouse")
	key(KEY_ESCAPE)
	game.mode = "title"
	key(KEY_F1)
	click(menu.tab_rect(menu.DATA))
	var dir = DirAccess.open(folder)
	var saved = FileAccess.get_sha256(folder+"/armory.cfg")
	dir.make_dir(game.progress_store.STAGING)
	check(game.progress_store.reset(game).begins_with("Could not start") and hashes() == before,"Do not overwrite a pending reset")
	dir.rename("armory.cfg",game.progress_store.STAGING+"/armory.cfg")
	game.progress_store.open(game,folder)
	check(game.armory.cash == cash and game.career.earned() > 0,"Reload recovers interrupted staging")
	dir.rename("career.cfg","career.test")
	dir.make_dir("career.cfg")
	click(menu.data.RESET)
	click(menu.data.HOLD)
	tick(62)
	click(menu.data.HOLD,false)
	check(game.armory.cash == cash and FileAccess.get_sha256(folder+"/armory.cfg") == saved,"A blocked save leaves other progress intact")
	check(not menu.data.message.is_empty(),"Explain a failed reset")
	dir.remove("career.cfg")
	dir.rename("career.test","career.cfg")
	click(menu.data.RESET)
	click(menu.data.HOLD)
	tick(62)
	click(menu.data.HOLD,false)
	check_defaults()
	check(game.level == 0 and game.mode == "title" and not menu.data.confirming,"Stay on title with first district selected")
	check(FileAccess.get_sha256(game.settings.save_path) == prefs,"Reset leaves preferences and controls untouched")
	check(hashes().slice(4) == before.slice(4) and hashes().slice(0,4) == ["","","",""],"Only progress files are cleared")
	key(KEY_ESCAPE)
	game.progress_store.open(game,folder)
	check_defaults()
	game.settings.load_file(folder+"/settings.cfg")
	check(game.settings.values.music == 35 and game.settings.values.quality == 1 and not game.settings.values.shake and game.settings.bindings.keys.back == KEY_J,"Preferences survive reload")
	game.armory.cash = 240
	game.armory.save()
	game.progress_store.open(game,folder)
	check(game.armory.cash == 240,"Reset profile remains writable")
	key(KEY_F1)
	click(menu.tab_rect(menu.DATA))
	key(KEY_ENTER)
	key(KEY_ENTER,false)
	key(KEY_ENTER)
	tick(62)
	key(KEY_ENTER,false)
	check_defaults()
	key(KEY_ESCAPE)
	for file in dir.get_files():
		dir.remove(file)
	check(DirAccess.remove_absolute(folder) == OK,"No reset files left behind")
	game.queue_free()
	await process_frame
	print("Progress reset: ", "FAILED" if failed else "OK")
	quit(int(failed))
