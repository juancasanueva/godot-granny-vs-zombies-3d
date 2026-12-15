extends SceneTree

var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	var town = preload("res://survival/town.gd").new()
	town.generate(413)
	var solids = town.solids.duplicate()
	var world = Node3D.new()
	town.build(world,preload("res://cast.gd").new())
	var forest = world.get_node("Ravenwood/Forest")
	var camp = town.sites.forest
	check(solids==town.solids and town.walkable(camp.p) and not town.walkable(camp.center),
		"Forest dressing preserves the camping gear approach and original solids")
	for model in ["ForestTrail","ForestSpruce","ForestCedar","ForestAspen","ForestBracken",
			"CampShelter","CampGear"]:
		var part = forest.find_child(model,true,false)
		check(part is MeshInstance3D and part.mesh is ArrayMesh,"Blender forest detail: "+model)
	if not failed:
		var trees = forest.find_children("ForestRoots","MeshInstance3D",true,false)
		check(trees.size()==7,"Every forest fir has a planted root cluster")
		check(forest.find_child("ForestBracken",true,false).material_override is ShaderMaterial,
			"Forest undergrowth follows the wind")
		var tree = forest.find_child("ForestSpruce",true,false)
		var pos = tree.get_parent().position
		var s = {pos=Vector2(pos.x,pos.z-2),doors=town.initial_doors,lights={},loot={forest=["Apple"]},
			outage=false,time=0.0}
		town.sync(s,pos+Vector3(0,8,10))
		check(tree.transparency>.95,"Foreground branches reveal Granny")
		check(forest.get_node("forest/CampGear").visible,"Stocked camp displays gear")
		s.loot.forest.clear()
		s.pos = camp.p
		town.sync(s,Vector3(s.pos.x,12,s.pos.y+12))
		check(tree.transparency==0,"Canopy returns beyond the sight line")
		check(not forest.get_node("forest/CampGear").visible and forest.get_node("forest/CampShelter").visible,
			"Taking the last supply leaves the shelter behind")
	world.free()
	print("Ravenwood forest: ","FAILED" if failed else "OK")
	quit(int(failed))
