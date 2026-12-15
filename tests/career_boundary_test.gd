extends SceneTree

var g
var failed := false

func _initialize():
	run.call_deferred()

func check(ok, text):
	if not ok:
		failed = true
		push_error(text)

func key(code):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	g._unhandled_input(event)

func run():
	g = load("res://street.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	var path = "user://boundary-%d" % OS.get_process_id()
	if DirAccess.make_dir_absolute(path) != OK:
		push_error("Expected a fresh isolated test profile")
		quit(1)
		return
	g.progress_store.open(g,path)
	g.armory.choose(7)
	g.start()
	for e in g.enemies.duplicate():
		g.damage(e,Vector3.RIGHT,100,1)
	for i in g.WAVES.size():
		g.remaining = 0
		g.step(0.125,Vector2.ZERO,true,false)
	check(g.collection_time > 0,"Reached the post-wave collection period")
	key(KEY_ESCAPE)
	g.step(30.0,Vector2.ZERO,true,false)
	key(KEY_Q)
	check(g.mode == "title","Quit to title while collecting loot")
	g.progress_store.open(g,path)
	check(g.career.stats.waves == 4 and g.career.stars[0] == 0 and
		g.career.stats.wins == 0 and g.career.stats.xp == 115,"No victory rewards when leaving during overtime")
	check(g.career.completion(0,5) == 100,"Clearing all five waves before returning to title during overtime should show 100%%, got %d%%" % g.career.completion(0,5))
	var r = g.career.records
	check(r.favorite() == 7 and r.attacks.get(7) == 3,"Only three paid sweeps, including cooldown")
	check(r.best_kills == 3 and r.defeated.get(1) == 3,"Three credited starter kills")
	check(r.playtime == 0.625 and r.longest == 0.625,"No paused time")
	g.endless.active = true
	g.start()
	g.step(0.75,Vector2.ZERO,false,false)
	g.score = 12345
	g.health = 0
	g.step(0.5,Vector2.ZERO,false,false)
	g.checkpoint()
	g.title()
	g.progress_store.open(g,path)
	r = g.career.records
	check(r.playtime == 1.375 and r.longest == 0.75,"Endless playtime excluding death")
	check(r.scores.get(0) == 300 and r.best_score(g.endless) == 12345 and g.endless.best_wave(0) == 1,"Separate campaign and Endless records")
	key(KEY_C)
	key(KEY_LEFT)
	check(g.hud.career_view.page == 3,"Left from Overview wraps to Survival")
	key(KEY_LEFT)
	check(g.hud.career_view.page == 2 and g.hud.book.ENTRIES.size() == 31,"Zombies precedes Survival")
	key(KEY_ESCAPE)
	check(not g.hud.career_open and g.hud.career_view.page == 0,"Back resets page")
	g.start()
	g.score = 950
	key(KEY_ESCAPE)
	check(not g.hud.back_to_title_button().grow(6).intersects(g.hud.settings_button().grow(3)),
		"Hover outlines leave space between Back to Title and Settings")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = g.hud.size/2 + Vector2(0,146)
	g._unhandled_input(click)
	check(g.mode == "pause","Releasing the mouse does not quit a paused run")
	click.pressed = true
	g._unhandled_input(click)
	check(g.mode == "title","Back to Title leaves the pause screen")
	g.progress_store.open(g,path)
	check(g.career.records.scores.get(0) == 950,"Pause button saves the run before returning to title")
	for file in g.progress_store.FILES:
		if FileAccess.file_exists(path.path_join(file)):
			DirAccess.remove_absolute(path.path_join(file))
	DirAccess.remove_absolute(path)
	g.free()
	await create_timer(0.2).timeout
	quit(int(failed))
