extends RefCounted

var rects: Dictionary[String,Rect2] = {}
var stick = preload("res://mobile/touch_hud.gd").new()
var motion: Vector2:
	get: return stick.arrows
var sprint: bool:
	get: return runner != -1
var runner := -1
var thrower := -1
var auto_held := false
var auto: bool:
	get: return auto_held or (stick.assisted and stick.aim==Vector2.ZERO)
var fire_held := false
var fire_pending := false
var fire: bool:
	get: return fire_held or auto or stick.aim!=Vector2.ZERO
var pointer := Vector2.ZERO
var drag_from := Vector2.ZERO
var drag_started := false
var storage := false
var selected := ""
var page := 0

func reset():
	stick.reset()
	stick.rects.clear()
	runner = -1
	thrower = -1
	auto_held = false
	fire_held = false
	fire_pending = false
	rects.clear()
	storage = false
	selected = ""
	page = 0

# Preserve a tap that began and ended between physics ticks.
func take_fire() -> bool:
	var active = fire or fire_pending
	fire_pending = false
	return active

func _armed(r):
	return r.panel == "play" and r.s.has("siege") and r.s.siege.armed and r.aim_item == ""

func aim_point(r,height := 0.0) -> Vector2:
	var cam = r.game.camera
	var ground = Plane(Vector3.UP,r.game.hero.position.y+height)
	var hit = ground.intersects_ray(cam.project_ray_origin(pointer),cam.project_ray_normal(pointer))
	var p = hit if hit != null else r.game.hero.position
	return Vector2(p.x,p.z)

func _hit(point) -> String:
	for name in rects:
		if rects[name].has_point(point):
			return name
	return ""

func _invoke(r,action):
	match action:
		"": return
		"slot1","slot2","slot3","slot4":
			if _armed(r):
				r.s.siege.slot = int(action.right(1))-1
		"fire":
			fire_held = true
			fire_pending = true
		"auto": auto_held = true
		"storage":
			storage = not storage
			selected = ""
			page = 0
		"prev","next": page += 1 if action == "next" else -1
		"cancel":
			thrower = -1
			r.act("cancel")
		_:
			if action.begins_with("pick:"):
				selected = action.trim_prefix("pick:")
			else:
				r.act(action)

func _key(r,e) -> String:
	var keys = r.game.settings.bindings
	var key = e.keycode if e is InputEventKey else KEY_NONE
	var enter = key in [KEY_ENTER,KEY_KP_ENTER]
	var esc = key == KEY_ESCAPE
	if keys.matches("mute",e):
		return "mute"
	match r.panel:
		"menu":
			if key == KEY_N: return "normal"
			if key == KEY_H: return "hard"
			if key == KEY_J: return "profile"
			if key == KEY_V: return "wardrobe"
			if key == KEY_R and r.has_save: return "resume"
			if esc: return "title"
			if keys.matches("interact",e): return "station"
			if enter:
				if r.home.nearby(r.game.hero): return "station"
				return "resume" if r.has_save else "normal"
		"profile","wardrobe":
			if esc or enter: return "menu"
			if r.panel=="wardrobe" and key in [KEY_LEFT,KEY_RIGHT]: return "outfit"
		"replace":
			if esc: return "menu"
		"briefing":
			if esc or enter: return "continue"
		"pause":
			if esc or enter or keys.matches("pause",e): return "continue"
		"lost","results":
			if esc: return "title"
			if enter: return "retry" if r.panel == "lost" else "menu"
		"bag","map","search":
			if esc or enter or keys.matches("pause",e): return "continue"
			if r.panel == "search" and keys.matches("interact",e): return "continue"
			if key == KEY_B: return "continue" if r.panel == "bag" else "bag"
			if key == KEY_TAB: return "continue" if r.panel == "map" else "map"
			if r.panel == "bag" and key == KEY_R: return "transmit"
		"play":
			if esc and r.aim_item != "": return "cancel"
			if esc or keys.matches("pause",e): return "pause"
			if keys.matches("interact",e): return "use"
			if r.s.has("siege") and r.aim_item == "":
				if r.s.siege.armed and keys.matches("auto",e): return "auto"
				if r.s.siege.armed and keys.matches("attack",e): return "fire"
				for slot in ["slot1","slot2","slot3","slot4"]:
					if keys.matches(slot,e): return slot
			if keys.matches("slot1",e): return "quick1"
			if keys.matches("slot2",e): return "quick2"
			return {KEY_B:"bag", KEY_TAB:"map", KEY_C:"crouch", KEY_Q:"distract",
				KEY_F:"light", KEY_R:"transmit"}.get(key,"")
	return ""

func handle(r,e):
	if e is InputEventScreenTouch or e is InputEventScreenDrag:
		_touch(r,e)
		return
	if (fire_held or auto_held) and (e is InputEventKey or e is InputEventMouseButton) and not e.pressed:
		var press = e.duplicate()
		press.pressed = true
		if r.game.settings.bindings.matches("attack",press):
			fire_held = false
		if r.game.settings.bindings.matches("auto",press):
			auto_held = false
	if e is InputEventKey:
		if e.pressed and not e.echo:
			_invoke(r,_key(r,e))
		return
	if r.game.touch:
		return
	if e is InputEventMouseMotion:
		pointer = e.position
	if not e is InputEventMouseButton or not e.pressed:
		return
	pointer = e.position
	if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		var up = e.button_index == MOUSE_BUTTON_WHEEL_UP
		if r.panel == "play":
			r.act("zoom_in" if up else "zoom_out")
		elif rects.has("prev" if up else "next"):
			_invoke(r,"prev" if up else "next")
		return
	var button = _hit(pointer)
	if e.button_index == MOUSE_BUTTON_LEFT and button:
		_invoke(r,button)
	elif button and _armed(r):
		return
	elif r.aim_item != "" and e.button_index == MOUSE_BUTTON_LEFT:
		r.actions.toss(r,aim_point(r))
	elif r.aim_item != "" and e.button_index == MOUSE_BUTTON_RIGHT:
		_invoke(r,"cancel")
	else:
		_invoke(r,_key(r,e))

func _touch(r,e):
	if e is InputEventScreenDrag:
		stick.handle(e)
		if thrower == e.index:
			pointer = e.position
			drag_started = drag_started or pointer.distance_to(drag_from) > 16
		return
	if not e.pressed or e.canceled:
		stick.handle(e)
		if runner == e.index:
			runner = -1
		if thrower == e.index:
			thrower = -1
			pointer = e.position
			if e.canceled or _hit(pointer) == "cancel":
				_invoke(r,"cancel")
			elif drag_started:
				r.actions.toss(r,aim_point(r))
		return
	var action = _hit(e.position)
	if action == "stick" or (action in ["aim","auto"] and _armed(r)):
		stick.rects[action] = rects[action]
		stick.handle(e)
	elif action == "sprint":
		if runner < 0:
			runner = e.index
	else:
		_invoke(r,action)
		if r.aim_item != "" and thrower == -1 and (action == "" or action == "distract"):
			thrower = e.index
			pointer = e.position
			drag_from = pointer
			drag_started = action == ""
