extends SceneTree

class Run:
	var panel = "pause"
	var game = {mode="survival",touch=null,muted=false,settings={bindings=preload("res://bindings.gd").new()}}
	var s = {health=97,hunger=68,thirst=42,stamina=83,time=129,hard=false}
	var aim_item = ""
	var message_left = 3.4
	var message = "Save failed. Your journey is still open."
	var actions = []

	func act(action):
		actions.append(action)

	func objective():
		return "Call rescue  •  Police, tower or portable radio"

class Sample:
	extends "res://hud.gd"
	var render: Callable
	var captions = {}

	func _process(_dt):
		pass

	func _draw():
		render.call(self)

	func label(text,pos,px,tint := PAPER,border := 4,face = font):
		captions[text] = [pos,px,tint,border,face]
		super.label(text,pos,px,tint,border,face)

var failed = false
var drawn = false

func check(ok,rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	var ui = preload("res://survival/interface.gd").new()
	var r = Run.new()
	r.game.settings.bindings.keys.pause = KEY_L
	r.game.settings.bindings.keys.interact = KEY_G
	var hud = Sample.new()
	hud.game = r.game
	hud.render = func(h):
		for area in [Rect2(0,0,1280,720),Rect2(0,0,1280,1220),Rect2(66,20,1234,644),Rect2(14,32,685,1120)]:
			var mobile = area.position != Vector2.ZERO
			r.game.touch = {safe=area} if mobile else null
			r.s.hard = mobile
			h.size = area.end
			h.captions.clear()
			ui.draw(h,r)
			check(h.captions.get("PAUSED") == [h.size/2-Vector2(0,118),74,h.LIME,9,h.heavy],"Play heading")
			check(h.captions.has("RESUME") and h.captions.has("SAVE & QUIT"),"Play-style actions")
			check(h.captions.has(r.objective()) and h.captions.has(r.message),"Objective and save error")
			var captions = " ".join(h.captions.keys())
			check("02:09" in captions and ("Hardcore" if mobile else "Normal") in captions,"Run summary")
			check(not h.captions.has("G") and not h.captions.has("Move") and "Mouse" not in captions,
				"Pause omits the keyboard and mouse guide")
			check("left stick" not in captions and "Tap Use" not in captions and "Distract" not in captions,
				"Pause omits touch movement and action tips")
			r.s.siege = {}
			h.captions.clear()
			ui.draw(h,r)
			r.s.erase("siege")
			captions = " ".join(h.captions.keys())
			check("Mouse" not in captions and "stick" not in captions and not h.captions.has("G"),
				"Siege pause also omits movement and aiming tips")
			if not mobile:
				check(ui.rects.get("continue") == h.action_rect(),"Resume matches Play")
				check(ui.rects.get("save") == h.back_to_title_button(),"Save replaces Back to title")
			r.actions.clear()
			for action in ["continue","save","mute"]:
				check(ui.rects.has(action),action+" is available")
				if not ui.rects.has(action):
					continue
				var box = ui.rects[action]
				check(area.encloses(box),action+" within safe area")
				for other in ui.rects:
					if other != action:
						check(not box.intersects(ui.rects[other]),action+" clear of "+other)
				var event = InputEventScreenTouch.new() if mobile else InputEventMouseButton.new()
				if not mobile:
					event.button_index = MOUSE_BUTTON_LEFT
				event.position = box.get_center()
				event.pressed = true
				ui.handle(r,event)
			check(r.actions == ["continue","save","mute"],"Pause routes each tap or click once")
		drawn = true
	root.add_child(hud)
	finish.call_deferred(ui,r)

func finish(ui,r):
	await process_frame
	await process_frame
	check(drawn,"Pause rendered")
	r.actions.clear()
	for code in [KEY_ESCAPE,KEY_ENTER,KEY_L,KEY_P,KEY_M]:
		var event = InputEventKey.new()
		event.pressed = true
		event.keycode = code
		ui.handle(r,event)
	check(r.actions == ["continue","continue","continue","mute"],"Existing pause shortcuts")
	print("Survival pause: ","FAILED" if failed else "OK")
	quit(int(failed))
