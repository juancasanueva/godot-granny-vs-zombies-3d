extends RefCounted

# Local +Z points out the entrance. Collision rectangles use world XZ.
var at: Vector2
var floor_area: Rect2
var units := []
var stool: Node3D
var seat_origin: Vector3
var seat_rect: Rect2
var slide_area: Rect2
var secret: Rect2
var divider: Rect2
var partition: Node3D
var track: Rect2
var shelf: Node3D
var bookcase: Dictionary
var cache: Node3D
var claimed := false
var travel := 0.0
const SLIDE = 2.68
const SEAT_RADIUS = 0.78

func build(map, root, front: Vector2, half: float):
	at = front
	floor_area = Rect2(at-Vector2(half,7),Vector2(2*half,7)).grow(-0.31)
	_container(map,root,half-1.28,true)
	_container(map,root,half-2.85 if half>4 else -1.28,false)
	# Storage spans the rear wall: no inaccessible gap behind a shifted shelf.
	var left = -half+2.35 if half>4 else -half-0.38
	map.obstacles.append(Rect2(at+Vector2(left,-7.38),Vector2(half+0.38-left,2.38)))
	if half < 4:
		return
	var desk = map.group(root,Vector3(left+1.33,0,-5.95))
	map.box(desk,Vector3(0,0.44,0),Vector3(2.42,0.88,1.0),"7c4237")
	map.box(desk,Vector3(0,0.91,0),Vector3(2.52,0.09,1.08),"d89459")
	for x in [-0.59,0.59]:
		map.box(desk,Vector3(x,0.5,0.52),Vector3(1.11,0.62,0.08),"b96b44")
		map.box(desk,Vector3(x,0.6,0.6),Vector3(0.35,0.064,0.1),"f8c779")
		map.tube(desk,Vector3(x,1.14,0),0.17,0.16,0.36,"75b3bc",10)
		map.tube(desk,Vector3(x,1.33,0),0.17,0.17,0.05,"d1a353",10)
	_hideaway(map,root,half)
	# Keep the approach to the front door and the bookcase track clear.
	slide_area = Rect2(at+Vector2(1.46,-3.18),Vector2(half-2.7,1.93))
	seat_origin = Vector3(half-2.16,0,-2.16)
	stool = map.group(root,seat_origin)
	stool.name = "Ottoman"
	map.shade(stool,Vector3.UP*0.055,1.46,1.24)
	for x in [-0.3,0.3]:
		for z in [-0.24,0.24]:
			map.box(stool,Vector3(x,0.15,z),Vector3(0.13,0.3,0.13),"653b30")
			map.ball(stool,Vector3(x,0.73,z),Vector3(0.07,0.034,0.07),"ffce73")
	map.box(stool,Vector3.UP*0.4,Vector3(0.88,0.37,0.72),"9f3550")
	map.box(stool,Vector3.UP*0.57,Vector3(0.96,0.055,0.81),"ffc36c")
	map.box(stool,Vector3.UP*0.66,Vector3(0.94,0.13,0.8),"eb5c61")
	seat_rect = _seat(at+Vector2(seat_origin.x,seat_origin.z))
	map.obstacles.append(seat_rect)

func _container(map,root,x,fridge):
	var height = 2.02 if fridge else 1.44
	var body = "55bdb7" if fridge else "a55c38"
	var trim = "e9ffef" if fridge else "efab5c"
	var node = map.group(root,Vector3(x,0,-5.95))
	node.name = "Fridge" if fridge else "Cabinet"
	map.box(node,Vector3(0,height/2,-0.05),Vector3(1.19,height,0.82),body)
	map.box(node,Vector3(0,height/2,0.37),Vector3(1.03,height-0.18,0.035),"263447")
	for i in 2:
		var y = 0.22+height*i*0.4
		map.box(node,Vector3(0,y,0.41),Vector3(1.04,0.07,0.14),trim)
		for j in 3:
			map.tube(node,Vector3(0.24*j-0.28,y+0.18,0.42),0.081,0.08,0.28,
				["e35b52","f8ce59","79bd77"][j],8)
	var door = map.group(node,Vector3(-0.58,0,0.54))
	map.box(door,Vector3(0.58,height/2,0),Vector3(1.16,height-0.07,0.11),trim)
	map.box(door,Vector3(0.58,height/2,0.066),Vector3(1.0,height-0.23,0.045),body)
	map.box(door,Vector3(0.98,height*0.52,0.17),Vector3(0.08,0.48,0.13),"ffdf9a")
	if fridge:
		map.box(door,Vector3(0.58,1.42,0.1),Vector3(1.15,0.055,0.06),"27555c")
		var note = map.box(door,Vector3(0.35,1.01,0.11),Vector3(0.33,0.39,0.035),"fff3ab")
		note.rotation.z = -0.2
		map.ball(door,Vector3(0.37,1.14,0.14),Vector3.ONE*0.12,"ee4345")
	else:
		map.box(node,Vector3.UP*height,Vector3(1.34,0.12,1.07),"efab5c")
		for y in [0.18,1.2]:
			map.box(door,Vector3(0.58,y,0.1),Vector3(0.97,0.06,0.03),trim)
	var led = map.box(node,Vector3(0,height+0.051,0.39),Vector3(0.44,0.068,0.12),"+80ffbf")
	units.append({node=node,door=door,led=led,open=false,fridge=fridge,
		title="SEARCH FRIDGE" if fridge else "SEARCH CABINET"})

func _hideaway(map,root,half):
	var left = -half
	secret = Rect2(at+Vector2(left-0.38,-7.38),Vector2(3.51,3.75))
	divider = Rect2(at+Vector2(left+2.35,-7.38),Vector2(0.78,3.48))
	track = Rect2(at+Vector2(left+2.35,-5.0),Vector2(3.29,1.37))
	map.obstacles.append(secret)
	partition = map.group(root,Vector3(left+2.74,0,-5.55))
	map.box(partition,Vector3.UP*1.1,Vector3(0.18,2.2,2.91),"643e41")
	var x = left+1.41
	cache = map.group(root,Vector3(x,0,-5.52))
	cache.name = "SecretCache"
	map.box(cache,Vector3(0,0.07,0),Vector3(2.28,0.05,2.26),"672965")
	map.box(cache,Vector3(0,0.10,0),Vector3(2.10,0.025,2.1),"d39137")
	map.light(cache,Vector3.UP*1.5,"ffd071",2.5,2.8)
	for i in 3:
		for j in 3-i:
			map.box(cache,Vector3(0.49*(j-1+i*0.5),0.23+i*0.2,-0.24),Vector3(0.46,0.19,0.74),"+ffb82c")
	# The top panel hides the entire stash, even in the overhead view.
	var cover = map.box(root,Vector3(x,2.21,-5.57),Vector3(2.7,0.15,2.85),"785348")
	shelf = map.group(root,Vector3(x,0,-4.23))
	shelf.name = "SlidingBookcase"
	map.box(shelf,Vector3(0,1.1,-0.19),Vector3(2.55,2.2,0.14),"542939")
	for side in [-1,1]:
		map.box(shelf,Vector3(side*1.24,1.13,0),Vector3(0.11,2.25,0.53),"ad6843")
	for i in 5:
		map.box(shelf,Vector3(0,0.14+i*0.52,0),Vector3(2.6,0.105,0.54),"cb8353")
		if i == 4:
			break
		for j in 10:
			var height = 0.28+0.035*((i*2+j)%5)
			var color = ["597bb1","b74741","f6c55a","4b9d91","99609b","eee4bd"][(j+i*3)%6]
			map.box(shelf,Vector3(-1.04+j*0.23,0.19+i*0.52+height/2,0.06),Vector3(0.2,height,0.32),color)
	for z in [-4.3,-4.01]:
		map.box(root,Vector3(x+1.34,0.061,z),Vector3(5.15,0.04,0.046),"c0975b")
	map.box(shelf,Vector3(0.76,1.17,0.29),Vector3(0.48,0.072,0.07),"+ffe466")
	bookcase = {node=shelf,title="SLIDE BOOKCASE",cover=cover,x=x}
	cache.hide()

func nearby(pos: Vector3) -> Dictionary:
	if not floor_area.has_point(Vector2(pos.x,pos.z)):
		return {}
	var action := {}
	var nearest := 1.96
	for unit in units:
		var offset = pos-unit.node.global_position
		var distance = offset.length()
		if offset.z > 0.5 and distance < nearest:
			action = unit
			nearest = distance
	if shelf and travel < 1:
		var offset = pos-shelf.global_position
		if offset.z>0 and absf(offset.x)<1.53 and offset.z<minf(nearest,1.8):
			return bookcase
	return action

func use(game,action):
	if action == bookcase:
		if travel>0 or _occupied(game,track):
			return
		game.district.add_block(track)
		travel = 0.001
		game.sound("clang")
		return
	if action.open:
		return
	action.open = true
	action.led.hide()
	game.sound("unbox")
	var origin = action.node.global_position+Vector3.UP
	var target = game.hero.position
	if action.fridge:
		game.loot._spawn(game,origin,target,"Medkit",35)
	else:
		game.loot._spawn(game,origin,target,"Ammo",0)
		game.loot._spawn(game,origin,target+Vector3.BACK*0.61,"Cash",35)

func _seat(p: Vector2):
	return Rect2(p-Vector2.ONE*SEAT_RADIUS,Vector2.ONE*SEAT_RADIUS*2)

func _occupied(game,rect):
	var actors = [game.hero]
	if is_instance_valid(game.sidekick.model):
		actors.append(game.sidekick.model)
	for contract in game.mission.contracts():
		actors.append_array(contract.crew.members)
	for enemy in game.enemies:
		actors.append(enemy.node)
	for actor in actors:
		if rect.has_point(Vector2(actor.position.x,actor.position.z)):
			return true
	return false

func _push(game,movement):
	var p = seat_rect.get_center()
	var player = Vector2(game.hero.position.x,game.hero.position.z)
	var delta = Vector2(movement.x,movement.z)
	if not seat_rect.has_point(player+delta):
		return
	var target = _seat((p+delta).clamp(slide_area.position,slide_area.end))
	if target == seat_rect or _occupied(game,target):
		return
	game.district.remove_block(seat_rect)
	seat_rect = target
	game.district.add_block(target)
	var to = target.get_center()-at
	stool.position = Vector3(to.x,0,to.y)

func step(game,dt,movement):
	for unit in units:
		if unit.open:
			unit.door.rotation.y = move_toward(unit.door.rotation.y,-1.69,dt*4.8)
	if not shelf:
		return
	if movement != Vector3.ZERO:
		_push(game,movement)
	if travel > 0 and travel < 1:
		travel = minf(1,travel+dt*1.65)
		shelf.position.x = bookcase.x+SLIDE*smoothstep(0,1,travel)
		if travel == 1:
			game.district.remove_block(secret)
			game.district.add_block(divider)
			bookcase.cover.hide()
			partition.scale.y = 0.18
			cache.show()
	if travel == 1:
		var cut = secret.grow(0.42).has_point(Vector2(game.hero.position.x,game.hero.position.z))
		shelf.scale.y = move_toward(shelf.scale.y,0.24 if cut else 1.0,dt*5)
	if travel == 1 and not claimed:
		var p = Vector2(game.hero.position.x,game.hero.position.z)
		if secret.grow(-0.54).has_point(p):
			claimed = true
			cache.hide()
			game.sound("ready")
			var origin = cache.global_position
			game.loot._spawn(game,origin,origin,"Cash",200)
			game.loot._spawn(game,origin,origin+Vector3.RIGHT*0.43,"Jam",0)
			game.loot._spawn(game,origin,origin+Vector3.LEFT*0.43,"Ammo",0)

func reset(map):
	for unit in units:
		unit.open = false
		unit.door.rotation.y = 0.0
		unit.led.show()
	if not shelf:
		return
	if travel > 0:
		map.remove_block(track)
	if travel == 1:
		map.remove_block(divider)
		map.add_block(secret)
	travel = 0.0
	claimed = false
	cache.hide()
	bookcase.cover.show()
	partition.scale.y = 1.0
	shelf.scale.y = 1.0
	shelf.position.x = bookcase.x
	map.remove_block(seat_rect)
	stool.position = seat_origin
	seat_rect = _seat(at+Vector2(seat_origin.x,seat_origin.z))
	map.add_block(seat_rect)
