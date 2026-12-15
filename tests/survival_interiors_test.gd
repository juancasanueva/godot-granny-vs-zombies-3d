extends SceneTree

var failed := false

func check(ok,rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	var town = preload("res://survival/town.gd").new()
	town.generate(413)
	var world = Node3D.new()
	town.build(world,preload("res://cast.gd").new())
	var s = {doors=town.initial_doors.duplicate(),lights={},loot={},outage=false,time=0.0}
	for id in ["school","police_cache","gas","shop","mall","downtown","hospital"]:
		var district = world.get_node("Ravenwood/"+town.zone(town.rooms[id].get_center()))
		var openings = ["_main","_side"] if id=="hospital" else ["_north","_south","_window"]
		s.pos = town.sites[id].p
		var camera = Vector3(s.pos.x+9,12,s.pos.y+15)
		for suffix in openings:
			var key = id+suffix
			var panel = district.find_child(key+"_panel",true,false)
			var model = panel.get_child(0)
			check(model is MeshInstance3D and model.mesh is ArrayMesh,key+" has a modeled panel")
			s.doors[key] = 3
			town.sync(s,camera)
			check(panel.visible and panel.get_node("Barricade").visible,key+" still shows the barricade")
			s.doors[key] = 1
			town.sync(s,camera)
			check(not panel.visible,key+" opens completely")
		if id!="hospital":
			var key = id+"_light"
			var fixture = district.get_node(key)
			var light = fixture.find_children("*","OmniLight3D",false,false).front()
			check(fixture.get_child(0).mesh is ArrayMesh and not light.visible,key+" modeled and off")
			s.lights[key] = true
			town.sync(s,camera)
			check(light.visible,key+" switches on")
	world.free()
	print("Survival interior fittings: ","FAILED" if failed else "OK")
	quit(int(failed))
