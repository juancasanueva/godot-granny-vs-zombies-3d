extends SceneTree

var g
var failures := 0

func _initialize():
	run.call_deferred()

func verify(ok, message):
	if not ok:
		failures += 1
		push_error(message)

func begin(a,b):
	g.mission.choice = a
	g.mission.extra = b
	g.start()
	for enemy in g.enemies:
		enemy.node.queue_free()
	g.enemies.clear()
	g.remaining = 0
	g.wave = g.WAVES.size()

func advance(seconds):
	g.step(seconds,Vector2.ZERO,false,false)

func run():
	g = load("res://street.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	var m = g.mission
	g.armory = g.armory.get_script().new()
	g.career = g.career.get_script().new()
	g.endless = g.endless.get_script().new()
	var path = "user://mission_pairs_%d.cfg" % OS.get_process_id()
	g.career.save_path = path
	g.career.stats.daily_day = 0
	g.career.stats.xp = 0
	for reverse in [false,true]:
		begin(m.ESCORT if reverse else m.RESCUE,m.RESCUE if reverse else m.ESCORT)
		var r = m.secondary if reverse else m
		var e = m if reverse else m.secondary
		var cash = g.armory.cash
		g.health = 20
		g.hero.position = e.points.front()
		m.step(g,0.01)
		for p in r.points:
			g.hero.position = p
			var rescued = r.index
			m.step(g,4.999)
			verify(r.active and r.index == rescued and r.crew.members.size() == rescued,"Rescue too early")
			g.hero.position = Vector3.ZERO
			m.step(g,0.1)
			g.hero.position = p
			m.step(g,0.001)
			verify(r.progress < 0.002,"Interrupted rescue accumulated")
			m.step(g,4.999)
		verify(r.completed and r.crew.members.size() == 3 and g.health == 45,"Final rescue")
		var last = r.crew.members.back()
		var start = last.position
		g.hero.position = e.points.back()
		g.mode = "pause"
		advance(0.1)
		verify(last.position == start,"Pause moved follower")
		g.mode = "play"
		m.step(g,0.01)
		verify(e.active,"Escort finished without companion")
		for i in 600:
			m.step(g,0.05)
		verify(e.completed and e.crew.members.is_empty() and last.position.distance_to(g.hero.position)<4,"Escorting or final follower stuck")
		verify(g.career.run_xp == 150 and g.armory.cash-cash == 375+g.career.run_cash,"Repeated payout")
		advance(0.1)
		verify(g.mode == "won" and g.career.run_stars == 2,"Two contracts should give one extra star")
		g.clear_round()
		verify(last.is_queued_for_deletion(),"Crew cleanup")
	for reverse in [false,true]:
		begin(m.DEFEND if reverse else m.EXTRACTION,m.EXTRACTION if reverse else m.DEFEND)
		var fort = m if reverse else m.secondary
		advance(0.1)
		verify(g.collection_time == 120,"Overtime missing")
		g.hero.position = fort.points.front()
		g.armory.stock[1] = 0
		m.step(g,30)
		g.hero.position = Vector3.ZERO
		m.step(g,4)
		g.hero.position = fort.points.front()
		m.step(g,29.999)
		verify(fort.active and m.ongoing() and not m.any_completed(),"Hold boundary")
		advance(0.01)
		verify(g.mode == "won" and g.career.run_stars == 3 and g.armory.ammo_left(1)>0,"Expired extraction blocked defense")
	begin(m.SUPPLIES,m.POWER)
	advance(0.1)
	verify(g.collection_time == 200,"Secondary blackout grace")
	g.health = 10
	for point in m.points:
		g.hero.position = point
		m.step(g,0.1)
	verify(g.health == g.max_health and m.secondary.active,"Medical reward")
	g.armory.stock[1] = 0
	for i in 1990:
		if g.mode != "play":
			break
		g.hero.position = m.secondary.points[m.secondary.index]
		advance(0.1)
	verify(g.mode == "won" and m.secondary.completed and g.armory.ammo_left(1)>0,"Blackouts incomplete")
	var day = m.daily.today()
	day += posmod(m.EXTRACTION - day,m.OFF)
	g.career.stats.daily_day = day-1
	for bonus in [true,false]:
		begin(m.DEFEND if bonus else m.EXTRACTION,m.EXTRACTION if bonus else m.DEFEND)
		var pad = m.secondary if bonus else m
		pad.day = day
		g.hero.position = pad.points.front()
		var cash = g.armory.cash
		m.step(g,0.1)
		m.step(g,0.1)
		verify(g.score == 500 and pad.daily_paid == bonus and g.armory.cash-cash == (425 if bonus else 175),"Daily replay")
		g.career.open(path)
		verify(g.career.stats.daily_day == day,"Daily persistence")
		var digest = FileAccess.get_sha256(path)
		verify(not m.daily.claim(g,m.EXTRACTION,day,m.OFF) and FileAccess.get_sha256(path) == digest,"Duplicate changed save")
	begin(m.RESCUE,m.DEFEND)
	advance(0.1)
	for i in 1201:
		advance(0.1)
	verify(g.mode == "won" and not m.any_completed(),"Overtime expiration")
	begin(m.OFF,m.OFF)
	g.loot.drop(g,Vector3(10,0,0),10,true)
	advance(0.1)
	verify(g.collection_time == 8,"Cash grace")
	g.endless.active = true
	begin(m.ESCORT,m.RESCUE)
	verify(not m.ongoing() and m.secondary == null,"Endless")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	g.free()
	await create_timer(0.35).timeout
	print("Mission pairs: ","FAILED" if failures else "OK")
	quit(int(failures != 0))
