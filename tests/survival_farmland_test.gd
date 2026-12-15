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
	var farm = root_3d.get_node("Ravenwood/Farmland")
	var s = {pos=town.sites.farm.p,doors=town.initial_doors,lights={},loot={farm=["Apple"]},
		outage=false,time=0.0}
	var camera = Vector3(12,12,12)
	town.sync(s,camera)
	for model in ["RedBarn","HayStack","OrchardTractor","StoneWell","AppleCrate","Apples",
			"Pumpkins","Cabbages","SweetCorn","Carrots"]:
		var part = farm.find_child(model,true,false)
		check(part is MeshInstance3D and part.mesh is ArrayMesh,"Blender detail: "+model)
	if failed:
		root_3d.free()
		quit(1)
		return
	var barn = farm.find_child("RedBarn",true,false)
	var at = Vector2(barn.position.x,barn.position.z)
	check(not town.walkable(at) and town.walkable(town.arrival(at)),"Barn has solid walls and safe arrivals")
	check(town.walkable(town.sites.well.p) and town.path(s.pos,town.sites.well.p).size()>0,
		"Unobstructed access from the apple crate to the well")
	check(farm.get_node("farm/Apples").visible,"Visible produce while stocked")
	s.loot.farm.clear()
	s.pos = at+Vector2.UP*1.77
	town.sync(s,Vector3(s.pos.x,12,s.pos.y+12))
	check(not farm.get_node("farm/Apples").visible and farm.get_node("farm/AppleCrate").visible,
		"Searching the last supply leaves the wooden crate")
	check(barn.transparency>0.95,"See Granny behind the barn")
	s.pos = town.sites.well.p
	town.sync(s,camera)
	check(barn.transparency==0,"Barn returns when clear of Granny")
	root_3d.free()
	print("Ravenwood farmland: ","FAILED" if failed else "OK")
	quit(int(failed))
