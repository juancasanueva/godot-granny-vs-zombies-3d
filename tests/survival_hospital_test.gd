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
	var ward = world.get_node("Ravenwood/Hospital")
	for name in ["GeneralEntrance","EmergencyEntrance","WardWindows","TriageWall","TriageFloor",
			"EvacStairs","RescueDeck","LandingCircle","AirHandler","DistressBeacon","AidCabinet","AidStock"]:
		var part = ward.find_child(name,true,false)
		check(part is MeshInstance3D and part.mesh is ArrayMesh,"Hospital Blender mesh: "+name)
	for name in ["RadiologyPanel","VitalsPanel"]:
		var panel = ward.find_child(name,true,false)
		check(panel is MeshInstance3D and panel.mesh is ArrayMesh and
			panel.get_parent().has_node("TriageWall") and
			(panel.get_parent().position.x<0)==(name=="RadiologyPanel"),
			name+" mounts on its own triage wall, clear of the stairway")
	if failed:
		world.free()
		quit(1)
		return
	var stairs = ward.get_node("EvacStairs")
	var pad = ward.get_node("LandingCircle")
	var board = town.sites.board.p
	var deck = ward.get_node("RescueDeck")
	check(town.ROOF.size==Vector2(18,12) and town.ROOF.end.y==town.STAIRS.position.y,
		"The wider last stand deck meets the stair landing")
	check(is_equal_approx(deck.get_aabb().size.z*deck.scale.z,town.ROOF.size.y)
		and deck.position==Vector3(0,town.RISE,town.ROOF.get_center().y),"Deck mesh fits the battleground")
	for side in [-1,1]:
		var edge = Vector2(side*8,-87)
		check(town.height(edge)==town.RISE and not town.path(board,edge).is_empty(),"Use the extra roof space")
		check(not town.passable(edge,edge+Vector2.UP*2)
			and not town.passable(Vector2(side*8,-77),Vector2(side*8,-75)),"No gaps in the parapet")
	for spawn in town.spawns:
		check(not town.ROOF.has_point(spawn),"No patrols spawn on the helipad")
	check(is_equal_approx(stairs.get_aabb().end.y,town.RISE),"Last step meets the landing")
	check(pad.position.is_equal_approx(Vector3(board.x,town.RISE,board.y)),"H marks the boarding site")
	check(is_equal_approx(ward.get_node("beacon").position.y,town.RISE) and ward.get_node("hospital").position.y==0,
		"Beacon on roof, first aid in lobby")
	for id in ["stairs","hospital","beacon","board"]:
		check(not town.path(town.sites.hospital_main.p,town.sites[id].p).is_empty(),"Reach "+id)
	var s = {pos=town.sites.hospital.p,doors=town.initial_doors,lights={},loot={hospital=["Medicine"]},
		outage=false,time=0.0,stories={},storm={intensity=0.0}}
	var camera = Vector3(8,12,-60)
	town.sync(s,camera)
	var stock = ward.get_node("hospital/AidStock")
	var lamp = ward.get_node("beacon/SignalLight")
	check(stock.visible and lamp.light_energy==.75,"Stocked cabinet, standby beacon")
	s.loot.hospital.clear()
	s.countdown = 90
	town.sync(s,camera)
	check(not stock.visible and ward.get_node("hospital/AidCabinet").visible,"Loot leaves cabinet behind")
	check(lamp.light_energy>.75,"Beacon lights up on signal")
	s.pos = Vector2(.6,-71)
	town.sync(s,Vector3(10,12,-56))
	check(not ward.get_node("GeneralEntrance").visible,"Canopy clears Granny's head at the stair landing")
	world.free()
	print("Ravenwood hospital: ","FAILED" if failed else "OK")
	quit(int(failed))
