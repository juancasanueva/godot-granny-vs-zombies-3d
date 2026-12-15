extends SceneTree

var failed = false

func _initialize():
	run.call_deferred()

func check(ok, label):
	if not ok:
		failed = true
		push_error(label)

func run():
	var g = load("res://street.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.armory.save_path = ""
	g.endless.save_path = ""
	var c = g.career
	var legacy = ConfigFile.new()
	for i in 6:
		legacy.set_value("stars",str(i),i%4)
	legacy.set_value("records","defeated",{20:7,25:11})
	legacy.set_value("records","cleared",{5:10})
	var path = "user://legacy_beach_%d.cfg" % OS.get_process_id()
	legacy.save(path)
	var hash_before = FileAccess.get_sha256(path)
	c.open(path)
	check(not c.save_error and hash_before == FileAccess.get_sha256(path),"Read old profile without changing it")
	check(c.stars.slice(0,6)==[0,1,2,3,0,1] and c.records.defeated[25]==11 and c.records.cleared[5]==10,"Legacy district and cast IDs")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	c.save_path = ""
	for endless in [false,true]:
		g.mode = "depot"
		g.endless.active = endless
		g.level = 0
		g.boarding = 4
		g.depot_input(KEY_Q,false,Vector2.ZERO)
		g.depot_input(KEY_Q,false,Vector2.ZERO)
		check(g.level == 6 and g.District.LEVELS[g.level].title == "Deadwater Beach","Q twice selects beach from Willow Park")
		g.start()
		check(g.remaining == 17 and g.WAVES.size()==11,"20 slots including 3 starters; 11 waves")
	if failed:
		g.free()
		quit(1)
		return
	check(c.stars[6]==0,"Empty beach rating")
	g.endless.active = false
	var m = g.mission
	var map = g.district
	var beach = map.beach
	check(map.street.find_children("Hotel*","MeshInstance3D",false,false).size()==2,"Waterfront hotels")
	check(map.street.find_children("*","Label3D",true,false).filter(func(n): return n.text=="CLOSED").size()==2,"Closed restaurants")
	for primary in m.OFF:
		m.choice = primary
		m.extra = (primary+1)%m.OFF
		g.start()
		check(not beach.high,"New run clears flood")
		for task in m.contracts():
			task.crew.recruit(g,Vector3(-16,0,-41),0)
		g.loot.drop(g,Vector3(16,0,-17),50,true)
		beach.advance(g,12.0)
		check(beach.high,"High tide at 12 seconds")
		for task in m.contracts():
			for p in task.points:
				check(not map.route(Vector2.ZERO,Vector2(p.x,p.z)).is_empty(),"Reach mission %s marker %s" % [task.choice,p])
			for actor in task.crew.members:
				check(not beach.channels.any(func(r): return r.has_point(Vector2(actor.position.x,actor.position.z))),"Follower stays dry")
		for item in g.loot.items:
			check(not beach.channels.any(func(r): return r.has_point(Vector2(item.node.position.x,item.node.position.z))),"Cash stays dry")
		beach.advance(g,8.0)
		check(not beach.high and map._clear(Vector2(-16,-20),Vector2(-16,-14)),"Open at 20 seconds")
		beach.advance(g,12.0)
	g.free()
	await create_timer(0.2).timeout
	print("Beach interactions: ", "FAILED" if failed else "OK")
	quit(int(failed))
