extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func click(view, point):
	var event = InputEventMouseButton.new()
	event.position = point
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	view.push_input(event,true)
	event.pressed = false
	view.push_input(event,true)

func key(view, code):
	var event = InputEventKey.new()
	event.keycode = code
	event.pressed = true
	view.push_input(event,true)

func run():
	var view = SubViewport.new()
	root.add_child(view)
	var game = load("res://street.tscn").instantiate()
	view.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	var hud = game.hud
	if not hud.has_method("about_button"):
		push_error("The title needs an About button")
		quit(1)
		return
	check(ProjectSettings.get_setting("application/config/version")=="1.6.1","Show release v1.6.1")
	for size in [Vector2i(1280,720),Vector2i(1261,1386)]:
		view.size = size
		await process_frame
		game.title()
		var center = hud.size/2
		check(Rect2(Vector2.ZERO,hud.size).encloses(hud.about_button()),"About fits the title screen")
		click(view,hud.about_button().get_center())
		check(hud.about_open and game.mode=="title","About opens over the title")
		check(hud.about_link(hud.centered(hud.REPO_LINK).get_center())=="https://github.com/juancasanueva/godot-granny-vs-zombies-3d","Repository matches origin")
		check(hud.about_link(hud.centered(hud.MIT_LINK).get_center())=="https://opensource.org/license/mit","MIT license link")
		click(view,center)
		check(hud.about_open and game.mode=="title","Clicks do not pass through the panel")
		key(view,KEY_ESCAPE)
		check(not hud.about_open and game.mode=="title","Escape returns to the main menu")
		key(view,KEY_I)
		check(hud.about_open,"Keyboard access to About")
		click(view,hud.centered(hud.ABOUT_BACK).get_center())
		check(not hud.about_open and game.mode=="title","Back closes About")
		key(view,KEY_ENTER)
		check(game.mode=="depot","Enter still plays after About closes")
	print("About menu: ", "FAILED" if failed else "passed")
	quit(int(failed))
