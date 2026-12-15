extends SceneTree

var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	var script = load("res://survival/town.gd")
	if not script or not script.can_instantiate():
		quit(1)
		return
	var town = script.new()
	town.generate(75)
	check(town.inside(town.start) and town.room(town.start) == "home", "Start inside Granny's house")
	check(town.sites.home.p.distance_to(town.start) < 1.5, "Start within reach of supplies")
	_occlusion(town)
	_waterfront(town)
	_routes(town)
	_scenery(town)
	if not failed:
		print("Survival town: doors, sight, canal crossings, hides, 24 seeded layouts and scenery OK")
	quit(int(failed))

func _occlusion(town):
	var door = town.sites.home_north
	var a = door.center + Vector2.DOWN
	var b = door.center + Vector2.UP
	town.apply({})
	check(not town.clear(a, b) and not town.clear(b, a), "Closed door blocks both sight directions")
	check(town.ray(a, b).is_equal_approx(door.center + Vector2.DOWN * door.rect.size.y / 2), "Ray clips at door face")
	check(town.path(a, b).is_empty() and town.move(a, b-a) != b, "No route through closed home")
	town.apply({"home_north": 1})
	check(town.clear(a, b) and town.clear(b, a) and town.ray(a, b) == b, "Opening changes ray and sight")
	check(not town.path(a, b).is_empty() and town.move(a, b-a).is_equal_approx(b), "Opening allows passage")
	var side = Vector2.LEFT * 2
	check(not town.clear(a+side, b+side) and not town.clear(b+side, a+side), "Walls beside open door remain opaque")
	check(town.move(a+side, b-a).y > door.center.y, "Large movement cannot tunnel through wall")
	town.apply({"home_north": 3})
	check(not town.clear(a, b) and town.path(a, b).is_empty(), "Barricade restores collision and navigation")

func _waterfront(town):
	var south := Vector2(7,-63)
	var north := Vector2(7,-67)
	check(not town.clear(south,north) and town.move(south,north-south).y > -65,
		"Canal banks block sight and movement away from a bridge")
	var detour = town.path(south,north)
	check(detour.size() > 1, "Patrol must take a bridge instead of crossing water")
	for next in detour:
		check(town.move(south,next-south).distance_to(next) < 0.001, "Patrol fits around the rails")
		south = next
	check(south == north, "Bridge detour rejoins north bank")
	var cover := Vector2(-5.85,-84)
	var stairs := Vector2(1,-76)
	check(not town.clear(stairs,cover) and not town.path(stairs,cover).is_empty(),
		"Northwest rooftop cover breaks sight from the stairs but admits pursuit")
	check(town.has_method("in_puddle") and town.in_puddle(Vector2(0,-8)) and
		not town.in_puddle(Vector2(0,-6)), "Splash only on wet ground")
	check(town.sites.has("home_bed") and town.sites.home_bed.kind == "hide" and
		town.room(town.sites.home_bed.p) == "home", "Hide under the bedroom bed")
	var sealed := 0
	var dumpsters := 0
	for prop in town.props:
		if prop.kind == "Sealed":
			sealed += 1
			check(not town.walkable(prop.rect.get_center()), "Sealed buildings are solid")
		if prop.kind == "Dumpster" and town.sites[prop.id].kind == "hide":
			dumpsters += 1
	check(dumpsters >= 2, "Outdoor dumpsters offer hiding places")
	var enterable = town.rooms.size() + 4
	var fraction = float(enterable) / (enterable + sealed)
	check(fraction >= 0.4 and fraction <= 0.5, "Enterable share of buildings inside the fence")

func _routes(town):
	var previous: Dictionary
	var varied := false
	for i in 24:
		town.generate(i)
		var doors: Dictionary = town.initial_doors.duplicate()
		if i == 0:
			town.generate(i)
			check(town.initial_doors == doors, "Seed reproduces door states")
			previous = doors.duplicate()
		varied = varied or doors != previous
		check(town.zones.size() == 12 and town.spawns.size() >= 24, "All sectors and patrol homes")
		for p in town.spawns:
			check(town.walkable(p), "Patrol starts in clear space")
		var refuges := 0
		var stories := 0
		for site in town.sites.values():
			check(town.walkable(site.p), "Unobstructed approach: %s (%s)" % [site.title, site.p])
			if site.kind == "safe":
				refuges += 1
			if site.kind == "story":
				stories += 1
		check(refuges == 4, "Four working safe houses")
		check(stories == 6, "All six optional objectives")
		for id in doors:
			if doors[id] == 0:
				doors[id] = 1
		doors.shop_south = 2
		town.apply(doors)
		for p in town.spawns:
			check(not town.path(p,town.start).is_empty(), "Patrol can leave its spawn: %s" % p)
		for x in [-26,-13,0,13,26]:
			var landing := Vector2(x,-63)
			var exit := Vector2(x,-67)
			check(town.clear(landing,exit) and town.move(landing,exit-landing).is_equal_approx(exit)
				and town.path(exit,landing).size() == 1, "Open crossing at %d" % x)
		for site in town.sites.values():
			if site.kind in ["hide","story","alarm","fountain"]:
				check(not town.path(town.start,site.p).is_empty(), "Reach " + site.title)
		var pos: Vector2 = town.start
		for id in ["farm", "shop", "gas", "school", "police", "power", "tower", "downtown", "cemetery", "forest",
				"safe_0", "safe_1", "safe_2", "safe_3", "stairs", "beacon", "board"]:
			var dest: Vector2 = town.sites[id].p
			var waypoints = town.path(pos, dest)
			for next in waypoints:
				check(town.clear(pos, next), "No wall crossing to " + id)
				var end = town.move(pos, next-pos)
				check(end.distance_to(next) < 0.001, "Route fits through doorways to " + id)
				pos = next
			check(pos == dest, "Reachable without keys: " + id)
		check(town.height(pos) > 3 and town.height(town.sites.stairs.p) == 0, "Board on elevated roof")
		check(is_equal_approx(town.height(town.STAIRS.get_center()),town.RISE/2), "Stairs ascend continuously")
	check(varied, "Door states change across seeds")

func _scenery(town):
	var parent := Node3D.new()
	town.build(parent, load("res://cast.gd").new())
	var s = {pos=town.start, doors=town.initial_doors, lights={}, seen={}, outage=false, loot={}, time=0.0}
	town.sync(s, Vector3(12, 12, 12))
	var home = parent.get_node("Ravenwood/Granny's house")
	var park = parent.get_node("Ravenwood/Park")
	var world = parent.get_node("Ravenwood")
	check(world.find_children("Bridge_*","Node3D",true,false).size() == 5,
		"Every usable crossing has a visible deck")
	check(world.find_children("Puddle_*","Node3D",true,false).size() == town.PUDDLES.size(),
		"Every splash zone has visible water")
	var pools = world.find_children("Puddle_*","MeshInstance3D",true,false)
	check(pools.size()==town.PUDDLES.size(),"Each puddle is a single water surface")
	town.wet_paving(2.75,.65)
	for pool in pools:
		var water = pool.get_active_material(0)
		check(town.in_puddle(Vector2(pool.position.x,pool.position.z)) and pool.get_child_count()==0,
			"Water covers its splash zone without raised ripple rings")
		check(water is ShaderMaterial and water.get_shader_parameter("rain_time")==2.75
			and is_equal_approx(water.get_shader_parameter("downpour"),.65),
			"Ripples follow the street's weather clock")
	check(home.has_node("home_bed") and park.has_node("dumpster_0"), "Physical hiding props")
	check(not home.get_node("home_building/Roof").visible and park.get_node("shop_building/Roof").visible,
		"Cut away only the occupied roof")
	check(not park.get_node("shop").visible, "Unseen interior stays concealed")
	s.doors = {"home_north":1}
	s.outage = true
	s.stories = {"restore":true}
	town.sync(s, Vector3(12, 12, 12))
	check(not home.find_child("home_north_panel",true,false).visible, "Door geometry follows collision")
	check(not town.clear(Vector2(-2,-3),Vector2(-2,-5)), "Cutaway does not reveal through walls")
	check(park.find_child("Streetlight",true,false).visible and
		not parent.get_node("Ravenwood/School").find_child("Streetlight",true,false).visible,
		"Local restoration during outage")
	parent.free()
