extends SceneTree

# Run with -- --touch-preview for touch and without it for desktop.
var game
var menu
var origin
var failed := false

# Record the labels actually emitted by the menu, without a display server.
class Labels:
	var game
	var menu
	var size
	var font
	var heavy
	var lines := []
	const INK = Color.BLACK
	const PAPER = Color.WHITE
	const GOLD = PAPER
	const BLUE = PAPER
	const LIME = PAPER
	const RED = PAPER
	const MINT = PAPER

	func _init(h):
		game = h.game
		menu = h.menu
		size = h.size
		font = h.font
		heavy = h.heavy

	func label(text, _pos, _px, _tint, _border, _face = null): lines.append(text)
	func get_local_mouse_position(): return Vector2.ZERO
	func draw_set_transform(_at): pass
	func draw_rect(_rect, _color): pass
	func draw_line(_a, _b, _color, _width, _aa = false): pass
	func draw_arc(_at, _r, _from, _to, _steps, _color, _width, _aa): pass
	func draw_circle(_at, _r, _color): pass
	func pill(_rect, _color, _r): pass

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func labels():
	var h = Labels.new(game.hud)
	menu.draw(h)
	var text = "\n".join(h.lines)
	if game.touch:
		for hint in ["Tab   Switch", "Enter", "Esc ", "R   Reset", "←", "mouse", "Duplicates swap"]:
			check(not text.contains(hint), "Unexpected desktop prompt: " + hint)
	return text

func pointer(point, down):
	var event = InputEventScreenTouch.new() if game.touch else InputEventMouseButton.new()
	if not game.touch:
		event.button_index = MOUSE_BUTTON_LEFT
	event.position = point
	event.pressed = down
	root.push_input(event,true)

func tap_at(point):
	for down in [true,false]:
		pointer(point,down)

func tap(rect):
	tap_at(origin+rect.get_center())

func _initialize():
	run.call_deferred()

func run():
	# Closing Settings writes preferences when a real profile is open.
	if DisplayServer.get_name() != "headless":
		push_error("Run the settings test with --headless to protect saved preferences")
		quit(1)
		return
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	check((game.touch != null) == OS.get_cmdline_user_args().has("--touch-preview"),"Expected input mode")
	menu = game.hud.menu
	origin = menu.origin(game.hud.size)
	tap_at(game.hud.settings_button().get_center())
	check(menu.is_open,"Open settings")
	if game.touch:
		touch_tabs()
	else:
		desktop_tabs()
	tap(menu.tab_rect(menu.DATA))
	check(labels().contains("Tap" if game.touch else "Enter   Review reset"),"Review reset prompt")
	tap(menu.data.RESET)
	var prompt = labels()
	check(prompt.contains("cannot be undone") and prompt.contains("3 seconds"),"Warn before erasing")
	if not game.touch:
		check(prompt.contains("Hold Enter"),"Desktop hold shortcut")
	var hold = origin+menu.data.HOLD.get_center()
	pointer(hold,true)
	for i in 29:
		menu.data.step(game,0.1)
	check(menu.data.confirming and is_equal_approx(menu.data.elapsed,2.9),"Hold still pending before three seconds")
	pointer(hold,false)
	check(menu.data.elapsed == 0 and menu.data.confirming,"Release cancels countdown")
	tap(menu.data.CANCEL)
	check(not menu.data.confirming and menu.data.message.is_empty(),"Cancel without a reset")
	tap(menu.DONE)
	check(not menu.is_open and game.mode == "title","Done returns to title")
	game.queue_free()
	await process_frame
	print("Settings prompts: ", "FAILED" if failed else "OK")
	quit(int(failed))

func touch_tabs():
	var prefs = game.settings
	tap_at(menu.track(game.hud.size,1).get_center())
	check(prefs.values.music == 50 and labels().contains("Drag"),"Adjust touch audio")
	tap(menu.RESET)
	check(labels().contains("Reset Audio?") and menu.confirming,"Review tab reset")
	tap(menu.RESET)
	check(not menu.confirming and prefs.values.music == 50,"Cancel tab reset")
	prefs.bindings.keys.back = KEY_J
	tap(menu.tab_rect(menu.CONTROLS))
	var guide = labels()
	for word in ["Stick", "right stick", "aim and fire", "Auto", "Hold", "Use", "Burst", "Slots", "Pause", "Board"]:
		check(guide.contains(word),"Missing touch instruction: "+word)
	tap(menu.row(menu.CONTROLS,1))
	check(not menu.capture and menu.selected == 0,"No interactive remap rows")
	tap(menu.RESET)
	check(not menu.confirming,"No controls reset")
	tap(menu.DONE)
	check(not menu.is_open and prefs.bindings.keys.back == KEY_J,"Touch preserves bindings")
	if menu.is_open:
		tap(menu.DONE)
	tap_at(game.hud.settings_button().get_center())
	tap(menu.tab_rect(menu.GRAPHICS))
	check(not labels().contains("HIGH"),"No unavailable graphics presets")
	tap(menu.row(menu.GRAPHICS,0))
	tap(menu.RESET)
	check(not menu.confirming and prefs.values.quality == 2,"Preserve saved graphics")
	if menu.confirming:
		tap(menu.RESET)
	tap(menu.tab_rect(menu.ACCESS))
	prefs.values.reticle = true
	check(not labels().contains("crosshair"),"No mouse aiming setting")
	tap(menu.row(menu.ACCESS,3))
	check(labels().contains("Ground Indicators") and game.hero.get_node("FootRing").visible,"Touch toggle shows the ring")
	tap(menu.row(menu.ACCESS,4))
	check(labels().contains("Granny Silhouette") and game.art.SILHOUETTE.next_pass != null,"Touch toggle shows the silhouette")
	check(menu.row(menu.ACCESS,4).size.y >= 62,"Keep full-size touch rows")
	check(prefs.values.vibration and labels().contains("Vibration"),"Vibration is on by default")
	tap(menu.row(menu.ACCESS,5))
	check(not prefs.values.vibration,"Touch toggle stops vibration")
	tap(menu.row(menu.ACCESS,0))
	check(prefs.values.reticle and not prefs.values.shake,"Only visible toggles respond")
	for i in 6:
		for j in i:
			check(not menu.row(menu.ACCESS,i).intersects(menu.row(menu.ACCESS,j)),"Separate touch targets")
		check(menu.row(menu.ACCESS,i).end.y < menu.DONE.position.y,"Touch rows stay above the footer")
	for text in menu.HELP:
		var width = game.hud.font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
		check(width <= menu.row(menu.ACCESS,0).size.x-48 or text == menu.HELP[5],"Help fits its card: "+text)
	tap(menu.RESET)
	tap(menu.DONE)
	check(prefs.values.vibration and prefs.values.shake and prefs.values.reticle and not game.hero.get_node("FootRing").visible and
		game.art.SILHOUETTE.next_pass == null,"Reset only visible options")

func desktop_tabs():
	check(labels().contains("← / →   Volume"),"Desktop volume shortcut")
	tap(menu.tab_rect(menu.GRAPHICS))
	tap(menu.row(menu.GRAPHICS,0))
	check(game.settings.values.quality == 0 and labels().contains("HIGH"),"Desktop graphics presets")
	tap(menu.tab_rect(menu.ACCESS))
	tap(menu.row(menu.ACCESS,3))
	check(labels().contains("Ground Indicators") and game.hero.get_node("FootRing").visible,"Mouse toggle shows the ring")
	var last = menu.row(menu.ACCESS,5)
	check(last.end.y < menu.DONE.position.y,"Crosshair stays above the footer")
	check(not labels().contains("Vibration"),"No vibration setting on desktop")
	game.settings.values.vibration = false
	tap(last)
	check(game.settings.values.reticle and labels().contains("Bold crosshair"),"Desktop crosshair")
	check(not game.settings.values.vibration,"Desktop leaves the phone's vibration setting alone")
	tap(menu.tab_rect(menu.CONTROLS))
	tap(menu.row(menu.CONTROLS,1))
	check(menu.capture and labels().contains("Press a key or mouse button"),"Desktop capture")
	var event = InputEventKey.new()
	event.keycode = KEY_J
	event.pressed = true
	root.push_input(event,true)
	check(game.settings.bindings.keys.back == KEY_J,"Desktop rebind")
	tap(menu.RESET)
	check(labels().contains("Enter to confirm"),"Desktop tab reset prompt")
	tap(menu.DONE)
	check(game.settings.bindings.keys.back == KEY_S,"Desktop controls reset")
