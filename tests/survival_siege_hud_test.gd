extends SceneTree

class Sample:
	extends "res://hud.gd"
	var captions = []
	var gear = {}
	var render: Callable

	func _process(_dt):
		pass

	func _draw():
		render.call(self)

	func label(text,pos,px,tint := PAPER,border := 4,face = font):
		captions.append(text)
		super.label(text,pos,px,tint,border,face)

	func icon(id,at,width,angle := 0.24):
		gear[id] = {at=at,width=width,angle=angle,offset=-width/2}

var failed = false
var drawn = false

func _initialize():
	run.call_deferred()

func check(ok,rule):
	if not ok:
		push_error(rule)
		failed = true

func press(r,input,down := true,point := Vector2.ZERO):
	var e
	if input is Vector2:
		e = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = input
	elif point:
		e = InputEventScreenTouch.new()
		e.index = input
		e.position = point
	else:
		e = InputEventKey.new()
		e.keycode = input
	e.pressed = down
	r.event(e)

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game._enter_survival()
	var r = game.survival
	r.begin(false,20)
	r.act("continue")
	game.hud.hide()
	var hud = Sample.new()
	hud.game = game
	hud.render = exercise.bind(r)
	root.add_child(hud)
	await process_frame
	await process_frame
	check(drawn,"All siege HUD checks ran")
	game.free()
	hud.free()
	print("Survival siege HUD: ","FAILED" if failed else "OK")
	quit(int(failed))

func exercise(h,r):
	if drawn:
		return
	var u = r.ui
	h.size = Vector2(1280,720)
	var shop = r.game.armory
	var current = shop.current()
	var count = shop.ammo_left(current)
	h.desktop_controls(null,{})
	var unit = "FUEL" if shop.GEAR[current].has("reach") else "AMMO"
	check(h.gear.size()==shop.slots.size() and h.gear[current].at==h.size-Vector2(144,92)
		and h.captions.has("%d %s"%[count,unit] if count else "EMPTY"),"Play still draws its own inventory")
	for id in h.gear:
		check(h.gear[id].offset==(-57 if id==current else -35),"Play selector texture origins remain pixel aligned")
	h.gear.clear()
	h.captions.clear()
	press(r,Vector2(350,400))
	u.draw(h,r)
	check(u.rects.has("quick1") and not u.rects.has("slot1"),"Journey still has quick slots")
	check(not h.captions.has("THE HORDES!"),"No title on the journey")
	r.s.countdown = 90.0
	r.s.siege = {armed=false,slot=0,ammo=[444,333,222,111],kills=37,crate=r.s.pos+Vector2(2,0),fired=-10.}
	u.draw(h,r)
	check(h.captions.has("HOLD OFF") and h.captions.has("THE HORDES!"),"Beacon announcement")
	check("5s" in " ".join(h.captions) and "crate" in " ".join(h.captions),"Five seconds to reach the crate")
	h.captions.clear()
	r.s.countdown = 84.0
	u.draw(h,r)
	check(not h.captions.has("THE HORDES!") and "crate" in " ".join(h.captions),"Clear combat view but keep late pickup directions")
	press(r,KEY_3)
	check(r.s.siege.slot==0,"No gear until pickup")
	r.s.siege.armed = true
	press(r,KEY_3)
	check(r.s.siege.slot==2,"Select third gear by binding")
	h.captions.clear()
	u.draw(h,r)
	check(h.captions.has("222 AMMO") and h.captions.has("3   Pepper Pop") and "37" in " ".join(h.captions),
		"Play's active ammo and bound name alongside the siege kill count")
	check(h.gear.size()==4 and h.gear[5].width==115 and h.gear[5].angle==.38 and h.gear[4].width==70,
		"Play's large active icon and three smaller reserves")
	check(h.gear.has(5) and h.gear[5].at==h.size-Vector2(144,92),"Play's bottom-right anchor")
	for i in 4:
		var id = u.siege.LOADOUT[i]
		check(h.gear.has(id) and u.rects["slot%d"%(i+1)].has_point(h.gear[id].at),"Clickable gear icon")
		check(not u.rects.use.intersects(u.rects["slot%d"%(i+1)]),"Use stays clear of selectors")
	check(not u.take_fire() and not u.rects.has("quick1"),"No delayed shot from before pickup")
	press(r,u.rects.slot4.get_center())
	check(r.s.siege.slot==3 and not u.take_fire(),"Click selects without firing")
	r.s.siege.ammo[3] = 0
	h.captions.clear()
	u.draw(h,r)
	check(h.captions.has("EMPTY") and h.gear.has(6) and h.gear[6].width==115,"Empty active slot follows selection")
	press(r,Vector2(320,400))
	press(r,Vector2(320,400),false)
	check(u.take_fire() and not u.take_fire(),"Short click fires exactly once")
	r.game.settings.bindings.keys.attack = KEY_J
	press(r,KEY_J)
	check(u.take_fire() and u.take_fire(),"Remapped attack holds")
	r.game.settings.bindings.keys.auto = KEY_K
	press(r,KEY_K)
	press(r,KEY_J,false)
	check(u.auto and u.take_fire(),"Releasing manual fire keeps remapped Auto active")
	press(r,KEY_ESCAPE)
	press(r,KEY_2)
	check(r.panel=="pause" and r.s.siege.slot==3 and not u.take_fire(),"Pause clears holds and blocks switching")
	r.act("continue")
	r.s.pos = r.town.sites.board.p
	u.draw(h,r)
	check(not u.rects.has("use"),"No desktop helipad button before landing")
	check(not u.rects.has("pause"),"No pause button on the desktop rooftop")
	var play = preload("res://mobile/touch_controls.gd").new()
	for safe in [Rect2(64,20,1332,654),Rect2(0,0,1220,720),Rect2(10,20,720,1180)]:
		r.game.touch = {safe=safe}
		h.size = safe.end
		r.s.countdown = .01
		h.captions.clear()
		u.draw(h,r)
		play.layout(safe,"play",0)
		check(u.rects.get("pause")==play.rects.pause and not h.captions.has("Pause"),
			"Rooftop uses Play's top-right pause icon instead of a text button")
		check(not u.rects.has("use") and not h.captions.has("Helipad"),"No helipad label or tap area during approach")
		r.s.countdown = 0.0
		h.gear.clear()
		u.draw(h,r)
		for i in 4:
			var box = u.rects["slot%d"%(i+1)]
			var id = u.siege.LOADOUT[i]
			check(box.size.x==box.size.y and h.gear.has(id) and box.has_point(h.gear[id].at)
				and is_equal_approx(h.gear[id].width,box.size.x*.83),"Play touch tile and icon agree at safe-area scale")
		check("Board the helicopter!" in " ".join(h.captions) and h.captions.has("Board") and u.rects.has("use"),
			"Board button becomes available at landing")
		for a in u.rects:
			check(safe.encloses(u.rects[a]),a+" in safe area")
			for b in u.rects:
				if a!=b:
					check(not u.rects[a].intersects(u.rects[b]),a+" clear of "+b)
		press(r,1,true,u.rects.stick.get_center()+Vector2(55,0))
		check(u.rects.has("auto") and u.rects.has("aim"),"Play aiming stick and Auto button")
		if not u.rects.has("aim"):
			continue
		press(r,2,true,u.rects.auto.get_center())
		press(r,3,true,u.rects.slot2.get_center())
		check(u.motion.x>0 and u.fire and u.take_fire() and r.s.siege.slot==1,"Touch move, hold fire and switch")
		press(r,4,true,u.rects.aim.get_center())
		check(u.auto,"Touching the dead zone does not interrupt Auto")
		var drag = InputEventScreenDrag.new()
		drag.index = 4
		drag.position = u.rects.aim.get_center()+Vector2(45,0)
		r.event(drag)
		check(u.stick.aim.x>0 and u.fire and not u.auto,"Right stick overrides Auto while aiming")
		var cancel = InputEventScreenTouch.new()
		cancel.index = 4
		cancel.canceled = true
		r.event(cancel)
		check(u.auto and u.motion.x>0,"Release aim to resume Auto independently")
		press(r,2,false,Vector2.ONE)
		check(not u.take_fire() and u.motion.x>0,"Release outside fire button")
	for panel in ["lost","results"]:
		r.show_panel(panel)
		h.captions.clear()
		u.draw(h,r)
		check("Zombies killed    37" in h.captions,"Final count: "+panel)
	check(shop.current()==current and shop.ammo_left(current)==count,"Switching rooftop slots leaves Play alone")
	drawn = true
