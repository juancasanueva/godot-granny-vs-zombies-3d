extends SceneTree

var failed := false
var district = preload("res://district.gd").new()
var hero := Node3D.new()
var effects = self
var shake := 0.
var explosions := 0
var sparks := 0
var sounds := []

func sound(id):
	sounds.append(id)

func detonate(_position,_radius):
	explosions += 1

func spray(_position,_color,count):
	sparks += count

func check(ok,rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	call_deferred("run")

func run():
	root.add_child(hero)
	var script = load("res://station_scenery.gd")
	if not script or not script.can_instantiate():
		quit(1)
		return
	var scene = script.new()
	district.street = district.group(root)
	district._load_models()
	district.extent = Vector2(56,28)
	district.center = Vector2(0,-28)
	scene.build(district)
	district._build_grid()
	for kind in ["ClockHall","Luggage","VendingMachine","DepartureBoard","TicketBooth"]:
		check(district.street.find_child(kind+"*",true,false) != null,"Station landmark: "+kind)
	for engine in [true,false]:
		var car = scene.train_car(district.street,engine)
		var bounds = car.get_aabb()
		check(abs(bounds.position.y)<0.02 and abs(bounds.size.x-8)<0.15 and abs(bounds.size.z-2.8)<0.15,"Train fits the rails")
		check(not engine or car.get_child(0).position.x>3,"Headlight faces forward")
	for rect in district.obstacles:
		for z in [-9,-47]:
			check(abs(rect.get_center().y-z)-rect.size.y/2>2.2,"Keep train path open")
			for x in [-8,8]:
				check(not rect.intersects(Rect2(x-2.6,z-8,5.2,16)),"Keep underpasses open: "+str(rect))
		for x in [-36,0,36]:
			for z in [-42,-14]:
				check(not rect.grow(2).has_point(Vector2(x,z)),"Keep stops open: "+str(rect))
	var board = scene.boards.front()
	scene.step(1.,0.1)
	var before = board.label.modulate
	scene.step(1.1,0.1)
	check(before != board.label.modulate and board.label.text.contains("DEPARTURES"),"Flickering departure board")
	scene.set_power(false)
	scene.step(2.,0.1)
	check(not board.label.visible and not board.glow.visible,"Blackout overrides flicker")
	scene.set_power(true)
	check(board.label.visible and board.glow.visible,"Power resumes")
	var initial = district.obstacles.size()
	for booth in scene.booths:
		var end = booth.node.position + Vector3.UP
		var start = end + Vector3.BACK*2
		var cell = district._cell_projection(booth.rect.get_center())
		var hit = scene.first_hit(start,end,null)
		check(hit and hit.gate.booth and hit.gate == booth,"Nearest booth intercepts a hit")
		check(scene.first_hit(start,end,{point=start}).point == start,"Keep nearer intercept")
		scene.sight_lines(end+Vector3.FORWARD*2,start)
		check(booth.node.transparency>0.5,"Fade foreground booth")
		scene.hit(self,booth,1)
		check(booth.hp == booth.max_hp-1 and sounds.back()=="clang" and sparks>0 and district.grid.is_point_solid(cell),"Damage without opening a path")
		var count = explosions
		scene.blast(self,end,1.)
		check(not booth.node.visible and not district.grid.is_point_solid(cell) and not scene.first_hit(start,end,null),"Blast clears booth, shots and pathfinding")
		check(explosions == count+1 and sounds.back()=="boom","One explosion per booth")
	scene.reset(district)
	check(scene.booths.size()>=2 and district.obstacles.size()==initial,"Replay restores obstacles")
	for booth in scene.booths:
		check(booth.node.visible and booth.node.transparency==0 and booth.hp==booth.max_hp and district.grid.is_point_solid(district._cell_projection(booth.rect.get_center())),"Booth restored")
	print("Station scenery: ","FAILED" if failed else "OK")
	quit(int(failed))
