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
	run.act("crouch")
	check(walk_to(Vector2(-6.95,-83.5)),"Reach cover behind the vent")
	for i in 5401:
		if run.s.countdown==0:
			break
		run.step(DT,Vector2.ZERO,false)
		if run.panel!="play":
			break
	print("Arrival: ",reached," elapsed: ",run.s.time," health ",run.s.health," detected ",run.s.detected)
	check(run.s.countdown==0 and not run.s.won and run.s.health>0,"Survive until the helicopter lands")
	run.act("crouch")
	check(use("board") and run.s.won and run.panel=="flight","Approach the aircraft and board")
	check(run.journal.profile.extractions==1 and run.s.distance>80,"Record one stormy crossing")
	check(game.shots.is_empty() and game.enemies.is_empty(),"No combat")
	run.act("title")
	print("On-foot extraction: ", "FAILED" if failed else "OK")
	quit(int(failed))
