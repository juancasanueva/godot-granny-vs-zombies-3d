extends SceneTree

var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func on_road(town, rect):
	for center in town.zones.values():
		if rect.intersects(Rect2(center-Vector2.ONE*9.5,Vector2.ONE*19)):
			return false
	return town.bounds.encloses(rect)

func _initialize():
	var town = preload("res://survival/town.gd").new()
	town.generate(413)
	var gates = []
	var cones = 0
	for prop in town.props:
		if prop.kind=="RoadBarrier":
			gates.append(prop)
		elif prop.kind=="RoadCone":
			cones += 1
		else:
			continue
		check(on_road(town,prop.rect),"Keep the entire "+prop.kind+" on asphalt")
	check(gates.size()>=10 and cones>=2*gates.size(),"More marked closures across the street network")
	if failed:
		quit(1)
		return
	var world := Node3D.new()
	town.build(world,preload("res://cast.gd").new())
	var patrol = preload("res://survival/patrol.gd").new()
	var gate = gates.front()
	var start = gate.rect.get_center()
	var s = {pos=start+Vector2.DOWN*2.7,hard=false,run_seed=413,time=0.0,health=100,
		hidden="",refuge="",crouch=false,running=false,lit=false,dark=false,sounds=[],
		enemies=[],detected=0,avoided=0,doors=town.initial_doors,lights={},loot={},outage=false}
	_granny(town,world,gate,s.duplicate(true))
	town.restore_roadblocks(s)
	var bystander = {p=start+Vector2.RIGHT*2.5,route=[],retry=0.0}
	s.enemies.append(bystander)
	check(not town.shove(s,start,start,.05),"Never push a gate into another actor")
	bystander.p = start+Vector2.UP*3.0
	bystander.route = [bystander.p+Vector2.UP]
	check(town.shove(s,start,start,.05),"Clear shoulder permits a push")
	check(not bystander.route.is_empty(),"Unrelated patrols keep their routes")
	s.enemies.clear()
	s.erase("roadblocks")
	town.restore_roadblocks(s)
	patrol.setup(s,town)
	s.enemies.resize(1)
	var e = s.enemies.front()
	e.p = start+Vector2.UP*2.9
	e.state = "chasing"
	e.confirmed = true
	e.goal = s.pos
	e.expires = 12.0
	var camera = Vector3(12,12,12)
	town.sync(s,camera)
	var model = world.get_node("Ravenwood/Granny's house/Roadblock")
	check(is_equal_approx(model.position.y,-.04),"Gate rests on asphalt")
	check(not town.passable(e.p,s.pos) and not town.clear(e.p,s.pos),"Closed roadblock provides cover")
	var origin = e.p
	for frame in 65:
		s.time += .05
		patrol.step(s,town,.05)
		town.sync(s,camera)
		if frame==0:
			check(gate.rect.get_center()==start,"No remote shoves")
		check(town.walkable(e.p) and town.walkable(s.pos),"Do not trap actors in a moving gate")
		check(on_road(town,gate.rect),"Shove stays on asphalt")
		check(gate.rect.get_center().is_equal_approx(Vector2(model.position.x,model.position.z)),
			"Collision and rendered barricade move together")
	var end = gate.rect.get_center()
	check(start.distance_to(end)>1.7 and e.p.y>start.y+1,"Pursuer pushes through the closure")
	check(town.passable(origin,s.pos) and town.clear(origin,s.pos) and town.path(origin,s.pos).size()==1,
		"Clear the old sight line and route")
	check(not town.walkable(end) and gate.rect in town.solids,"Displaced gate is still solid")
	if not failed:
		town.generate(413)
		town.restore_roadblocks(s)
		check(town.walkable(start) and not town.walkable(end),"Resume restores displaced roadblock")
		town.restore_roadblocks({doors=s.doors})
		check(not town.walkable(start) and town.walkable(end),"Earlier checkpoints restore original placement")
	world.free()
	print("Survival roadblocks: ","FAILED" if failed else "OK")
	quit(int(failed))

func _granny(town,world,gate,s):
	var actions = preload("res://survival/actions.gd").new()
	var r = {town=town,s=s,game={touch=null}}
	s.merge({distance=0.,stride=0.,step_in=100.,storm={intensity=0.},exhausted=false})
	var initial = s.duplicate(true)
	var camera = Vector3(12,12,12)
	var home = world.get_node("Ravenwood/Granny's house")
	var model = home.get_node("Roadblock")
	var p = gate.rect.get_center()
	s.pos = p+Vector2.UP*1.1
	town.sync(s,camera)
	for i in 20:
		actions.walk(r,.025,Vector2.DOWN,false)
		town.sync(s,camera,.025)
		check(town.walkable(s.pos),"Granny never overlaps the barrier")
	var pushed = gate.rect.get_center()
	check(pushed.y>p.y+1 and s.pos.y>p.y and is_equal_approx(pushed.y,model.position.z),
		"Granny slides a gate forward and follows it through the old obstruction")
	check(town.walkable(p) and not town.walkable(pushed),"Gate collision follows repeated pushes")
	var save = s.duplicate(true)
	s.pos = pushed+Vector2.DOWN*1.0
	for i in 8:
		actions.walk(r,.025,Vector2.UP,false)
	check(gate.rect.get_center().y < pushed.y-.3,"Push the same gate back from the other side")
	town.sync(s,Vector3(s.pos.x+9,12,s.pos.y+15))
	check(model.scale.y==1 and model.get_node("Placard").transparency==0,
		"A barricade pushed away from the camera stays upright and visible")
	town.restore_roadblocks(save)
	check(gate.rect.get_center().is_equal_approx(pushed),"Resume a player-pushed gate")
	check(town.shove(save,p,pushed,.05),"Zombies can still shove a gate Granny moved")
	if save.has("roadblocks"):
		town.slide_roadblocks(save,1.)
		check(gate.rect.get_center().is_equal_approx(pushed+Vector2.RIGHT*town.SHOVE),
			"Zombie shove starts from the new gate position")
	s = initial
	r.s = s
	town.restore_roadblocks(s)
	s.pos = p+Vector2.UP*1.0
	s.enemies = [{p=p+Vector2.DOWN*1.0,route=[]}]
	for i in 10:
		actions.walk(r,.025,Vector2.DOWN,false)
	check(town.walkable(s.enemies[0].p) and gate.rect.get_center().y<p.y+.13,"Never crush a bystander")
	var cone = home.find_child("Cone*",true,false)
	var root_node = cone.get_parent()
	var start = root_node.position
	s.pos = Vector2(start.x,start.z-1.1)
	town.sync(s,camera)
	for i in 5:
		actions.walk(r,.025,Vector2.DOWN,false)
		town.sync(s,camera,.025)
	var kicked = root_node.transform
	check(kicked.origin.z>start.z+.2 and cone.basis.y.y<.95,"Moving into a cone kicks and tips it")
	town.sync(s,camera,0.)
	check(root_node.transform==kicked,"Pause stops a sliding cone")
	for i in 40:
		town.sync(s,camera,.025)
	check(root_node.position.z>kicked.origin.z+.5 and cone.basis.y.y<0,"Cone skids to rest on its side")
	var settled = root_node.position
	town.sync(s,camera,.1)
	check(root_node.position==settled,"A settled cone stays put")
