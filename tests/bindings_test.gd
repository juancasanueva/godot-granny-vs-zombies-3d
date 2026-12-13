extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func key(code, physical = KEY_NONE):
	var event = InputEventKey.new()
	event.keycode = code
	event.physical_keycode = physical
	event.pressed = true
	return event

func mouse(button):
	var event = InputEventMouseButton.new()
	event.button_index = button
	event.pressed = true
	return event

func send(event, pressed):
	event.pressed = pressed
	Input.parse_input_event(event.duplicate())
	Input.flush_buffered_events()

func run():
	var model = load("res://bindings.gd")
	if not model:
		quit(1)
		return
	var controls = model.new()
	var defaults = {
		"forward": KEY_W, "back": KEY_S, "left": KEY_A, "right": KEY_D,
		"attack": -MOUSE_BUTTON_LEFT, "auto": KEY_SPACE, "interact": KEY_E,
		"burst": -MOUSE_BUTTON_RIGHT, "slot1": KEY_1, "slot2": KEY_2,
		"slot3": KEY_3, "slot4": KEY_4, "pause": KEY_P, "mute": KEY_M,
	}
	check(controls.keys == defaults, "Default controls preserve existing gameplay")
	check(controls.label("attack") == "LMB" and controls.label("auto") == "Space", "Default hints")
	for code in [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_LEFT, KEY_DOWN, KEY_RIGHT, KEY_UP, KEY_F1, KEY_TAB]:
		check(controls.assign("pause", key(code)) != "", "Keep menu navigation available")
	check(controls.assign("slot1", mouse(MOUSE_BUTTON_WHEEL_UP)) != "", "The wheel remains available for zoom")
	check(controls.keys == defaults, "Rejected binds cannot change the layout")

	var azerty_m = key(KEY_M, KEY_SEMICOLON)
	var comma = key(KEY_COMMA, KEY_M)
	check(controls.assign("mute", comma) == "", "Bind mute to AZERTY comma")
	check(controls.matches("mute", comma) and not controls.matches("mute", azerty_m), "Explicit mute honors physical M")
	controls.assign("pause", azerty_m)
	check(controls.matches("pause", azerty_m) and controls.matches("mute", comma), "Logical M does not steal a custom mute")
	controls.reset()
	check(controls.matches("mute", azerty_m) and not controls.matches("mute", comma), "Reset restores logical mute")
	check(controls.assign("pause", azerty_m) == "", "Bind the key labeled M")
	check(controls.matches("pause", azerty_m) and controls.matches("mute", key(KEY_P)), "Swap logical M without stealing pause")
	controls.assign("mute", key(KEY_Z, KEY_W))
	check(controls.matches("mute", key(KEY_W)) and not controls.matches("mute", azerty_m), "Custom mute follows the physical key")
	controls.reset()

	var press = key(KEY_Z, KEY_W)
	check(controls.assign("interact", press) == "", "Bind a physical key")
	check(controls.matches("interact", key(KEY_W)) and controls.matches("forward", key(KEY_E)), "Conflicts swap")
	check(not controls.matches("interact", key(KEY_Z)) and controls.matches("interact", press), "Physical position takes precedence")
	press.echo = true
	check(not controls.matches("interact", press), "Ignore held-key repeats")
	press.echo = false
	press.pressed = false
	check(not controls.matches("interact", press), "Ignore key releases")

	var side = mouse(MOUSE_BUTTON_XBUTTON1)
	check(controls.assign("right", side) == "" and controls.matches("right", side), "Bind a side button")
	check(controls.label("right") == "Mouse 4" and controls.label("forward") == "E", "Hints follow swaps and rebinds")
	var forward = key(KEY_E, KEY_E)
	send(forward, true)
	send(side, true)
	check(controls.movement() == Vector2(1, -1), "Movement polls held keyboard and mouse controls")
	send(side, false)
	send(forward, false)
	check(controls.movement() == Vector2.ZERO and not controls.matches("right", side), "Releasing stops movement")
	var space = key(KEY_SPACE)
	send(space, true)
	check(controls.held("auto"), "Logical-only input works headlessly")
	send(space, false)

	var saved = controls.keys.duplicate()
	controls.reset()
	check(controls.keys == defaults, "Reset restores defaults")
	controls.restore(saved)
	check(controls.keys == saved and controls.matches("forward", key(KEY_E)), "Saved remaps round trip")
	for bad in [KEY_W, KEY_ESCAPE, KEY_NONE, -MOUSE_BUTTON_WHEEL_DOWN, 999999999, "X", "a".unicode_at(0)]:
		controls.restore({"interact": bad})
		check(controls.keys == defaults, "Invalid or duplicate saved bindings fall back safely")
	print("Gameplay bindings: ", "FAILED" if failed else "passed")
	quit(int(failed))
