extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func press(game, code):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_input(event)

func click(game, point):
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = point
	event.pressed = true
	game._unhandled_input(event)

func run():
	var records_path = "user://endless.cfg"
	var before = FileAccess.get_sha256(records_path) if FileAccess.file_exists(records_path) else ""
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	if not "career" in game:
		push_error("Missing career progression")
		quit(1)
		return
	# A graphical launch loads the player's profile in _ready(). Use fresh test stores.
	game.endless = game.endless.get_script().new()
	game.armory = game.armory.get_script().new()
	game.career = game.career.get_script().new()
	var c = game.career
	check(c.stars.size() == 8,"A star rating for each district including Midnight Mall")
	var hud = game.hud
	var path = "user://test_career_%d.cfg" % OS.get_process_id()
	var shop = "user://test_rewards_%d.cfg" % OS.get_process_id()
	game.armory.save_path = shop
	c.open(path)
	check(c.level() == 1 and c.stats.xp == 0 and c.earned() == 0,"New career starts empty")
	click(game,hud.career_button().get_center())
	await process_frame
	press(game,KEY_E)
	press(game,KEY_Z)
	check(hud.career_open and not hud.book.is_open and game.mode == "title","Career captures title shortcuts")
	var view = hud.career_view
	if not "page" in view:
		push_error("Missing Career record pages")
		quit(1)
		return
	press(game,KEY_RIGHT)
	check(view.page == 1 and hud.career_open,"Records opens without leaving Career")
	check(view.duration(360125.8) == "100:02:05","Playtime does not wrap at midnight")
	check(view.duration(59.99999999999) == "00:01:00","Time display matches millisecond precision after reload")
	click(game,view.tab(hud.size,2).get_center())
	check(view.page == 2 and hud.career_open,"Click opens all enemy totals")
	press(game,KEY_LEFT)
	check(view.page == 1,"Left returns to Records")
	press(game,KEY_TAB)
	check(view.page == 2,"Tab advances the Career page")
	press(game,KEY_TAB)
	check(view.page == 3 and view.TABS[view.page] == "SURVIVAL" and not hud.book.atlas,
		"Survival follows Zombies and releases its portraits")
	if view.page == 3:
		var journal = preload("res://survival/journal.gd").new()
		check(view.survival_profile == journal.profile, "Career reads the current Field Journal")
		view.survival_profile.extractions = -1
		press(game,KEY_RIGHT)
		check(view.page == 0, "Survival wraps to Overview")
		click(game,view.tab(hud.size,3).get_center())
		check(view.page == 3 and view.survival_profile == journal.profile,
			"Clicking Survival refreshes the journal without changing its saved totals")
		await process_frame
	press(game,KEY_ESCAPE)
	check(not hud.career_open and not hud.book.atlas,"Escape closes Career and releases portraits")
	press(game,KEY_C)
	check(hud.career_open and view.page == 0,"C reopens the overview")
	click(game,hud.career_back().get_center())
	press(game,KEY_ENTER)
	check(game.mode == "depot","Back returns control to Play")
	game.start()
	var first = game.enemies[0]
	game.damage(first,Vector3.RIGHT,1,1)
	check(c.stats.kills == 0,"No credit for nonfatal hits")
	game.damage(first,Vector3.RIGHT,100,1)
	game.damage(first,Vector3.RIGHT,100,1)
	check(c.stats.kills == 1 and c.stats.xp == 5,"Count each kill once")
	game.spawn(Vector3(3,0,2),game.GARDENER)
	game.damage(game.enemies.back(),Vector3.RIGHT,100,1)
	check(c.stats.bosses == 1 and c.stats.kills == 2 and c.stats.xp == 55,"Boss XP and first badge")
	check(c.earned() == 1 and not c.notices.is_empty(),"Achievement unlock notification")
	for enemy in game.enemies:
		enemy.node.queue_free()
	game.enemies.clear()
	game.remaining = 0
	game.step(0.1,Vector2.ZERO,false,false)
	check(c.stats.waves == 1 and c.stats.xp == 80,"Wave credit")
	press(game,KEY_ESCAPE)
	press(game,KEY_Q)
	check(c.stats.wins == 0 and c.stars[0] == 0,"Leaving saves XP but not a victory")
	var copy = c.get_script().new()
	copy.open(path)
	check(copy.stats == c.stats and copy.earned() == 1,"Checkpoint restores counters and badges")
	game.start()
	game.health = 49
	game.finish("won")
	check(c.stars[0] == 1 and c.stats.waves == 2,"Victory counts the final wave once")
	game.start()
	game.health = 50
	game.finish("won")
	check(c.stars[0] == 2,"Half health earns a second star")
	game.mission.choice = game.mission.EXTRACTION
	c.stats.daily_day = game.mission.daily.today()
	game.start()
	game.hero.position = game.mission.points[0]
	game.step(0.1,Vector2.ZERO,false,false)
	check(c.stats.missions == 1 and c.run_xp == 50,"Completing a mission awards XP")
	game.finish("won")
	check(c.stars[0] == 3 and c.stats.wins == 3,"Mission plus health on a win earns three stars")
	game.start()
	game.health = 1
	game.finish("won")
	check(c.stars[0] == 3,"Worse runs never reduce stars")
	game.endless.active = true
	game.level = 2
	game.start()
	var balance = game.armory.cash
	for i in 5:
		for enemy in game.enemies:
			enemy.node.queue_free()
		game.enemies.clear()
		game.remaining = 0
		game.step(0.1,Vector2.ZERO,false,false)
	check(c.stats.endless == 5 and c.stars[2] == 0,"Only cleared Endless waves count, never stars")
	check(c.level() == 2 and game.armory.cash == balance+100,"Crossing 500 XP pays one reward")
	check(c.run_cash == 100 and c.notices.back().heading == "LEVEL UP!","Level reward shown during the run")
	game.finish("lost")
	game.checkpoint()
	var after = FileAccess.get_sha256(records_path) if FileAccess.file_exists(records_path) else ""
	check(before == after and game.endless.save_path.is_empty(),"Simulated waves leave player records untouched")
	copy.open(path)
	var wallet = game.armory.get_script().new()
	wallet.open(shop)
	check(copy.stats == c.stats and copy.stars == c.stars and copy.level() == 2,"Lifetime totals persist across modes")
	check(wallet.cash == balance+100,"Repeated saves do not repay level rewards")
	check(not copy.notices.size(),"Loading an achievement doesn't replay its toast")
	var legacy = ConfigFile.new()
	for index in 4:
		legacy.set_value("stars",str(index),3)
	legacy.save(path)
	var veteran = c.get_script().new()
	veteran.open(path)
	check(veteran.stars == [3,3,3,3,0,0,0,0] and veteran.earned() == 1,"Old stars and Queen of town survive new districts")
	if veteran.stars.size() == 8:
		veteran.stars[4] = 2
		veteran.save()
		var restored = c.get_script().new()
		restored.open(path)
		check(restored.stars == [3,3,3,3,2,0,0,0],"The carnival rating persists separately")
		restored.stars[5] = 3
		restored.save()
		veteran.open(path)
		check(veteran.stars == [3,3,3,3,2,3,0,0],"Station stars survive a separate reload")
		veteran.stars[6] = 2
		veteran.save()
		restored.open(path)
		check(restored.stars == [3,3,3,3,2,3,2,0],"Beach progress does not overwrite previous districts")
		restored.stars[7] = 3
		restored.save()
		veteran.open(path)
		check(veteran.stars == [3,3,3,3,2,3,2,3],"Mall progress preserves earlier ratings")
	var bad = ConfigFile.new()
	bad.set_value("career","xp",100)
	bad.set_value("stars","3",9)
	bad.save(path)
	var digest = FileAccess.get_sha256(path)
	copy.open(path)
	copy.save()
	check(copy.save_error and copy.stats == c.stats and digest == FileAccess.get_sha256(path),
		"An invalid rating doesn't partially load a career or replace its file")
	for file in [path,shop]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	game.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	print("Career: ", "FAILED" if failed else "OK")
	quit(int(failed))
