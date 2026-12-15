extends SceneTree

var town = preload("res://survival/town.gd").new()
var kit = preload("res://survival/supplies.gd").new()
var siege
var failed := false
const DT = 1.0/60

func _initialize():
	if not ResourceLoader.exists("res://survival/siege.gd"):
		push_error("Missing rooftop siege simulation")
		quit(1)
		return
	siege = load("res://survival/siege.gd").new()
	town.generate(4321)
	supplies()
	attacks()
	waves()
	extraction()
	print("Rooftop siege: ", "FAILED" if failed else "OK")
	quit(int(failed))

func check(ok,rule):
	if not ok:
		push_error(rule)
		failed = true

func state(seconds):
	var s = {run_seed=4321,hard=false,time=200.0,hit_at=-10.0,pos=town.sites.beacon.p,
		face=Vector2.RIGHT,running=false,refuge=""}
	kit.setup(s,town)
	s.countdown = seconds
	siege.start(s,town)
	return s

func tick(s,fire=false,dt=DT):
	s.time += dt
	kit.step(s,dt)
	return siege.step(s,town,dt,fire)

func supplies():
	var s = state(-1.0)
	check(not s.has("siege") and not siege.collect(s),"Radio contact does not start combat")
	s.countdown = 90.0
	siege.start(s,town)
	var z = s.siege
	tick(s,true)
	check(not z.armed and z.shots.is_empty() and not siege.collect(s),"Must approach the crate first")
	check(town.passable(s.pos,z.crate) and z.slot==0,"Supplies are reachable from the beacon")
	s.pos = z.crate
	tick(s)
	check(z.armed and z.ammo.size()==4 and z.ammo.min()>=100,"Walk over once for all four supplies")
	for i in 297:
		tick(s)
	check(z.mobs.is_empty(),"Five seconds to prepare")
	tick(s)
	check(z.mobs.size()>=2 and z.mobs.all(func(m): return town.STAIRS.has_point(m.p)),
		"First wave takes the stairs at 85 seconds")
	var phase = z.mobs[0].phase
	tick(s,true)
	check(z.mobs[0].phase!=phase,"Stair attackers animate as they move")
	var saved = bytes_to_var(var_to_bytes(s))
	siege.start(saved,town)
	check(saved==s and not siege.collect(saved),"Restore in-flight combat without restocking or restarting")

func mob(p):
	return {p=p,face=Vector2.LEFT,climb=1.0,phase=0.0,fast=false,route=PackedVector2Array(),retry=0.0}

func attacks():
	var s = state(90.0)
	var z = s.siege
	var defeats = []
	siege.defeated.connect(func(m,dir): defeats.append([m,dir]))
	s.pos = z.crate
	check(siege.collect(s),"Can also use the crate")
	s.pos = town.sites.board.p
	var ammo = z.ammo.duplicate()
	tick(s,true)
	check(z.shots.size()==1 and is_equal_approx(z.shots[0].life,.95-DT)
		and z.shots[0].p.is_equal_approx(s.pos+s.face*(.52+17*DT)),"Play's starting offset, speed and lifetime")
	z.shots.clear()
	s.time += 1
	z.slot = 1
	tick(s,true)
	tick(s,true)
	check(z.shots.size()==3 and z.ammo[1]==ammo[1]-1 and z.fired<s.time,
		"Honeycomb fires a fan for one charge and respects its cadence")
	for slot in [0,2,3]:
		z.shots.clear()
		z.slot = slot
		z.mobs = [mob(s.pos+Vector2(2.5,0)),mob(s.pos+Vector2(1.0,0))]
		z.kills = 0
		defeats.clear()
		s.time += 1
		tick(s,true,.15)
		check(z.kills==(1 if slot==0 else 2) and defeats.size()==z.kills and z.effects.is_empty(),
			"Rapid stops at first foe; splash and pierce can clear groups")
		if slot==0:
			check(z.mobs[0].p.x>s.pos.x+2,"Nearest hit wins regardless of spawn order")
	z.shots.clear()
	z.ammo[3] = 0
	tick(s,true,.4)
	check(z.shots.is_empty() and z.effects.is_empty() and z.ammo[3]==0,"Empty slot and expired effects")
	z.slot = 2
	s.pos = town.sites.beacon.center+Vector2.LEFT*1.1
	z.mobs = [mob(s.pos+Vector2(2.2,0))]
	tick(s,true,.15)
	check(z.mobs.size()==1 and z.shots.is_empty(),"Beacon stops both direct hits and splash")
	for i in 360:
		tick(s)
	check(s.health<100,"Pursuit routes around the beacon")

func waves():
	var edges = {}
	var counts = []
	for seconds in [85.0,65.0,45.0,25.0,10.0,0.0]:
		var s = state(seconds)
		var total = 0
		var fast = false
		for i in 360:
			tick(s)
			for m in s.siege.mobs:
				total += 1
				fast = fast or m.fast
				check(town.walkable(m.p),"Never spawn inside cover")
				if m.climb<1:
					check(seconds<=65 and town.ROOF.has_point(m.p),"Only later waves climb the walls")
					edges[m.face] = true
			s.siege.mobs.clear()
		check(fast==(seconds<=45),"Runners start at 45 seconds")
		counts.append(total)
	check(edges.size()==4,"Climb from all four sides")
	check(counts[0]<counts[1] and counts[1]<counts[2] and counts[2]<counts[3] and
		counts[3]<counts[4] and counts[5]==counts[4],"Wave pressure increases and persists after landing")
	var idle = state(10.0)
	var hit
	for i in 1200:
		hit = tick(idle)
		if idle.health==0:
			break
	check(idle.health==0 and not hit.is_zero_approx(),"Ignoring the horde is lethal")

func extraction():
	var s = state(90.0)
	s.pos = s.siege.crate
	tick(s)
	s.pos = town.sites.board.p
	for i in 5400:
		var nearest = INF
		for m in s.siege.mobs:
			var distance = s.pos.distance_to(m.p)
			if distance<nearest and m.climb==1 and town.clear(s.pos,m.p):
				nearest = distance
				s.face = s.pos.direction_to(m.p)
		tick(s,true)
		if s.health<=0:
			break
	print("Defense: ",s.siege.kills," kills, ",s.health," HP, ",s.countdown,"s left")
	check(s.countdown==0 and s.health>0 and s.siege.kills>100 and not s.won,
		"Normal is survivable with sustained aim; landing still requires boarding")
