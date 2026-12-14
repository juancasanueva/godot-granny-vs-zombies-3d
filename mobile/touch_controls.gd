extends RefCounted

# Rects and event positions share logical viewport coordinates.
var rects: Dictionary[String, Rect2] = {}
var arrows := Vector2.ZERO
var aim := Vector2.ZERO
var assisted: bool:
	get: return _auto_id != -1

var _stick_id := -1
var _aim_id := -1
var _auto_id := -1
var _safe := Rect2()
var _mode := ""
var _slots := 0

func reset() -> void:
	_stick_id = -1
	_aim_id = -1
	_auto_id = -1
	arrows = Vector2.ZERO
	aim = Vector2.ZERO

# Safe to call before drawing or handling input, even during a drag.
func layout(safe: Rect2, mode: String, slot_count: int) -> void:
	var slots := clampi(slot_count, 0, 4)
	if safe == _safe and mode == _mode and slots == _slots:
		return
	reset()
	rects.clear()
	_safe = safe
	_mode = mode
	_slots = slots
	if mode not in ["play", "depot"] or not safe.has_area():
		return

	# Scale uniformly and anchor the thumb clusters to opposite bottom corners.
	var scale := minf(safe.size.x / 1140.0, safe.size.y / 650.0)
	var left := Vector2(safe.position.x, safe.end.y)
	var hand := safe.end - Vector2(128, 136) * scale
	_button("stick", left + Vector2(144, -144) * scale, 224 * scale)
	if mode == "depot":
		_button("interact", hand, 144 * scale)
		return
	_button("aim", hand, 200 * scale)
	var burst := safe.end - Vector2(304, 66) * scale
	_button("auto", hand - Vector2(0, 170) * scale, 120 * scale)
	_button("interact", burst - Vector2(0, 136) * scale, 108 * scale)
	_button("burst", burst, 108 * scale)
	_button("pause", Vector2(safe.end.x, safe.position.y) + Vector2(-72, 72) * scale, 96 * scale)
	var row := Vector2(safe.get_center().x, safe.end.y) - Vector2(36, 78) * scale
	for i in slots:
		var offset := (i - (slots - 1) * 0.5) * 112 * scale
		_button("slot%d" % (i + 1), row + Vector2(offset, 0), 96 * scale)

func _button(action: String, center: Vector2, width: float) -> void:
	var size := Vector2.ONE * width
	rects[action] = Rect2(center - size / 2, size)

func _deflection(stick: Rect2, point: Vector2) -> Vector2:
	var delta := (point - stick.get_center()) / (stick.size.x * 0.5)
	var strength := clampf((delta.length() - 0.12) / 0.88, 0.0, 1.0)
	return delta.normalized() * strength

# Only presses return a hit. Poll the sticks and Auto independently each tick.
func handle(event: InputEvent) -> String:
	if event is InputEventScreenDrag:
		if event.index == _stick_id:
			arrows = _deflection(rects.stick, event.position)
		elif event.index == _aim_id:
			aim = _deflection(rects.aim, event.position)
		return ""
	if not event is InputEventScreenTouch:
		return ""
	if event.canceled or not event.pressed:
		if event.index == _stick_id:
			_stick_id = -1
			arrows = Vector2.ZERO
		if event.index == _aim_id:
			_aim_id = -1
			aim = Vector2.ZERO
		if event.index == _auto_id:
			_auto_id = -1
		return ""

	for action in rects:
		if not rects[action].has_point(event.position):
			continue
		if action == "stick" and _stick_id == -1:
			_stick_id = event.index
			arrows = _deflection(rects.stick, event.position)
		elif action == "aim" and _aim_id == -1:
			_aim_id = event.index
			aim = _deflection(rects.aim, event.position)
		elif action == "auto" and _auto_id == -1:
			_auto_id = event.index
		return action
	return ""
