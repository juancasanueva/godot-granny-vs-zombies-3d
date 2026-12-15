extends SceneTree

var failed := false

func _initialize():
	run.call_deferred()

func check(ok,rule):
	if not ok:
		push_error(rule)
		failed = true

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game._enter_survival()
	var r = game.survival
	# The checkpoint test records a death. Never write it to the player's journal.
	var prefix = "user://street_test_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	r.journal = r.journal.get_script().new(prefix)
	r.begin(false,13)
	r.act("continue")
	var s = r.s
	var town = r.town
	r.act("use")
	check(r.panel=="search","Can reach the pantry at spawn")
	r.step(.25,Vector2.ZERO,false)
	check(s.time==.25,"Scavenging takes place in real time")
	for i in 5:
		r.act("take:0")
	check(r.panel=="play" and s.gear.has("Map") and s.bag.has("Bottle"),"Stocked up at home")
	r.act("light")
	check(s.lit,"Working flashlight")
	r.act("distract")
	r.actions.toss(r,Vector2(0,-14))
	check(s.sounds.back().kind=="Bottle" and s.sounds.back().p.y > -4,"A closed door stops the bottle")
	s.sounds.clear()
	s.pos = town.sites.home_north.p
	r.act("block")
	check(s.doors.home_north==3 and not town.clear(s.pos,Vector2(0,-5)),"Barricade a door from inside")
	r.act("use")
	check(s.doors.home_north==1,"Unblock the exit")
	s.sounds.clear()
	var walker = s.enemies[0]
	walker.p = Vector2(0,-6)
	walker.face = Vector2.DOWN
	for i in 15:
		r.step(.05,Vector2.ZERO,false)
	check(walker.confirmed,"Walker sees Granny through open door")
	s.pos = Vector2(0,-1)
	for i in 22:
		r.step(.05,Vector2.ZERO,false)
	check(walker.p.y > -4,"Pursuer passes the actual home threshold")
	walker.p = Vector2(8,-12.9)
	walker.face = Vector2.UP
	s.pos = Vector2(8,-14.5)
	check(town.zone(s.pos)!=town.zone(walker.p),"Straddle neighborhood boundary")
	r.step(.1,Vector2.ZERO,false)
	check(walker.confirmed and walker.p.y < -13,"Pursuit continues across zones")
	s.pos = Vector2(0,-8)
	s.step_in = 0
	s.sounds.clear()
	r.actions.walk(r,.05,Vector2.UP,true)
	check(s.sounds and s.sounds[0].kind=="splash","Running through visible water splashes")
	s.sounds.clear()
	s.step_in = 0
	s.thunder = .4
	r.actions.walk(r,.05,Vector2.UP,true)
	check(s.sounds.is_empty(),"Thunder masks the step")
	# A storm can trigger a nearby alarm without exposing Granny's coordinates.
	s.pos = town.sites["car_Park"].p + Vector2.DOWN*3
	s.alarm_at = s.time
	r.actions.environment(r,.05)
	check(s.sounds.any(func(cue):return cue.kind=="alarm" and cue.p==town.sites["car_Park"].p),
		"A street event draws listeners to the car")
	game._notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	var elapsed = s.time
	r.step(.4,Vector2.ZERO,false)
	check(r.panel=="pause" and elapsed==s.time,"Losing focus pauses the world")
	r.act("continue")
	s.pos = town.sites.safe_0.p
	for enemy in s.enemies:
		enemy.confirmed = false
		enemy.state = "patrol"
	game.weather.power_cut = true
	s.storm.power_cut = true
	s.outage = true
	r.act("use")
	s.health = 0.0
	r.step(.05,Vector2.ZERO,false)
	check(FileAccess.file_exists(prefix+".profile"),"Death records the isolated test profile")
	r.step(game.art.DOWN_TIME,Vector2.ZERO,false)
	r.act("retry")
	check(r.s.refuge=="safe_0" and r.s.outage and game.weather.power_cut,"A checkpoint preserves a local blackout")
	r.act("title")
	DirAccess.remove_absolute(prefix+".profile")
	print("Ravenwood street: ", "FAILED" if failed else "OK")
	quit(int(failed))
