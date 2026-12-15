extends SceneTree

var failed := false
var run
const DT = 1.0/60

func _initialize():
	play.call_deferred()

func check(ok,rule):
	if not ok:
		push_error(rule)
		failed = true

# Walk the route with the actual collision solver and live patrols. Never
# teleport Granny, refill a stat, remove a zombie or accelerate the beacon.
func walk_to(id):
	var goal = run.town.sites[id].p if id is String else id
	var route = run.town.path(run.s.pos,goal)
	for waypoint in route:
		for i in 600:
			if run.panel!="play":
				return false
			var delta = waypoint-run.s.pos
			if delta.length()<.05:
				break
			run.step(DT,(delta/(6.4*DT)).limit_length(),true)
	return run.s.pos.distance_to(goal)<.18

func use(id):
	if not walk_to(id) or run.target().get("id","")!=id:
		print("Blocked at ",id," ",run.s.pos," target ",run.target()," panel ",run.panel)
		return false
	run.act("use")
	return true

func play():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.muted = true
	game.weather.set_flashes(false)
	game._enter_survival()
	run = game.survival
	run.journal = run.journal.get_script().new("user://evac_test_%s"%Time.get_ticks_usec())
	run.begin(false,4321)
	run.act("continue")
	for id in ["home_north","power","tower","beacon"]:
		if not use(id):
			push_error("Cannot approach "+id)
			quit(1)
			return
	check(run.s.contact and run.s.countdown==90,"Reach the beacon on foot")
	var reached = run.s.time
	if not run.s.has("siege"):
		push_error("Beacon must trigger the siege")
		quit(1)
		return
	var raid = run.s.siege
	check(walk_to(raid.crate) and raid.armed and raid.ammo.min()>0,"Pick up the four supplies on foot")
	check(walk_to(run.town.sites.board.p-Vector2(2.7,0)) and run.s.countdown>85 and raid.mobs.is_empty(),
		"Get ready outside boarding range in five seconds")
	if game.touch:
		var finger = InputEventScreenTouch.new()
		run.ui.rects.fire = Rect2(1110,480,100,100)
		finger.position = run.ui.rects.fire.get_center()
		finger.pressed = true
		game._unhandled_input(finger)
	else:
		var click = InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = Vector2(640,360)
		click.pressed = true
		game._unhandled_input(click)
	var mouse = InputEventMouseMotion.new()
	for i in 5401:
		if run.s.countdown==0:
			break
		if not game.touch:
			var distance = INF
			for mob in raid.mobs:
				var d = run.s.pos.distance_squared_to(mob.p)
				if mob.climb==1 and d<distance and run.town.clear(run.s.pos,mob.p):
					mouse.position = game.camera.unproject_position(run.point(mob.p)+Vector3.UP*1.1)
					distance = d
			game._unhandled_input(mouse)
		game._physics_process(DT)
		if run.panel!="play":
			break
	print("Arrival: ",reached," elapsed: ",run.s.time," health ",run.s.health," kills ",raid.kills)
	check(run.s.countdown==0 and not run.s.won and run.s.health>0,"Survive until the helicopter lands")
	check(raid.kills>60 and not raid.mobs.is_empty(),"Fight sustained waves through landing")
	run.act("use")
	check(not run.s.won and run.panel=="play","Cannot board at a distance")
	check(use("board") and run.s.won and run.panel=="flight","Approach the aircraft and board")
	check(run.journal.profile.extractions==1 and run.s.distance>80,"Record one stormy crossing")
	check(game.shots.is_empty() and game.enemies.is_empty(),"No Play combat state")
	run.act("title")
	print("On-foot extraction: ", "FAILED" if failed else "OK")
	quit(int(failed))
