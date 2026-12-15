extends SceneTree

var failed := false

func _initialize():
	run.call_deferred()

func check(ok,rule):
	if not ok:
		push_error(rule)
		failed = true

func alarms(cues):
	return cues.filter(func(cue): return cue.kind=="alarm")

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.mix.setup(game)
	game.settings.audio.setup(game)
	game._enter_survival()
	var r = game.survival
	r.begin(false,13)
	r.act("continue")
	var s = r.s
	var town = r.town
	var car = town.sites.car_Farmland
	var walker = s.enemies[0]
	var far = s.enemies[1]
	s.enemies.resize(2)
	walker.p = car.p + Vector2.RIGHT*8
	walker.face = Vector2.RIGHT
	far.p = car.p + Vector2.UP*18
	far.kind = "Walker"
	check(not town.clear(far.p,car.p) and town.clear(far.p,car.p+Vector2.UP*3),
		"The car itself blocks the far listener's sight line")
	s.pos = car.p
	r.step(.03,Vector2.UP,false)
	check(alarms(s.rings).is_empty(),"Passing close to a parked car is quiet")
	s.step_in = 0.0
	var start = walker.p
	r.step(.08,Vector2.UP,true)
	var rings = alarms(s.rings)
	check(rings.size()==1 and rings[0].p==car.p and rings[0].radius==40.0,
		"Impact rings once at the car, not Granny's last step")
	var mix = r.dressing.score
	check(mix.siren.playing and not mix.alarm.playing,
		"The car sounds its siren, not the alarm clock")
	check(walker.goal==car.p and walker.p.distance_to(start)>.08*r.patrol.TYPES.Walker.speed
		and not walker.confirmed,"A nearby Walker rushes immediately despite a simultaneous running step")
	check(far.goal==car.p and far.moving,"The car does not muffle its own alarm")
	s.pos = town.start
	s.sounds.append({kind="step",p=start,radius=4.0})
	s.time += .05
	r.patrol.step(s,town,.05)
	check(walker.goal==car.p,"Another footstep does not cancel the rush")
	var arrived = false
	var far_arrived = false
	for i in 360:
		s.time += .05
		r.patrol.step(s,town,.05)
		if walker.state=="searching" and walker.p.distance_to(car.p)<.5:
			arrived = true
		if far.state=="searching" and far.p.distance_to(car.p)<.5:
			far_arrived = true
	check(far_arrived,"A listener on the opposite side routes around the car and searches at the alarm")
	check(arrived and walker.state=="patrol" and s.detected==0,"Search at the car, then return to patrol")
	r.dressing.reset_audio()
	check(not mix.siren.playing,"Reset silences the car")
	walker.p = start
	s.sounds.append({kind="Bottle",p=car.p,radius=12.0})
	for i in 8:
		s.time += .05
		r.patrol.step(s,town,.05)
	check(walker.moving and walker.p.distance_to(start)<.05*r.patrol.TYPES.Walker.speed,
		"A bottle landing by the car causes ordinary investigation, not a rush")
	walker.face = Vector2.LEFT
	s.pos = car.p
	r.act("use")
	check(alarms(s.sounds).size()==1,"The same car still has a manual alarm")
	s.time += .05
	r.patrol.step(s,town,.05)
	check(walker.moving and walker.goal==car.p,"A glimpse does not stall the rush")
	s.pos = walker.p
	s.time += .05
	r.patrol.step(s,town,.05)
	check(walker.confirmed and walker.state=="chasing","Contact overrides the alarm")
	s.pos = car.p
	r.actions.walk(r,.2,Vector2.DOWN,false)
	s.crouch = true
	for side in [Vector2.RIGHT,Vector2.UP,Vector2.LEFT,Vector2.DOWN]:
		s.sounds.clear()
		s.pos = car.center + side*(3.0 if side.x else 1.6)
		for i in 12:
			r.actions.walk(r,.05,-side,false)
		r.actions.walk(r,.05,Vector2.ZERO,false)
		r.actions.walk(r,.05,-side,false)
		check(alarms(s.sounds).size()==1 and town.walkable(s.pos),
			"One bump per contact, even crouched or holding movement: "+str(side))
		r.actions.walk(r,.4,side,false)
	s.crouch = false
	s.sounds.clear()
	s.pos = car.center + Vector2(-1,2.1)
	for i in 9:
		r.actions.walk(r,.025,Vector2(1,-1),false)
	check(alarms(s.sounds).is_empty(),"A diagonal approach alone is quiet")
	for i in 3:
		r.actions.walk(r,.025,Vector2(1,-1),false)
	check(alarms(s.sounds).size()==1,"A diagonal impact triggers the alarm")
	for i in 12:
		r.actions.walk(r,.025,Vector2.DOWN,false)
	for i in 14:
		r.actions.walk(r,.025,Vector2.UP,false)
	check(alarms(s.sounds).size()==2,"Backing away rearms the same car for the next bump")
	s.sounds.clear()
	s.pos = Vector2(-11.8,-2.5)
	r.actions.walk(r,.6,Vector2.UP,false)
	check(alarms(s.sounds).is_empty() and s.pos.y > -3.0,"Burnt wrecks still block but have no alarm")
	game.queue_free()
	await process_frame
	await create_timer(.4).timeout
	print("Survival car alarms: ","FAILED" if failed else "OK")
	quit(int(failed))
