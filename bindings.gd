extends RefCounted

# Keys use physical positions except the original logical M shortcut.
# Mouse buttons use their negative index.
const DEFAULTS = {
	"forward": KEY_W, "back": KEY_S, "left": KEY_A, "right": KEY_D,
	"attack": -MOUSE_BUTTON_LEFT, "auto": KEY_SPACE, "interact": KEY_E,
	"burst": -MOUSE_BUTTON_RIGHT, "slot1": KEY_1, "slot2": KEY_2,
	"slot3": KEY_3, "slot4": KEY_4, "pause": KEY_P, "mute": KEY_M,
}
const BUTTONS = {
	-MOUSE_BUTTON_LEFT: "LMB", -MOUSE_BUTTON_RIGHT: "RMB", -MOUSE_BUTTON_MIDDLE: "MMB",
	-MOUSE_BUTTON_XBUTTON1: "Mouse 4", -MOUSE_BUTTON_XBUTTON2: "Mouse 5",
}
const RESERVED = [
	KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_F1, KEY_TAB,
]

var keys := DEFAULTS.duplicate()
# An explicit binding can have the same code as the default logical M.
var physical_mute := false

func reset() -> void:
	keys = DEFAULTS.duplicate()
	physical_mute = false

func restore(saved: Dictionary, explicit_mute := false) -> void:
	var layout = {}
	for action in DEFAULTS:
		var code = saved.get(action, DEFAULTS[action])
		if not code is int or not _valid(code) or layout.find_key(code) != null:
			reset()
			return
		layout[action] = code
	keys = layout
	physical_mute = keys.mute != KEY_M or explicit_mute

func _valid(code: int) -> bool:
	if code in RESERVED:
		return false
	# Godot uses uppercase keycodes even without Shift.
	return (
		code in BUTTONS
		or (code >= KEY_SPACE and code <= KEY_QUOTELEFT)
		or (code >= KEY_BRACELEFT and code <= KEY_ASCIITILDE)
		or (code >= KEY_ESCAPE and code <= KEY_F35)
		or (code >= KEY_KP_MULTIPLY and code <= KEY_KP_9)
	)

func _pressed_code(event: InputEvent) -> int:
	if event is InputEventKey and event.pressed and not event.echo:
		return event.physical_keycode if event.physical_keycode else event.keycode
	if event is InputEventMouseButton and event.pressed:
		return -event.button_index
	return KEY_NONE

func assign(action: String, event: InputEvent) -> String:
	if not keys.has(action):
		return "Unknown action"
	var code = _pressed_code(event)
	if code in RESERVED:
		return "Reserved for menus"
	if not _valid(code):
		return "Press a key or mouse button"
	var other = keys.find_key(code)
	# Swapping the key labeled M must also move mute on non-US layouts.
	if other == null and not physical_mute and event is InputEventKey and event.keycode == KEY_M:
		other = "mute"
	if other != null:
		keys[other] = keys[action]
	if action == "mute" or other == "mute":
		physical_mute = true
	keys[action] = code
	return ""

func label(action: String) -> String:
	var code: int = keys[action]
	if code in BUTTONS:
		return BUTTONS[code]
	if action == "mute" and not physical_mute:
		return OS.get_keycode_string(KEY_M)
	if DisplayServer.get_name() != "headless":
		var local = DisplayServer.keyboard_get_keycode_from_physical(code)
		if local != KEY_NONE:
			code = local
	return OS.get_keycode_string(code)

func matches(action: String, event: InputEvent) -> bool:
	if action == "mute" and not physical_mute and event is InputEventKey and event.keycode != KEY_NONE:
		return event.pressed and not event.echo and event.keycode == KEY_M
	return keys[action] == _pressed_code(event)

func held(action: String) -> bool:
	var code: int = keys[action]
	if code < 0:
		return Input.is_mouse_button_pressed(-code)
	# Synthetic headless events may have only a logical keycode.
	return Input.is_physical_key_pressed(code) or (DisplayServer.get_name() == "headless" and Input.is_key_pressed(code))

func movement() -> Vector2:
	return Vector2(
		int(held("right")) - int(held("left")),
		int(held("back")) - int(held("forward")))
