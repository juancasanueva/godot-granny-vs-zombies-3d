extends SceneTree

var failed := false
var game

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func press(code):
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = code
	game._unhandled_input(event)

func click(point, down := true):
	var event := InputEventMouseButton.new()
	event.position = point
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	game._unhandled_input(event)

func silhouette() -> bool:
	return game.art.SILHOUETTE.next_pass != null

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.endless.save_path = ""
	await process_frame
	var hud = game.hud
	if not hud.has_method("settings_button"):
		push_error("Missing settings on the title screen")
		quit(1)
		return
	var settings = game.settings
	var menu = hud.menu
	var path = "user://test-settings-%d.cfg" % OS.get_process_id()
	settings.load_file(path)
	var ring = game.hero.get_node("FootRing")
	check(not ring.visible and game.hero.get_node("FootShadow").visible,"Only the shadow shows by default")
	check(settings.values.get("silhouette") == false and not silhouette(),"Granny's silhouette is off by default")
	click(hud.settings_button().get_center())
	check(menu.is_open and game.mode == "title","Open settings without launching a run")
	press(KEY_LEFT)
	check(settings.values.master == 95,"Adjust the selected slider with the keyboard")
	var bar = menu.track(hud.size,1)
	click(bar.get_center())
	var drag := InputEventMouseMotion.new()
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	drag.position = bar.position + bar.size*Vector2(0.25,0.5)
	game._unhandled_input(drag)
	click(drag.position,false)
	check(settings.values.music == 25 and settings.values.effects == 100,"Drag music independently")
	press(KEY_TAB)
	press(KEY_LEFT)
	check(settings.values.quality == 1,"Graphics preset changes live")
	press(KEY_TAB)
	press(KEY_ENTER)
	press(KEY_ESCAPE)
	check(menu.is_open and settings.bindings.keys.forward == KEY_W,"Cancel key capture only")
	press(KEY_DOWN)
	press(KEY_ENTER)
	press(KEY_J)
	check(settings.bindings.keys.back == KEY_J,"Rebind back")
	press(KEY_TAB)
	press(KEY_ENTER)
	press(KEY_DOWN)
	press(KEY_ENTER)
	press(KEY_DOWN)
	press(KEY_ENTER)
	press(KEY_DOWN)
	press(KEY_ENTER)
	check(ring.visible and not settings.values.reticle and not silhouette(),"Ground Indicators updates Granny independently")
	press(KEY_DOWN)
	press(KEY_ENTER)
	check(silhouette() and not settings.values.reticle,"Granny Silhouette turns on straight away")
	press(KEY_LEFT)
	check(not silhouette(),"Left turns the silhouette off")
	press(KEY_RIGHT)
	press(KEY_DOWN)
	press(KEY_ENTER)
	check(not settings.values.shake and not settings.values.flashes and
		not settings.values.captions and settings.values.reticle and ring.visible and silhouette(),"Toggle all six accessibility options")
	press(KEY_ESCAPE)
	check(not menu.is_open and game.mode == "title","Return only to title")
	settings.reset()
	check(not ring.visible and not silhouette(),"Reset hides the ring and silhouette")
	settings.load_file(path)
	check(ring.visible and silhouette(),"Closing settings saves the indicator and silhouette preferences")
	check(settings.values.master == 95 and settings.values.music == 25 and
		settings.values.quality == 1 and not settings.values.shake and
		settings.bindings.keys.back == KEY_J,"Saved options and controls reload together")
	click(hud.settings_button().get_center())
	var origin = menu.origin(hud.size)
	click(origin+menu.tab_rect(menu.CONTROLS).get_center())
	click(origin+menu.row(menu.CONTROLS,6).get_center())
	press(KEY_K)
	click(origin+menu.row(menu.CONTROLS,12).get_center())
	press(KEY_Q)
	click(origin+menu.DONE.get_center())
	game.start()
	press(KEY_E)
	check(game.jam == 0,"Old interact key no longer fires")
	press(KEY_K)
	check(game.jam > 0,"Remapped interact key triggers Jam Burst")
	press(KEY_Q)
	check(game.mode == "pause","Rebound pause key works")
	press(KEY_Q)
	check(game.mode == "title","Q remains available to leave the pause screen")
	game.start()
	game.clock = 0.21
	game.shake = 1.0
	game.track(0.1)
	check(game.camera.h_offset == 0 and game.camera.v_offset == 0,"Shake disabled")
	press(KEY_ESCAPE)
	press(KEY_F1)
	check(menu.is_open and game.mode == "pause","Open over pause")
	press(KEY_Q)
	press(KEY_E)
	press(KEY_M)
	game.step(3.0,Vector2.ONE,true,true)
	check(game.mode == "pause" and not game.muted and game.clock == 0.21,"Settings consume gameplay input")
	press(KEY_R)
	press(KEY_ENTER)
	check(settings.values.music == 100 and not settings.values.shake,"Reset only the current tab")
	press(KEY_TAB)
	press(KEY_TAB)
	press(KEY_R)
	press(KEY_ENTER)
	check(settings.bindings.keys.back == KEY_S,"Restore default controls")
	press(KEY_ESCAPE)
	check(game.mode == "pause" and not menu.is_open,"Closing does not resume a run")
	press(KEY_ESCAPE)
	check(game.mode == "play","Resume explicitly")
	var file := ConfigFile.new()
	file.set_value("options","reticle",true)
	file.save(path)
	settings.load_file(path)
	check(not ring.visible and not silhouette() and settings.values.reticle,"Existing profiles default to no indicators or silhouette")
	file.set_value("options","silhouette","yes")
	file.set_value("options","ground_indicators","yes")
	file.set_value("options","music",-50)
	file.set_value("options","quality","unknown")
	file.set_value("options","shake",27)
	file.save(path)
	settings.load_file(path)
	check(settings.values.music == 100 and settings.values.quality == 2 and settings.values.shake and not ring.visible and not silhouette(),
		"Invalid preferences fall back to defaults")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	game.queue_free()
	await process_frame
	print("Settings: ", "FAILED" if failed else "OK")
	quit(int(failed))
