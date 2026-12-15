extends RefCounted

const Furnishings = preload("res://furnishings.gd")
const HOMES = {0:Vector2(-6,-20.5), 1:Vector2(26.55,-31)}
var house
var mall
var glass
var rooms := []
var walls: Array[Rect2] = []
var indoor := false

func build(map):
	if map.mall:
		mall = preload("res://mall_interactions.gd").new()
		mall.build(map)
		glass = mall.glazing
		walls.append_array(mall.walls)
	elif map.index in HOMES:
		house = preload("res://cottage.gd").new()
		house.build(map,HOMES[map.index])
		glass = house.glazing
		walls.append_array(house.walls)
		_furnish(map,house.inside,house.at,4.5)
	elif map.city:
		glass = map.city
		for shop in map.city.rooms:
			for rect in shop.walls:
				if not walls.has(rect):
					walls.append(rect)
			_furnish(map,shop.inside,shop.at,shop.half)

func _furnish(map,root,at,half):
	var room = Furnishings.new()
	room.build(map,root,at,half)
	rooms.append(room)

func reset(map):
	indoor = false
	if mall:
		mall.reset(map)
	if house:
		house.reset(map)
	for room in rooms:
		room.reset(map)

func near_building(p: Vector2) -> bool:
	if mall:
		return mall.near_store(p)
	for room in rooms:
		if room.floor_area.grow(1.0).has_point(p):
			return true
	return false

func step(game,dt,travel):
	if mall:
		mall.step(game.clock)
	if house:
		house.step(game,dt)
	for room in rooms:
		room.step(game,dt,travel)

func sight_lines(hero,camera):
	if mall:
		indoor = mall.sight_lines(hero,camera)
		return
	if house:
		house.sight_lines(hero,camera)
	indoor = false
	for room in rooms:
		if room.floor_area.has_point(Vector2(hero.x,hero.z)):
			indoor = true
			break

func nearby(pos: Vector3) -> Dictionary:
	if mall:
		return mall.nearby(pos)
	if house and house.near_gate(pos):
		return {title=house.prompt(pos),garage=true}
	for room in rooms:
		var action = room.nearby(pos)
		if action:
			var title = action.title
			if action.get("open",false):
				title = "EMPTY"
			elif action == room.bookcase and room.travel > 0:
				title = ""
			return {title=title,room=room,action=action}
	return {}

func interact(game) -> bool:
	var target = nearby(game.hero.position)
	if not target:
		return false
	if target.has("garage"):
		house.toggle(game)
	else:
		target.room.use(game,target.action)
	return true

# Ignore the actor padding on each wall when tracing a shot.
func _crossing(rect: Rect2, a: Vector3, b: Vector3):
	var edge = rect.grow(-0.26)
	var box = AABB(Vector3(edge.position.x,0,edge.position.y),Vector3(edge.size.x,3,edge.size.y))
	return box.intersects_segment(a,b)

func first_hit(a: Vector3,b: Vector3,closest):
	if not glass:
		return closest
	closest = glass.first_hit(a,b,closest)
	var distance = a.distance_squared_to(closest.point) if closest else INF
	var sweep = Rect2(Vector2(a.x,a.z),Vector2(b.x-a.x,b.z-a.z)).abs().grow(0.01)
	for rect in walls:
		if not rect.intersects(sweep):
			continue
		var p = _crossing(rect,a,b)
		if p != null and a.distance_squared_to(p)<distance:
			distance = a.distance_squared_to(p)
			closest = {gate={wall=true},point=p}
	if house and house.closed:
		var p = _crossing(house.gate,a,b)
		if p != null and a.distance_squared_to(p)<distance:
			closest = {gate={wall=true},point=p}
	return closest

func blocked(a: Vector3,b: Vector3) -> bool:
	return glass != null and first_hit(a+Vector3.UP,b+Vector3.UP,null) != null
