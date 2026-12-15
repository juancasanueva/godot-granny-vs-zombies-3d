extends SceneTree

var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	var town = preload("res://survival/town.gd").new()
	town.generate(413)
	var world := Node3D.new()
	town.build(world,preload("res://cast.gd").new())
	var s = {doors=town.initial_doors,lights={},loot={},outage=false,time=0.0,power=false,
		stories={},storm={intensity=0.0}}
	for id in ["shop","mall"]:
		var shop = id=="shop"
		var building = world.find_child(id+"_building",true,false)
		var district = building.get_parent()
		var roof = building.get_node("Roof")
		var facade = roof.get_node_or_null("MarketHall" if shop else "MidnightArcade")
		var stock = district.get_node(id).get_node_or_null("MarketHarvest" if shop else "MidnightBags")
		var counter = district.get_node(id).get_node_or_null("MarketBin" if shop else "MidnightCounter")
		var shelves = district.find_children("MarketAisle" if shop else "MidnightAisle","MeshInstance3D",true,false)
		check(shelves.size()==2,id+" dresses both shelf footprints")
		for part in [facade,counter,stock]+shelves:
			check(part is MeshInstance3D and part.mesh is ArrayMesh,id+" uses Blender retail meshes")
		var displays = ["MarketProduce","MarketChiller"] if shop else ["MidnightSneaker","MidnightBoutique"]
		for i in displays.size():
			var display = district.find_child(displays[i],true,false)
			check(display is MeshInstance3D and display.mesh is ArrayMesh and
				display.get_parent().position==building.position+Vector3(-3 if i==0 else 3,0,-4),
				displays[i]+" follows its north wall cutaway")
		var panels = district.find_children("MarketLiner*" if shop else "MidnightLiner*","MeshInstance3D",true,false)
		check(panels.size()==7,id+" lines the full wall spans and both sides of the divider")
		if failed:
			continue
		var signs = roof.find_children("*","Label3D",true,false)
		check(signs.size()==1 and signs[0].text==town.buildings[id].title.to_upper(),id+" sign")
		s.loot[id] = ["Water"]
		s.pos = town.sites[id+"_south"].center + Vector2(0,3)
		town.sync(s,Vector3(s.pos.x+9,12,s.pos.y+15))
		check(roof.visible and not stock.get_parent().visible,id+" hides the unexplored stock")
		s.pos = town.sites[id].p
		town.sync(s,Vector3(s.pos.x+9,12,s.pos.y+15))
		check(not roof.visible and stock.get_parent().visible and stock.visible,id+" cuts away to stocked room")
		s.loot[id].clear()
		town.sync(s,Vector3(s.pos.x+9,12,s.pos.y+15))
		check(not stock.visible and counter.visible,id+" leaves the display when searched")
	world.free()
	print("Ravenwood retail: ","FAILED" if failed else "OK")
	quit(int(failed))
