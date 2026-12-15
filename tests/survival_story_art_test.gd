extends SceneTree

const Actions = preload("res://survival/actions.gd")
const PARTS = {
	"survivor":["RescueCase","StrandedSurvivor"], "cat":["TravelBasket","Mittens"],
	"restore":["Transformer","Switchgear"], "diary":["WritersDesk","OpenDiary"],
	"cache":["TrailChest","TrailPack"], "origin":["LabCabinet","OutbreakFiles"],
}

var failed := false
var town = preload("res://survival/town.gd").new()
var actions = Actions.new()
var s = {doors={},broken={},lights={},loot={},outage=false,time=0.0,stories={},stash={},drops={},refuge="",hidden=""}
var panel := "play"
var game = self

func target():
	return actions.target(self)

func sound(_name):
	pass

func say(_text):
	pass

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	town.generate(413)
	s.doors = town.initial_doors
	var solids = town.solids.duplicate()
	var world := Node3D.new()
	town.build(world,preload("res://cast.gd").new())
	check(solids==town.solids,"Story dressing preserves the seeded town solids")
	for id in Actions.STORIES:
		var site = town.sites[id]
		var base = world.get_node("Ravenwood/"+town.zone(site.center)+"/"+id)
		check(Vector2(base.position.x,base.position.z).is_equal_approx(site.center),"Seeded site: "+id)
		s.pos = site.p
		var camera = Vector3(s.pos.x+10,10,s.pos.y+12)
		town.sync(s,camera)
		check(town.walkable(site.p) and not town.walkable(site.center) and target().get("id")==id,"Clear approach to "+id)
		var stand = base.get_node_or_null(PARTS[id][0])
		var item = base.get_node_or_null(PARTS[id][1])
		var badge = base.get_node_or_null("StoryMarker")
		check(stand is MeshInstance3D and stand.mesh is ArrayMesh,"Blender base: "+id)
		check(item is MeshInstance3D and item.mesh is ArrayMesh,"Blender pickup: "+id)
		check(badge is Label3D and badge.text==str(Actions.STORIES.keys().find(id)+1),"Map number: "+id)
		if not (stand and item and badge):
			continue
		var height = badge.position.y
		check(badge.visible and item.visible and height>item.get_aabb().end.y,"Available: "+id)
		s.time += .4
		town.sync(s,camera)
		check(not is_equal_approx(height,badge.position.y),"Floating badge: "+id)
		actions.handle(self,"use")
		town.sync(s,camera)
		check(s.stories.has(id) and not badge.visible and not item.visible and stand.visible,"Completed: "+id)
		var checkpoint = s.stories
		s.stories = {}
		town.sync(s,camera)
		check(badge.visible and item.visible and stand.visible,"New run: "+id)
		s.stories = checkpoint
		town.sync(s,camera)
		check(not badge.visible and not item.visible and stand.visible,"Restored checkpoint: "+id)
	world.free()
	print("Ravenwood story art: ","FAILED" if failed else "OK")
	quit(int(failed))
