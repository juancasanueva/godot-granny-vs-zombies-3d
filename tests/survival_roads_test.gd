extends SceneTree

var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	var town = load("res://survival/town.gd").new()
	for seed_value in 24:
		town.generate(seed_value)
		var doors = town.initial_doors.duplicate()
		for id in doors:
			if doors[id] == 0:
				doors[id] = 1
		town.apply(doors)
		for p in town.spawns:
			check(town.walkable(p), "Roadside cover leaves patrol starts open")
		for prop in town.props:
			if not prop.kind.begins_with("Road"):
				continue
			check(town.walkable(prop.rect.get_center()) == (prop.kind=="RoadCone"),
				"Only loose cones are passable: " + prop.kind)
			for other in town.props:
				if other != prop and prop.rect.intersects(other.rect):
					check(false, "%s overlaps %s" % [prop, other])

	var parent := Node3D.new()
	town.build(parent, load("res://cast.gd").new())
	var home = parent.get_node("Ravenwood/Granny's house")
	for model in ["Roadblock", "Cone", "FireBarrel", "StopSign"]:
		check(home.find_child(model + "*",true,false) != null, "Visible from home: " + model)
	for model in ["BurntCar", "BurntVan", "BurntPickup"]:
		var wreck = parent.find_child(model + "*",true,false)
		check(wreck and wreck.has_node("Flame"), "Burning wreck: " + model)
	for id in town.sites:
		if town.sites[id].kind == "alarm":
			var car = parent.find_child(id,true,false)
			check(car and car.has_node("Headlights"), "Headlights: " + id)
	var signals = parent.find_children("LitLens*", "MeshInstance3D", true, false)
	check(signals.size() >= 4, "Paired signals at city junctions")
	if not failed:
		var s = {pos=town.start, doors=town.initial_doors, lights={}, loot={}, outage=false, time=0.0}
		var camera := Vector3(12,12,12)
		town.sync(s,camera)
		var lens = signals.front()
		var before = lens.material_override
		var drum = home.get_node("FireBarrel/Firelight")
		var energy = drum.light_energy
		var flame = parent.find_child("BurntCar",true,false).get_node("Flame")
		var time = flame.get_instance_shader_parameter("burn_time")
		s.time += 5.0
		town.sync(s,camera)
		check(lens.visible and lens.material_override != before, "Signal changes with the game clock")
		check(drum.light_energy != energy, "Barrel flickers")
		check(flame.get_instance_shader_parameter("burn_time") != time, "Wreck fire animates")
		s.outage = true
		town.sync(s,camera)
		check(signals.all(func(light): return not light.visible), "Outage darkens traffic lights")
		check(drum.visible and flame.visible, "Fires survive the outage")
	parent.free()
	print("Survival roads: ", "FAILED" if failed else "OK")
	quit(int(failed))
