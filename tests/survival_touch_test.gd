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
	r.act("continue")
	r.s.contact = true
	r.s.pos = r.town.sites.beacon.p
	r.act("use")
	r.s.pos = r.s.siege.crate
	r.act("use")
	r.s.pos = r.town.sites.board.p
	u.rects.stick = Rect2(0,0,180,180)
	u.rects.aim = Rect2(920,0,180,180)
	press(1,Vector2(90,15))
	press(2,Vector2(1085,90))
	var start = r.s.pos
	r.tick(.02)
	var shots = r.s.siege.shots
	var strafe = shots.size()==1 and shots[0].dir.is_equal_approx(Vector2(game.RIGHT.x,game.RIGHT.z).normalized()) \
		and absf(r.s.pos.direction_to(start).dot(shots[0].dir))<.01
	r.interrupt()
	var released = not u.fire and u.motion.is_zero_approx() and u.stick.aim.is_zero_approx()
	print("Independent rooftop movement and aim: ",strafe,", released on pause: ",released)
	r.act("continue")
	u.rects.auto = Rect2(920,240,120,120)
	press(3,u.rects.auto.get_center())
	var raid = r.s.siege
	var ammo = raid.ammo.duplicate()
	for i in 300:
		r.tick(1.0/60)
		if not raid.mobs.is_empty():
			break
	var waited = u.auto and raid.ammo==ammo and raid.mobs.size()==2
	for mob in raid.mobs:
		mob.p = r.s.pos+Vector2.RIGHT*3
		mob.climb = .5
	r.tick(.02)
	waited = waited and raid.ammo==ammo
	raid.mobs[0].climb = 1.0
	r.tick(.02)
	var acquired = raid.ammo[0]==ammo[0]-1 and r.s.face.x>.99
	print("AUTO waits for visible target: ",waited,", fires on exposure: ",acquired)
	game.queue_free()
	await process_frame
	quit(0 if sprinting and moving and stopped and strafe and released and waited and acquired else 1)
