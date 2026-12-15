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
	var yard = world.get_node("Ravenwood/Industrial area")
	for name in ["RelayMast","DieselGenerator","RadiatorFan","RadioDesk","ToolChest","ToolSet",
			"Switchgear","Crawler","SteelSkip","ServiceYard"]:
		var part = yard.find_child(name,true,false)
		check(part is MeshInstance3D and part.mesh is ArrayMesh,"Industrial Blender mesh: "+name)
	if failed:
		world.free()
		quit(1)
		return
	var s = {pos=town.sites.tower.p,doors=town.initial_doors,lights={},loot={tower_cache=["Tape"]},
		outage=false,time=0.0,power=false,stories={},storm={intensity=0.0}}
	var camera = Vector3(s.pos.x+9,12,s.pos.y+15)
	town.sync(s,camera)
	for id in ["power","tower","restore","tower_cache"]:
		var site = town.sites[id]
		var base = yard.get_node(id)
		check(Vector2(base.position.x,base.position.z).is_equal_approx(site.center),"Model at "+id)
		var bridge = town.zones["Industrial area"]+Vector2.UP*13
		check(town.walkable(site.p) and not town.walkable(site.center) and not town.path(bridge,site.p).is_empty(),
			"Clear approach to "+id)
	var mast = yard.find_child("RelayMast",true,false)
	s.pos = Vector2(-26,-52.6)
	town.sync(s,Vector3(-17,12,-37.6))
	check(mast.transparency==0,"Don't hide a tower behind the player")
	var fan = yard.get_node("power/RadiatorFan")
	s.time += .125
	town.sync(s,camera,.125)
	check(fan.rotation.z==0,"Idle generator fan stays still")
	var tools = yard.get_node("tower_cache/ToolSet")
	var live = yard.get_node("tower/RadioSignal")
	var panel = yard.get_node("restore/Switchgear")
	check(tools.visible and panel.visible and not live.visible,"Stocked toolbox, available substation, idle radio")
	s.power = true
	s.loot.tower_cache.clear()
	s.stories.restore = true
	s.pos = Vector2(-26,-55.5)
	town.sync(s,Vector3(-26,12,-43),.125)
	check(fan.rotation.z!=0,"Fan spins after starting the generator")
	check(live.visible and yard.get_node("power/Running").visible,"Generator brings radio online")
	check(not tools.visible and yard.get_node("tower_cache/ToolChest").visible,"Searching removes only the tools")
	check(not panel.visible and yard.get_node("restore/Transformer").visible,"Restoring leaves a solid transformer")
	check(mast.transparency>.95,"Tower clears the view of Granny")
	s.pos = town.sites.tower.p
	town.sync(s,camera)
	check(mast.transparency==0,"Tower returns when the camera is clear")
	world.free()
	print("Ravenwood industrial area: ","FAILED" if failed else "OK")
	quit(int(failed))
