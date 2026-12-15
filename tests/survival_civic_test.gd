extends SceneTree

var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	var town = preload("res://survival/town.gd").new()
	town.generate(413)
	var root_3d = Node3D.new()
	town.build(root_3d,preload("res://cast.gd").new())
	var world = root_3d.get_node("Ravenwood")
	var s = {pos=town.start,doors=town.initial_doors.duplicate(),lights={},loot={},rooms={},outage=false,time=0.0}
	var landmarks = {
		"school":["BellSchool","SchoolLockers","LibraryBooks","TeachersDesk"],
		"police_cache":["Precinct","EvidenceSafe","DispatchRadio","DispatchMat"],
		"gas":["ServiceStation","DrinkCooler","FuelPylon","GarageTile"],
		"downtown":["Apothecary","MedicineCabinet","DispensaryShelf","HerbalRunner"],
	}
	var displays = {
		"school":["OrbitLesson","StudentArt"],
		"police_cache":["CaseBoard","PrecinctShield"],
		"gas":["RepairRack","WheelDisplay"],
		"downtown":["ApothecaryPlaque","EyeChart"],
	}
	for id in landmarks:
		var center = town.rooms[id].get_center()
		var district = world.get_node(town.zone(center))
		var roof = district.get_node(id+"_building/Roof")
		check(district.find_child("StaffWardrobe",true,false)!=null,"Modeled hiding place: "+id)
		s.pos = center+Vector2(0,8)
		s.loot[id] = ["Water"]
		town.sync(s,Vector3(s.pos.x+9,12,s.pos.y+15))
		check(roof.visible,"Visible exterior: "+id)
		for model in landmarks[id]:
			var node = district.find_child(model,true,false)
			check(node is MeshInstance3D and node.mesh is ArrayMesh,"Blender detail: "+model)
		for i in 2:
			var model = displays[id][i]
			var display = district.find_child(model,true,false)
			var wall = center + [Vector2(-5,0),Vector2(-3,-4)][i]
			check(display is MeshInstance3D and display.mesh is ArrayMesh and
				display.get_parent().position.is_equal_approx(Vector3(wall.x,0,wall.y)),
				"Display follows the wall cutaway: "+model)
		if not roof.find_child(landmarks[id][0],true,false):
			check(false,"Facade belongs to the roof cutaway: "+id)
			continue
		s.pos = town.sites[id].p
		s.doors[id+"_south"] = 1
		town.sync(s,Vector3(s.pos.x+9,12,s.pos.y+15))
		check(not roof.visible and not district.find_child(id+"_south_panel",true,false).visible,
			"Clear view of the room and open entrance: "+id)
		check(town.walkable(s.pos) and not town.path(s.pos,center+Vector2.DOWN*5).is_empty(),"Access to "+id)
		var stock = district.get_node(id+"/Stock")
		check(stock.visible and district.get_node(id).visible,"Stock appears inside: "+id)
		s.loot[id].clear()
		town.sync(s,Vector3(s.pos.x+9,12,s.pos.y+15))
		check(not stock.visible and district.get_node(id+"/"+landmarks[id][1]).visible,"Empty fixture stays: "+id)
	var pharmacy = world.get_node("Downtown/downtown_building")
	check(pharmacy.get_node_or_null("Roof/RoofUnit") is MeshInstance3D and
		pharmacy.get_node_or_null("PharmacyTile") is MeshInstance3D,"Modeled pharmacy roof plant and tile floor")
	s.doors.downtown_north = 1
	s.doors.downtown_window = 1
	town.sync(s,Vector3(9,12,-37))
	for opening in ["downtown_window","downtown_south","downtown_north"]:
		var p = town.sites[opening].center
		check(town.passable(p+Vector2.UP,p+Vector2.DOWN),"Clear pharmacy opening: "+opening)
	var station = world.get_node("Gas station")
	var canopy = station.find_child("FuelCanopy",true,false)
	s.pos = Vector2(27.5,5.5)
	town.sync(s,Vector3(36.5,12,20.5))
	check(canopy and not canopy.visible and station.get_node("gas_building/Roof").visible,
		"See Granny at the pumps without removing the shop")
	s.pos.y = 8.0
	town.sync(s,Vector3(36.5,12,23))
	check(canopy and canopy.visible,"Canopy returns beyond the pumps")
	check(station.find_children("PetrolPump","MeshInstance3D",true,false).size()==2,"Two modeled fuel pumps")
	check(town.walkable(town.sites.police.p),"Emergency radio still accessible")
	root_3d.free()
	print("Survival civic landmarks: ","FAILED" if failed else "OK")
	quit(int(failed))
