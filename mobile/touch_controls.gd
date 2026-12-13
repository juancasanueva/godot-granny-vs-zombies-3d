extends RefCounted

# Rects and event positions share logical viewport coordinates.
var rects: Dictionary[String, Rect2] = {}
var arrows := Vector2.ZERO
var assisted: bool:
	get: return _auto_id != -1

var _stick_id := -1
var _auto_id := -1
var _safe := Rect2()
var _mode := ""
var _slots := 0

func reset() -> void:
	_stick_id = -1
	_auto_id = -1
	arrows = Vector2.ZERO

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
	_button("auto", hand, 176 * scale)
	_button("interact", hand - Vector2(0, 170) * scale, 108 * scale)
	_button("burst", hand - Vector2(164, 20) * scale, 108 * scale)
	_button("pause", Vector2(safe.end.x, safe.position.y) + Vector2(-72, 72) * scale, 96 * scale)
	var row := Vector2(safe.get_center().x, safe.end.y) - Vector2(36, 78) * scale
	for i in slots:
		var offset := (i - (slots - 1) * 0.5) * 112 * scale
		_button("slot%d" % (i + 1), row + Vector2(offset, 0), 96 * scale)

func _button(action: String, center: Vector2, width: float) -> void:
	var size := Vector2.ONE * width
	rects[action] = Rect2(center - size / 2, size)

func _move(point: Vector2) -> void:
	var stick := rects["stick"]
	var delta := (point - stick.get_center()) / (stick.size.x * 0.5)
	var strength := clampf((delta.length() - 0.12) / 0.88, 0.0, 1.0)
	arrows = delta.normalized() * strength

# Only presses return a hit. Poll arrows and assisted independently each tick.
func handle(event: InputEvent) -> String:
	if event is InputEventScreenDrag:
		if event.index == _stick_id:
			_move(event.position)
		return ""
	if not event is InputEventScreenTouch:
		return ""
	if event.canceled or not event.pressed:
		if event.index == _stick_id:
			_stick_id = -1
			arrows = Vector2.ZERO
		if event.index == _auto_id:
			_auto_id = -1
		return ""

	for action in rects:
		if not rects[action].has_point(event.position):
			continue
		if action == "stick" and _stick_id == -1:
			_stick_id = event.index
			_move(event.position)
		elif action == "auto" and _auto_id == -1:
			_auto_id = event.index
		return action
	return ""
