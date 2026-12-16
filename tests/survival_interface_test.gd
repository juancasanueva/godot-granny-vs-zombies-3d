extends SceneTree

class House:
	var stations = {}

	func nearby(_hero):
		return ""

class Run:
	var panel = "play"
	var home = House.new()
	var journal = {profile={best=0,extractions=0,longest=0,badges={},kinds={},outfit="Nightfall"}}
	var game = {touch=null,hero=null,muted=false,settings={bindings=preload("res://bindings.gd").new()}}
	var aim_item = ""
	var has_save = false
	var actions = []
	var message_left = 0.0
	var source = "home"
	var town = {sites={home={title="Pantry"}}}
	var kit = {RESTORES={"Water bottle":["thirst",40]},EFFECTS={"Water bottle":"+40 thirst"},PROTECTED=[]}
	var s = {health=100,hunger=100,thirst=100,stamina=100,time=0,bag={},gear={},
		lit=false,countdown=-1,exhausted=false,thunder=0,quick=["",""],crouch=false,contact=false,
		bag_name="Granny's Handbag",slots=6,refuge="",drops={},loot={home=["Water bottle"]}}

	func act(action):
		actions.append(action)

	func target():
		return {kind="window",title="Open window"}

	func objective():
		return "Call rescue"

class Sample:
	extends "res://hud.gd"
	var render: Callable
	var captions = []
	var health_layers = []

	func pill(rect,color,radius):
		if rect.position == Vector2(68,35) and rect.size.y == 26:
			health_layers.append([rect.size,color])
		super.pill(rect,color,radius)

	func label(text,pos,px,tint := PAPER,border := 4,face = font):
		captions.append(text)
		super.label(text,pos,px,tint,border,face)

	func _process(_dt):
		pass

	func _draw():
		render.call(self)

var failed = false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func press(ui, r, code):
	var key = InputEventKey.new()
	key.pressed = true
	key.keycode = code
	ui.handle(r,key)
	key.echo = true
	ui.handle(r,key)

func finger(ui, r, id, point, down := true):
	var tap = InputEventScreenTouch.new()
	tap.index = id
	tap.position = point
	tap.pressed = down
	ui.handle(r,tap)

func check_pictures(bag):
	if not bag.has_method("icon_region"):
		check(false,"Inventory needs an illustration for every item")
		return
	var atlas = Rect2(Vector2.ZERO,bag.ART.get_size())
	var regions = []
	for item in preload("res://survival/supplies.gd").EFFECTS.keys()+["Granny's Handbag"]:
		var region = bag.icon_region(item)
		check(region.has_area() and atlas.encloses(region) and region not in regions,
			"Distinct inventory illustration for "+item)
		regions.append(region)

func _initialize():
	var script = load("res://survival/interface.gd")
	if not script or not script.can_instantiate():
		quit(1)
		return
	var ui = script.new()
	check_pictures(ui.bag)
	var r = Run.new()
	for key in [KEY_SPACE, KEY_3, KEY_E, KEY_C, KEY_F, KEY_B, KEY_TAB, KEY_Q, KEY_R, KEY_1, KEY_2, KEY_M, KEY_ESCAPE]:
		press(ui,r,key)
	check(r.actions == ["use","crouch","light","bag","map","distract","transmit","quick1","quick2","mute","pause"],
		"Survival only routes its bindings, once per press")
	r.actions.clear()
	r.game.settings.bindings.keys.interact = KEY_G
	press(ui,r,KEY_E)
	press(ui,r,KEY_G)
	r.aim_item = "Stone"
	press(ui,r,KEY_ESCAPE)
	r.aim_item = ""
	r.panel = "bag"
	press(ui,r,KEY_G)
	press(ui,r,KEY_B)
	check(r.actions == ["use","cancel","continue"], "Custom Use, throw cancellation and modal close")
	r.panel = "play"
	r.actions.clear()
	r.game.touch = true
	ui.rects.stick = Rect2(30,430,200,200)
	ui.rects.sprint = Rect2(900,480,120,100)
	ui.rects.use = Rect2(1060,480,120,100)
	finger(ui,r,1,Vector2(130,432))
	finger(ui,r,2,ui.rects.sprint.get_center())
	finger(ui,r,3,ui.rects.use.get_center())
	finger(ui,r,3,Vector2.ZERO,false)
	var click = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = ui.rects.use.get_center()
	click.pressed = true
	ui.handle(r,click)
	check(ui.motion.y < -0.9 and ui.sprint and r.actions == ["use"],"Move, sprint and Use together without emulated mouse")
	ui.reset()
	check(ui.motion == Vector2.ZERO and not ui.sprint and not ui.rects, "A transition forgets all holds and targets")
	var hud = Sample.new()
	hud.game = r.game
	var play = preload("res://mobile/touch_controls.gd").new()
	hud.render = func(h):
		r.panel = "play"
		r.s.bag = {"Flashlight":1}
		r.s.charge = 0.0
		for safe in [Rect2(64,20,1332,654),Rect2(0,0,1220,720),Rect2(0,0,720,1180),Rect2(0,0,1280,720)]:
			r.game.touch = {safe=safe} if safe.size.x != 1280 else null
			h.size = safe.end
			r.panel = "menu"
			h.captions.clear()
			ui.draw(h,r)
			check(h.captions.has("BACK" if r.game.touch else "BACK esc") and ui.rects.has("title"),
				"House Back button shows the Escape shortcut only on desktop")
			r.panel = "profile"
			h.captions.clear()
			ui.draw(h,r)
			check("Back to house" in h.captions and ui.rects.has("menu")
				and not ui.rects.has("wardrobe") and "Wardrobe" not in " ".join(h.captions),
				"Field Journal keeps Back to house without a Wardrobe button")
			r.panel = "play"
			for hp in [100.0,30.5,30.0,0.0]:
				r.s.health = hp
				h.health_layers.clear()
				ui.draw(h,r)
				var expected = [[Vector2(241,26),Color("62221e")]]
				if hp > 0:
					expected.append([Vector2(241.0*hp/100.0,26),h.RED if hp <= 30 else Color("6ab534")])
				check(h.health_layers == expected,"Play health bar at %s HP" % hp)
			r.s.health = 100.0
			h.captions.clear()
			ui.draw(h,r)
			check("Health  100" not in h.captions and "Hunger  100" in h.captions
				and "Thirst  100" in h.captions and "Stamina  100" in h.captions,
				"Only the old health meter is replaced")
			check(h.captions.has("Light" if r.game.touch else "F  Light") and not "%" in " ".join(h.captions),
				"Show a flashlight toggle instead of a charge percentage")
			if r.game.touch:
				play.layout(safe,"play",0)
				check(ui.rects.get("pause")==play.rects.pause,"Use Play's top-right pause target on touch")
				r.actions.clear()
				finger(ui,r,4,play.rects.pause.get_center())
				finger(ui,r,4,play.rects.pause.get_center(),false)
				check(r.actions==["pause"],"Tapping the pause icon pauses exactly once")
			else:
				check(not ui.rects.has("pause"),"No desktop pause button or invisible click target")
				r.actions.clear()
				press(ui,r,KEY_ESCAPE)
				check(r.actions==["pause"],"Escape still pauses on desktop")
			for a in ui.rects:
				check(safe.encloses(ui.rects[a]),a+" in safe area")
				for b in ui.rects:
					if a != b:
						check(not ui.rects[a].intersects(ui.rects[b]),a+" clear of "+b)
		check(ui.rects.has("break"),"Nearby window offers break")
		r.s.bag = {"Water bottle":1,"Bottle":1,"Radio":1,"Stone":1,"Apple":1,"Flashlight":1}
		r.panel = "search"
		ui.draw(h,r)
		check(ui.rects.has("consume:0") and ui.rects.has("take:0"),"Direct consumption remains visible when full")
		r.panel = "bag"
		r.s.refuge = "safe_1"
		ui.draw(h,r)
		for action in ["store","drop","item","quick1","quick2"]:
			check(ui.rects.has(action+":Water bottle"),action+" available for the selected stack")
		r.game.touch = {safe=Rect2(16,28,720,1080)}
		h.size = r.game.touch.safe.end
		r.s.bag.Apple = 3
		r.s.slots = 15
		r.s.bag_name = "Expedition Backpack"
		for item in ["Medicine","Canned food","Soda","First aid kit"]:
			r.s.bag[item] = 1
		r.s.quick = ["Apple","Soda"]
		r.s.gear = {"Map":true,"Shop key":true,"Portable radio":true,"Radio battery":true}
		h.captions.clear()
		ui.draw(h,r)
		check("Apple" in h.captions and "×3" in h.captions,"Illustrated slots keep names and stack counts")
		finger(ui,r,1,ui.rects["pick:Apple"].get_center())
		ui.draw(h,r)
		check(ui.rects.has("item:Apple"),"Tapping an illustrated item selects its actions")
		finger(ui,r,1,ui.rects.next.get_center())
		ui.draw(h,r)
		check(ui.rects.has("item:First aid kit") and ui.rects.has("prev"),"Large backpacks page to remaining items")
		r.s.stash = {"Bandage":2}
		finger(ui,r,1,ui.rects.storage.get_center())
		ui.draw(h,r)
		check(ui.rects.has("withdraw:Bandage"),"Refuge storage still selects a stack for withdrawal")
		for key in ui.rects:
			check(r.game.touch.safe.encloses(ui.rects[key]),"Storage control inside safe area: "+key)
	root.add_child(hud)
	finish.call_deferred(ui)

func finish(ui):
	await process_frame
	await process_frame
	check(ui.rects.has("continue"),"The bag has an exit")
	print("Survival interface: ","FAILED" if failed else "OK")
	quit(int(failed))
