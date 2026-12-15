extends SceneTree

class Sample:
	extends "res://hud.gd"
	var captions = []
	var render: Callable

	func _process(_dt):
		pass

	func _draw():
		render.call(self)

	func label(text,pos,px,tint := PAPER,border := 4,face = font):
		captions.append(text)
		super.label(text,pos,px,tint,border,face)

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
	check(h.captions.has("222") and "37" in " ".join(h.captions),"Ammo and kills")
	check(not u.take_fire() and not u.rects.has("quick1"),"No delayed shot from before pickup")
	press(r,u.rects.slot4.get_center())
	check(r.s.siege.slot==3 and not u.take_fire(),"Click selects without firing")
	press(r,Vector2(320,400))
	press(r,Vector2(320,400),false)
	check(u.take_fire() and not u.take_fire(),"Short click fires exactly once")
	r.game.settings.bindings.keys.attack = KEY_J
	press(r,KEY_J)
	check(u.take_fire() and u.take_fire(),"Remapped attack holds")
	press(r,KEY_ESCAPE)
	press(r,KEY_2)
	check(r.panel=="pause" and r.s.siege.slot==3 and not u.take_fire(),"Pause clears holds and blocks switching")
	r.act("continue")
	r.s.countdown = 0.0
	for safe in [Rect2(64,20,1332,654),Rect2(0,0,1220,720),Rect2(10,20,720,1180)]:
		r.game.touch = {safe=safe}
		h.size = safe.end
		u.draw(h,r)
		check("Board the helicopter!" in " ".join(h.captions) and u.rects.has("use"),"Boarding prompt and Use button")
		for a in u.rects:
			check(safe.encloses(u.rects[a]),a+" in safe area")
			for b in u.rects:
				if a!=b:
					check(not u.rects[a].intersects(u.rects[b]),a+" clear of "+b)
		press(r,1,true,u.rects.stick.get_center()+Vector2(55,0))
		press(r,2,true,u.rects.fire.get_center())
		press(r,3,true,u.rects.slot2.get_center())
		check(u.motion.x>0 and u.fire and u.take_fire() and r.s.siege.slot==1,"Touch move, hold fire and switch")
		press(r,2,false,Vector2.ONE)
		check(not u.take_fire() and u.motion.x>0,"Release outside fire button")
	for panel in ["lost","results"]:
		r.show_panel(panel)
		h.captions.clear()
		u.draw(h,r)
		check("Zombies killed    37" in h.captions,"Final count: "+panel)
	drawn = true
