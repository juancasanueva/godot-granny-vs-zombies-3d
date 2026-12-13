extends SceneTree

const SAFE := Rect2(80, 12, 1320, 670)
var controls
var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func touch(id, point, down := true, canceled := false):
	var event := InputEventScreenTouch.new()
	event.index = id
	event.position = point
	event.pressed = down
	event.canceled = canceled
	return controls.handle(event)

func drag(id, point):
	var event := InputEventScreenDrag.new()
	event.index = id
	event.position = point
	return controls.handle(event)

func geometry():
	for safe in [SAFE, Rect2(64, 20, 1480, 630), Rect2(0, 0, 1280, 960)]:
		controls.layout(safe, "play", 4)
		check(controls.rects.size() == 9, "Play has two holds, four slots and three actions")
		for action in controls.rects:
			var rect: Rect2 = controls.rects[action]
			check(safe.encloses(rect), action + " stays inside safe area")
			check(rect.size.x >= 90 and rect.size.y >= 90, action + " fits a thumb")
			for other in controls.rects:
				if action != other:
					check(not rect.intersects(controls.rects[other]), action + " clear of " + other)
		check(controls.rects.stick.end.x < safe.get_center().x, "Left thumb moves")
		check(controls.rects.auto.position.x > safe.get_center().x, "Right thumb assists")

func holds():
	controls.layout(SAFE, "play", 4)
	var stick: Rect2 = controls.rects.stick
	var center := stick.get_center()
	var right: Vector2 = controls.rects.auto.get_center()
	touch(7, center + Vector2(2, 1))
	check(controls.arrows == Vector2.ZERO, "Stick center has a dead zone")
	drag(7, center + Vector2.UP * stick.size.y * 0.25)
	check(controls.arrows.x == 0 and controls.arrows.y < 0 and controls.arrows.y > -1, "Analog up")
	touch(2, right)
	controls.layout(SAFE, "play", 4)
	drag(7, center + Vector2(400, 400))
	drag(2, center)
	touch(3, center)
	drag(3, center + Vector2.LEFT * 100)
	touch(3, right, false)
	touch(9, right)
	touch(9, center, false)
	check(controls.arrows.is_equal_approx(Vector2.ONE.normalized()) and controls.assisted,
		"Two fingers keep their controls across redraws, out-of-bounds drags and extra fingers")
	touch(2, center, false, true)
	check(not controls.assisted and controls.arrows != Vector2.ZERO, "Cancel only the right hold")
	touch(2, right)
	touch(7, right, false)
	check(controls.assisted and controls.arrows == Vector2.ZERO, "Release only the stick")
	touch(7, center + Vector2.LEFT * 50)
	check(controls.arrows.x < 0, "A new stick press moves immediately")
	touch(7, center, false, true)
	touch(2, center, false)
	check(not controls.assisted and controls.arrows == Vector2.ZERO, "Stick cancel and assist release")
	touch(1, center + Vector2.DOWN * 60)
	touch(0, right)
	controls.reset()
	drag(1, right)
	check(not controls.assisted and controls.arrows == Vector2.ZERO, "Reset drops both owners and stale drag")
	touch(5, center + Vector2.DOWN * 60)
	touch(4, right)
	check(controls.assisted and controls.arrows.y > 0, "New fingers work after reset")
	controls.layout(SAFE, "depot", 1)
	check(not controls.assisted and controls.arrows == Vector2.ZERO, "Changing mode clears holds")

func actions():
	controls.layout(SAFE, "play", 4)
	touch(5, controls.rects.stick.get_center() + Vector2.DOWN * 60)
	touch(4, controls.rects.auto.get_center())
	for action in ["interact", "burst", "slot1", "slot2", "slot3", "slot4", "pause"]:
		var point: Vector2 = controls.rects[action].get_center()
		check(touch(8, point) == action, action + " fires on press")
		check(drag(8, point) == "" and touch(8, point, false) == "", action + " fires once")
	check(touch(8, SAFE.get_center()) == "", "No action between controls")
	check(controls.handle(InputEventMouseButton.new()) == "", "Ignore desktop input")
	check(controls.assisted and controls.arrows.y > 0, "Extra taps don't disturb holds")
	controls.layout(SAFE, "depot", 1)
	check(controls.rects.size() == 2 and controls.rects.has("stick"), "No wave controls in depot")
	check(touch(0, controls.rects.interact.get_center()) == "interact", "Depot context action")
	controls.layout(SAFE, "play", 1)
	check(controls.rects.has("slot1") and not controls.rects.has("slot2"), "Only equipped slots")
	controls.layout(SAFE, "pause", 1)
	check(controls.rects.is_empty(), "No gameplay controls behind menus")

func _initialize():
	var model = load("res://mobile/touch_controls.gd")
	if not model:
		quit(1)
		return
	controls = model.new()
	geometry()
	holds()
	actions()
	print("Touch controls: ", "FAILED" if failed else "passed")
	quit(int(failed))
