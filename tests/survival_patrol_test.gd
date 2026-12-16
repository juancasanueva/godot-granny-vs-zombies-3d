extends SceneTree

const Patrol = preload("res://survival/patrol.gd")
var patrol = Patrol.new()
var failed := false
var town
var s
var walker
var rendered := false

class Street:
	var spawns = [Vector2.ZERO]
	var roadblocks = {}
	var cars = {}
	var wall := false
	var corner := false
	var sites = {"exit":{kind="door", center=Vector2(2,0), rect=Rect2(1.9,-1,0.2,2)}}

	func patrol_spawns(_hard):
		return spawns

	func ray(a, b):
		if wall and (a.x - 2) * (b.x - 2) < 0:
			var hit = a.lerp(b, (2 - a.x) / (b.x - a.x))
			if not corner or hit.y >= 0:
				return hit
		return b

	func clear(a, b):
		return ray(a,b) == b

	func patrol_visible(a, b):
		return clear(a,b)

	func passable(a,b):
		return clear(a,b)

	func apply(doors):
		wall = doors.exit != 1

	func move(a, delta):
		return a + delta if clear(a,a+delta) else a

	func path(a, b):
		if corner and not clear(a,b):
			return PackedVector2Array([Vector2(2,-1),b])
		return PackedVector2Array([b] if clear(a,b) else [])

	func height(_point):
		return 0.0

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func start(distance := 4.0, extra := []):
	town = Street.new()
	town.spawns.append_array(extra)
	s = {pos=Vector2(distance,0), hard=false, run_seed=123, time=0.0, health=100.0,
		hidden="", refuge="", crouch=false, running=false, lit=false, dark=false, sounds=[],
		enemies=[], detected=0, avoided=0, discovered={}, doors={exit=1}, growl=-10.0}
	patrol.setup(s,town)
	walker = s.enemies.front()
	walker.face = Vector2.RIGHT

func advance(seconds):
	for i in roundi(seconds * 20):
		s.time += 0.05
		patrol.step(s,town,0.05)

func sight():
	start()
	check(walker.kind == "Walker", "The first street teaches one Walker")
	town.wall = true
	s.lit = true
	advance(0.5)
	check(walker.awareness == 0 and not patrol.active(s), "Solid walls block even a lit flashlight")
	town.wall = false
	s.lit = false
	advance(0.3)
	var partial = walker.awareness
	town.wall = true
	advance(0.2)
	check(partial > 0 and partial == walker.awareness, "A glimpse is remembered briefly")
	advance(1.5)
	check(walker.awareness == 0, "Partial awareness decays out of sight")
	for rule in ["crouch", "running", "lit", "hard", "distance"]:
		start(8.0 if rule == "distance" else 4.0)
		if rule != "distance":
			s[rule] = true
		advance(0.3)
		check(walker.awareness < partial if rule in ["distance", "crouch"] else walker.awareness > partial, rule)
	start(8.0)
	s.dark = true
	advance(0.3)
	check(walker.awareness == 0, "Local darkness shortens range")
	start(-4)
	advance(0.5)
	s.pos = Vector2(-11,0)
	advance(0.1)
	check(s.avoided == 1 and s.detected == 0, "A quiet close pass rewards stealth without requiring detection")

func hearing():
	start()
	town.wall = true
	s.sounds.append({p=s.pos,radius=5.0,kind="door"})
	advance(0.1)
	check(walker.heard < 0, "A closed door muffles distant noise")
	start(-8.0, [Vector2(0,12),Vector2(0,24)])
	var listener = s.enemies[1]
	listener.kind = "Walker"
	s.enemies[2].kind = "Walker"
	s.sounds.append({p=Vector2(4,0),radius=8.0,kind="bottle"})
	advance(0.7)
	check(walker.state == "investigating" and walker.goal == Vector2(4,0) and walker.p.x > 0, "Inspect bottle landing")
	check(s.sounds.is_empty() and s.detected == 0, "Hearing is not confirmation")
	s.pos = Vector2(4,0)
	advance(2)
	check(s.detected == 1 and listener.state == "investigating", "First confirmation attracts a neighbor")
	check(s.enemies[2].state == "patrol", "The neighbor did not relay the alert")
	var growl = s.growl
	s.pos = Vector2(1,0)
	town.wall = true
	advance(0.3)
	check(walker.state == "searching", "Temporary sight break")
	town.wall = false
	s.pos = Vector2(4,0)
	advance(0.4)
	check(s.detected == 1 and s.growl == growl, "Reacquisition does not repeat the growl")
	start()
	walker.kind = "Blind Zombie"
	advance(1.5)
	check(walker.awareness == 0 and s.detected == 0, "Silent player stays undetected by Blind")
	s.sounds.append({p=Vector2(5,0),radius=3.0,kind="glass"})
	advance(0.8)
	check(walker.state == "investigating", "Blind has excellent hearing")
	s.pos = walker.p
	advance(0.3)
	check(s.detected == 1 and s.health > 60 and s.health < 100, "Contact confirms once with a damage grace period")
	s.refuge = "haven"
	var health = s.health
	advance(2)
	check(health == s.health, "A secure refuge prevents contact damage")
	start(-4.0)
	walker.kind = "Sleeper"
	walker.awake = false
	s.sounds.append({p=Vector2(3,0),radius=2.0,kind="alarm"})
	var frozen = s.duplicate(true)
	patrol.step(s,town,0.0)
	check(s == frozen, "Paused perception consumes neither sounds nor timers")
	advance(0.4)
	check(walker.awake and walker.wake > s.time and walker.p == Vector2.ZERO, "Sleepers telegraph waking up before moving")
	advance(0.6)
	check(walker.p.x > 0, "Sleeper investigates after waking")
	start(11)
	walker.kind = "Watcher"
	advance(0.4)
	check(walker.awareness > 0, "Watcher can spot Granny beyond a Walker's normal range")
	start(4)
	walker.kind = "Screamer"
	advance(1.3)
	check(s.scream == s.growl and s.scream > 0,"Screamer has its own warning sound cue")

func pursuit():
	start(7)
	advance(1.8)
	check(patrol.active(s) and walker.state == "chasing", "Sight confirmed")
	var last = s.pos
	s.pos = Vector2(5,2)
	town.wall = true
	s.hidden = "bed"
	advance(0.2)
	check(walker.state == "searching" and walker.goal == last, "Search last seen point, not unseen hiding place")
	advance(13)
	check(not patrol.active(s) and s.hidden == "bed" and s.avoided == 1, "Lose an active search by hiding unseen")
	s.hidden = ""
	s.pos = walker.p + Vector2(3,0)
	walker.face = Vector2.RIGHT
	town.wall = false
	advance(1.3)
	s.pos = Vector2(40,0)
	advance(14)
	check(s.avoided == 1, "The same zombie cannot be farmed")
	start(6)
	advance(1.5)
	town.wall = true
	town.corner = true
	town.sites.clear()
	s.hidden = "hedge"
	advance(0.2)
	var snapshot = var_to_bytes(s)
	advance(1.4)
	check(walker.p.x > 2 and s.hidden == "hedge", "Follow a bent route without discovering an unseen hiding spot")
	var expected = s
	s = bytes_to_var(snapshot)
	advance(1.4)
	check(s == expected, "Suspension keeps the same evidence, route and timer")
	start(5)
	advance(1.5)
	s.hidden = "wardrobe"
	advance(0.05)
	check(s.hidden != "" and walker.state == "searching", "A witnessed hide triggers a visit, not remote damage")
	advance(3)
	check(s.hidden == "" and s.health < 100, "Witness inspects the wardrobe and discovers Granny")
	start(.24)
	advance(.05)
	check(walker.sight, "Walker is already beside the hedge")
	s.hidden = "hedge"
	advance(.1)
	check(s.hidden == "" and walker.confirmed, "A witness already at the hideout flushes Granny")
	start(6)
	advance(1.5)
	s.doors.exit = 3
	town.apply(s.doors)
	advance(7)
	check(s.doors.exit == 1 and walker.p.x > 2, "A barricade delays but does not stop pursuit")
	for i in 100:
		s.pos += Vector2(0.24,0)
		advance(0.1)
	check(walker.p.x > 26 and patrol.active(s), "Cross a district boundary without dropping the chase")

func coverage():
	var map = preload("res://survival/town.gd").new()
	for seed_value in 32:
		map.generate(seed_value)
		for hard in [false,true]:
			var run = {enemies=[],run_seed=seed_value,hard=hard,pos=map.start}
			patrol.setup(run,map)
			var homes := []
			var counts := {}
			for e in run.enemies:
				var district = map.zone(e.home)
				counts[district] = counts.get(district,0)+1
				check(map.walkable(e.home) and e.p==e.home, "Patrol starts on a clear street")
				for other in homes:
					check(e.home.distance_to(other)>=6.0, "Patrols start at least six metres apart")
				homes.append(e.home)
			var total := 30 if hard else 18
			check(homes.size()==total, "Normal starts with 18 patrols and Hardcore with 30")
			for district in map.zones:
				var quota := 2 if hard else 1
				if district in ["School", "Police station", "Industrial area", "Downtown", "Shopping mall", "Hospital"]:
					quota += 1
				check(counts.get(district,0)==quota, "%s: %d patrols, expected %d (seed %d)" %
					[district,counts.get(district,0),quota,seed_value])
			check(homes.front()==map.spawns.front() and run.enemies.front().kind=="Walker",
				"Keep the introductory Walker")
			check(map.spawns[-1] in homes and map.spawns[-2] in homes, "Keep both hospital sentries")
			var saved = run.duplicate(true)
			patrol.setup(run,map)
			check(run==saved, "Resuming a run preserves its patrols")

func return_to_district():
	start(4)
	advance(1.5)
	for i in 100:
		s.pos += Vector2(.24,0)
		advance(.1)
	check(walker.p.x>26, "A chase can draw a patrol out of its district")
	s.pos = Vector2(70,0)
	advance(50)
	check(walker.state=="patrol" and walker.p.distance_to(walker.home)<3.3,
		"After losing Granny, distant zombies return to their patrol area")

func rendering():
	var street := []
	for i in 23:
		street.append(Vector2(8+i*0.4,0))
	start(1.5,street)
	town.wall = true
	var scene := Node3D.new()
	root.add_child(scene)
	patrol.build(scene,preload("res://cast.gd").new(),s)
	advance(0.15)
	patrol.sync(s,town,0.1)
	var view = patrol.visuals.views.front()
	check(view.root.visible and view.cone.visible and view.meter.visible, "Render nearby visible threats and meters")
	check(not patrol.visuals.views[3].root.visible and not s.discovered.has("Blind Zombie"), "No enemy markers through walls")
	var vertices = view.cone.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var furthest := 0.0
	for point in vertices:
		furthest = maxf(furthest,point.x)
	check(absf(furthest-2.0) < 0.02, "The drawn cone stops at the physical wall")
	town.corner = true
	patrol.sync(s,town,0.1)
	var seen_past_corner := false
	var bleed := false
	vertices = view.cone.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for i in range(0,vertices.size(),3):
		var center = (vertices[i]+vertices[i+1]+vertices[i+2])/3
		seen_past_corner = seen_past_corner or (center.x > 4 and center.z < -1)
		bleed = bleed or (center.x > 2.02 and center.z > 0.02)
	check(seen_past_corner and not bleed,"The cone reaches past cover only on the clear side")
	s.pos = Vector2(4,0.2)
	var before = walker.awareness
	advance(0.1)
	check(walker.awareness == before, "Hidden side of a corner blocks awareness")
	s.pos.y = -0.2
	advance(0.1)
	check(walker.awareness > before, "Visible side of the same corner raises awareness")
	town.wall = false
	patrol.sync(s,town,0.1)
	check(patrol.visuals.views[3].root.visible and not patrol.visuals.views[3].cone.visible, "Blind has no cone")
	check(patrol.visuals.views[8].icon.text == "Zz", "Visual wake-up state without audio")
	check(bytes_to_var(var_to_bytes(s)) == s, "Patrol snapshots do not retain scene references")
	scene.free()
	rendered = true

func blind_model():
	start(4,[Vector2.ZERO,Vector2.ZERO,Vector2.ZERO])
	var blind = s.enemies[3]
	blind.face = Vector2.RIGHT
	s.enemies = [blind,walker]
	var scene = Node3D.new()
	root.add_child(scene)
	var art = preload("res://cast.gd").new()
	patrol.build(scene,art,s)
	var view = patrol.visuals.views.front()
	var body = view.actor.get_node("Body")
	check(body.scene_file_path=="res://models/cast/blind_zombie.glb", "Blind Zombie has its own model")
	check(patrol.visuals.views[1].actor.get_node("Body").scene_file_path=="res://models/cast/walker.glb",
		"Walker keeps its original model")
	var cloth = body.get_node_or_null("Chest/Head/Blindfold")
	check(cloth is MeshInstance3D and cloth.mesh.surface_get_material(0).vertex_color_use_as_albedo,
		"Blindfold is a painted part of the animated head")
	var rest = cloth.global_transform if cloth else Transform3D.IDENTITY
	for stage in ["day","night","light","sound","contact"]:
		s.dark = stage!="day"
		s.lit = stage=="light"
		if stage=="sound":
			s.sounds.append({kind="stone",p=s.pos,radius=3.0})
		if stage=="contact":
			s.enemies.pop_back()
			s.pos = blind.p+Vector2.RIGHT*.75
		s.time += .1
		patrol.step(s,town,.1)
		patrol.sync(s,town,.1)
		check(cloth and cloth.is_visible_in_tree() and not view.cone.visible and not blind.sight,
			"Blindfold stays visible without a sight cone: "+stage)
		if stage!="contact":
			check(patrol.visuals.views[1].cone.is_visible_in_tree() and walker.sight,
				"Walker retains normal sight: "+stage)
			check(not blind.confirmed and blind.awareness==0,"Blind Zombie cannot see Granny: "+stage)
		if stage=="sound":
			check(view.ear.visible and blind.heard==s.time,"Blind Zombie hears the stone")
		if stage=="contact":
			check(blind.confirmed and s.health==79 and cloth and cloth.global_transform!=rest,
				"Blindfold follows the head through the attack")
	var mime = art.actor(scene,18)
	check(mime.get_node("Body").scene_file_path=="res://models/cast/mime.glb"
		and not mime.find_child("Blindfold",true,false),"Play Mime keeps its original costume")
	scene.free()

func player_visibility():
	start()
	town = preload("res://survival/town.gd").new()
	town.generate(533)
	s.doors = town.initial_doors.duplicate()
	var scene := Node3D.new()
	root.add_child(scene)
	patrol.build(scene,preload("res://cast.gd").new(),s)
	var view = patrol.visuals.views.front()
	walker.p = Vector2(-6,-7)
	s.pos = Vector2(-2,-7)
	advance(.05)
	patrol.sync(s,town,.1)
	check(view.root.visible and s.discovered.has(walker.kind), "Granny sees the Walker across the hedge")
	check(not town.clear(walker.p,s.pos) and not walker.sight and walker.awareness==0,
		"The same hedge still conceals Granny from the Walker")
	var cases = {"Fir":true,"RoadBarrier":true,"CemeteryGate":true,"alarm":true,
		"RedBarn":false,"CemeteryCrypt":false,"Sealed":false,"safe":false,"Wall":false}
	for prop in town.props:
		if not cases.has(prop.kind):
			continue
		var point = prop.rect.get_center()
		if prop.kind=="CemeteryGate":
			point.x += 1.2
		var offset = Vector2.DOWN*(prop.rect.size.y/2+.7)
		if not town.walkable(point-offset) or not town.walkable(point+offset):
			continue
		walker.p = point-offset
		walker.home = walker.p
		walker.face = Vector2.DOWN
		s.pos = point+offset
		s.discovered.clear()
		patrol.sync(s,town,.1)
		check(view.root.visible==cases[prop.kind] and s.discovered.has(walker.kind)==view.root.visible,
			"Patrol visibility and discovery across "+prop.kind)
		check(not town.passable(walker.p,s.pos) and town.ray(walker.p,s.pos)!=s.pos,
			"Movement and the sight cone stop at "+prop.kind)
		advance(.05)
		check(not walker.sight and walker.awareness==0,"Granny remains concealed by "+prop.kind)
		cases.erase(prop.kind)
	check(cases.is_empty(),"Missing cover fixtures: "+str(cases))
	for id in ["home_north","home_window","hospital_side"]:
		var at = town.sites[id].center
		walker.p = at-Vector2.DOWN*.7
		s.pos = at+Vector2.DOWN*.7
		for state in [0,1,2,1,3]:
			s.doors[id] = state
			town.apply(s.doors)
			patrol.sync(s,town,.1)
			check(view.root.visible==(state==1) and view.root.visible==town.clear(walker.p,s.pos),
				"Only an open passage reveals the Walker: "+id)
	s.pos = Vector2(-9.5,8)
	for distance in [18.99,19.0,19.01]:
		walker.p = s.pos+Vector2.RIGHT*distance
		s.discovered.clear()
		patrol.sync(s,town,.1)
		check(view.root.visible==(distance<19) and s.discovered.has(walker.kind)==view.root.visible,
			"Keep patrol visibility and discovery within 19 metres")
	scene.free()

func repeated_strikes():
	start(.25,[Vector2(.5,0)])
	var scene = Node3D.new()
	root.add_child(scene)
	patrol.build(scene,preload("res://cast.gd").new(),s)
	var bodies = patrol.visuals.views.map(func(v): return v.actor.get_node("Body"))
	for hp in [79,58]:
		for i in 34:
			advance(.05)
			if s.hit_at==s.time:
				break
		patrol.sync(s,town,.05)
		check(s.health==hp and walker.p==Vector2.ZERO,"Patrol hits keep their damage and positions")
		var arm = bodies[0].get_node("Chest/SleeveR")
		var raised = arm.rotation.x
		var start_z = bodies[0].position.z
		var other = bodies[1].position.z
		advance(.1)
		patrol.sync(s,town,.1)
		check(arm.rotation.x>raised+.5 and bodies[0].position.z>start_z+.2,
			"Every damaging patrol hit swings the arm and lunges, independent of walk phase")
		check(absf(bodies[1].position.z-other)<.05,"A second zombie in contact does not copy the strike")
		check(patrol.visuals.views[0].root.position.distance_to(Vector3(s.pos.x,0,s.pos.y))>.9,
			"The attacking rig stays outside Granny even at point blank range")
		advance(.4)
		patrol.sync(s,town,.4)
		check(bodies[0].position.z<=.14 and s.health==hp,"The attacker recovers during the damage cooldown")
	scene.free()

func _initialize():
	run.call_deferred()

func run():
	sight()
	hearing()
	pursuit()
	coverage()
	return_to_district()
	rendering()
	blind_model()
	player_visibility()
	repeated_strikes()
	check(rendered, "Completed scene checks")
	print("Survival patrol: ", "FAILED" if failed else "passed")
	quit(1 if failed else 0)
