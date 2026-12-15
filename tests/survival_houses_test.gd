extends SceneTree

var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	run.call_deferred()

func run():
	var town = preload("res://survival/town.gd").new()
	town.generate(413)
	var root_3d = Node3D.new()
	root.add_child(root_3d)
	town.build(root_3d,preload("res://cast.gd").new())
	var world = root_3d.get_node("Ravenwood")
	var district = world.get_node("Granny's house")
	var roof = district.get_node("home_building/Roof")
	var cottages = world.find_children("Boarded*","MeshInstance3D",true,false)
	var refuges = world.find_children("RefugeCabin","MeshInstance3D",true,false)
	var designs = {}
	for house in cottages:
		designs[house.mesh] = true
	check(cottages.size()==12 and designs.size()>=3,"Varied boarded houses at every sealed lot")
	check(refuges.size()==4,"Four recognisable refuge cabins")
	check(roof.has_node("GrannyRoof"),"Detailed roof on Granny's playable home")
	var pantry = district.get_node_or_null("home/GrannyPantry")
	var stock = district.get_node_or_null("home/Stock")
	var door = district.find_child("home_south_panel",true,false)
	var siding = roof.get_node_or_null("GrannySiding")
	var bed = district.get_node_or_null("home_bed/GrannyBed")
	for piece in [siding,door.get_node_or_null("GrannyDoor"),
			district.get_node_or_null("home_building/GrannyFloor"),pantry,stock,
			district.get_node_or_null("home_hide/GrannyWardrobe"),bed,
			district.get_node_or_null("home_light/GrannyLamp"),district.find_child("GrannyTelevision",true,false)]:
		check(piece is MeshInstance3D and piece.mesh is ArrayMesh,"Blender exterior and furnishings at Granny's house")
	if failed:
		root_3d.free()
		quit(1)
		return
	var s = {pos=town.start,doors=town.initial_doors.duplicate(),lights={},loot={home=["Bottle"]},outage=true,time=0.0}
	for p in [town.start,Vector2(0,7),town.start]:
		s.pos = p
		town.sync(s,Vector3(p.x+5,9,p.y+5))
		check(bed.is_visible_in_tree()==(p==town.start) and siding.is_visible_in_tree()==(p!=town.start),
			"Swap the bedroom and exterior when leaving and returning home")
	var camera = Vector3(10,11,14)
	town.sync(s,camera)
	check(not roof.visible and pantry.get_parent().visible and stock.visible,"Exterior lifts away to reveal the stocked pantry")
	var bedroom_wall = district.get_node_or_null("BedroomWall")
	check(bedroom_wall and bedroom_wall.scale.y<.3,"Expose the bedroom at spawn")
	s.pos = Vector2(3.2,2.1)
	town.sync(s,Vector3(10,6,12))
	check(bed.transparency==0,"Keep the quilt visible at the hide spot")
	s.loot.home.clear()
	s.doors.home_south = 1
	s.lights.home_light = true
	town.sync(s,camera)
	check(not stock.visible and pantry.visible,"Searching removes preserves but leaves the pantry")
	check(not door.visible,"Open door clears the entrance")
	check(district.get_node("home_light").find_children("*","OmniLight3D",false,false).front().visible,"Home lamp switches on")
	camera = Vector3(0,12,12)
	for cabin in refuges:
		var base = cabin.get_parent()
		var site = town.sites[base.name]
		s.pos = site.p
		town.sync(s,base.position+Vector3(10,11,14))
		check(cabin.transparency==0,"Keep the refuge visible at its front door")
		check(base.get_node("RefugeLight").visible,"Green beacon survives a blackout")
		check(site.kind=="safe" and town.walkable(site.p) and site.p.y>site.center.y,
			"Clear approach to the refuge door")
	for house in cottages+refuges:
		var center = house.get_parent().position
		var p = Vector2(center.x,center.z)
		check(not town.walkable(p),"House sits on a solid footprint")
		s.pos = p+Vector2.UP*2.15
		town.sync(s,center+camera)
		check(house.transparency>.95,"Fade layered siding behind Granny")
		s.pos = p+Vector2.DOWN*2.15
		town.sync(s,center+camera)
		check(house.transparency==0,"Restore house as Granny steps in front")
	# Behind the east fence a tower used to fill the camera near the canal cottages.
	s.pos = Vector2(35,-67)
	town.sync(s,Vector3(45,11,-55))
	var tower = world.find_children("CityTower*","MeshInstance3D",false,false).filter(
		func(t): return t.position.x>0 and t.position.z==-61).front()
	check(not tower.visible,"Backdrop can't cover the cottage approach")
	check(roof.visible,"Granny's roof returns from outside")
	check(bedroom_wall and bedroom_wall.scale.y==1,"Bedroom wall closes with the roof")
	root_3d.free()
	print("Ravenwood houses: ","FAILED" if failed else "OK")
	quit(int(failed))
