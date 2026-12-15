extends SceneTree

var game

func _initialize():
	run.call_deferred()

func press(i,pos):
	var e = InputEventScreenTouch.new()
	e.position = pos
	e.index = i
	e.pressed = true
	game._unhandled_input(e)

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.touch = load("res://mobile/touch_hud.gd").new()
	game.touch.sync(game)
	press(0,game.hud.survival_button().get_center())
	var r = game.survival
	r.begin(false,20)
	r.act("continue")
	r.act("use")
	r.act("take:4")
	r.act("continue")
	var u = r.ui
	u.rects.stick = Rect2(0,0,180,180)
	u.rects.sprint = Rect2(790,300,100,100)
	u.rects.distract = Rect2(600,300,100,100)
	press(1,Vector2(167,90))
	press(2,Vector2(840,350))
	r.tick(.01)
	var sprinting = u.sprint and u.motion.x > .7 and r.s.running
	press(3,Vector2(650,350))
	r.tick(.01)
	var moving = u.sprint and u.motion.x > .7 and r.s.running and r.aim_item == "Bottle"
	print("Touch sprint before Distract: ",sprinting,", with Distract: ",moving,", aiming: ",r.aim_item)
	r.interrupt()
	var stopped = not u.sprint and u.motion == Vector2.ZERO and r.aim_item == "" and r.panel == "pause"
	game.queue_free()
	await process_frame
	quit(0 if sprinting and moving and stopped else 1)
