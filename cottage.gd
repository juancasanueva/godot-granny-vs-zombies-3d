extends RefCounted

const GROUND = 0.124
const TRIM = "f9deb1"
const SIDING = "458788"
const TIMBER = "513245"
const GARAGE_X = 2.75
const LIFT = 2.36

var at: Vector2
var inside: Node3D
var walls: Array[Rect2] = []
var gate: Rect2
var glazing = preload("res://downtown.gd").new()
var roof: Node3D
var shutter: Node3D
var _front: Node3D
var _back: Node3D
var _opening := false
var closed: bool:
	get: return not _opening or not is_equal_approx(shutter.position.y,LIFT)

func build(map, front: Vector2):
	at = front
	var home = map.group(map.street,Vector3(at.x,GROUND,at.y))
	home.name = "WalkInHouse"
	inside = map.group(home)
	inside.name = "Interior"
	_front = map.group(home)
	_back = map.group(home)
	roof = map.group(home)
	roof.name = "Roof"
	# Equivalent to the street's 35 cm player padding on both wall faces.
	walls.append(Rect2(at+Vector2(-4.85,-7.35),Vector2(9.7,0.94)))
	for side in [-1,1]:
		var x = 4.38*side
		walls.append(Rect2(at+Vector2(x-0.47,-7.35),Vector2(0.94,7.7)))
		var wall = _front if side>0 else _back
		map.box(wall,Vector3(x,1.42,-3.5),Vector3(0.24,2.84,7),SIDING)
		map.box(wall,Vector3(x,0.19,-3.5),Vector3(0.3,0.38,7),TIMBER)
		for j in 9:
			map.box(wall,Vector3(x+0.12*side,1.58,-0.28-j*0.81),Vector3(0.065,2.43,0.07),"337375")
		for post in [1.25,4.25]:
			var px = post*side
			walls.append(Rect2(at+Vector2(px-0.6,-0.46),Vector2(1.2,0.92)))
			map.box(_front,Vector3(px,1.42,0),Vector3(0.5,2.84,0.22),SIDING)
			map.box(_front,Vector3(px,0.21,0),Vector3(0.54,0.42,0.3),TIMBER)
			for edge in [-1,1]:
				map.box(_front,Vector3(px+0.2*edge,1.5,0.11),Vector3(0.1,2.56,0.13),TRIM)
		_porch_lamp(map,side*1.25)
	map.obstacles.append_array(walls)
	_window(map)
	_garage(map)
	_roof(map)
	_room(map,home)
	_cutaway(false,false)

func _porch_lamp(map,x):
	var pos = Vector3(x,1.94,0.28)
	map.box(_front,pos,Vector3(0.24,0.42,0.24),TIMBER)
	var lamp = map.box(_front,pos,Vector3(0.26,0.34,0.26),"+ffbf74")
	lamp.name = "CottagePorch"
	# Street lamps swap per-surface materials in a blackout. Give this
	# fixture its own mesh material rather than overriding the shared box.
	lamp.mesh = BoxMesh.new()
	lamp.mesh.material = lamp.material_override
	lamp.material_override = null
	map.tube(_front,pos+Vector3.UP*0.26,0.23,0.06,0.14,TIMBER,4)
	map.wire_lamp(lamp,map.light(_front,pos+Vector3.BACK*0.32,"ffad67",1.94,3.8))

func _window(map):
	var mid = at-Vector2(GARAGE_X,0)
	var pane = map.group(map.street,Vector3(mid.x,GROUND,mid.y))
	pane.name = "BayWindow"
	var face = map.box(pane,Vector3(0,1.2,0),Vector3(2.5,2.4,0.042),"ffffff")
	glazing.glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glazing.glass.albedo_color = Color("6dcbe989")
	glazing.glass.roughness = 0.18
	face.material_override = glazing.glass
	for x in [-0.49,0.49]:
		map.box(pane,Vector3(x,1.2,0.04),Vector3(0.061,2.4,0.09),TRIM)
	for y in [0.12,1.66,2.31]:
		map.box(pane,Vector3(0,y,0.04),Vector3(2.5,0.1,0.11),TRIM)
	for i in 2:
		map.box(pane,Vector3(-1+i*0.14,1.1,0.04),Vector3(0.05,0.59,0.02),"a6eafa").rotation.z = -0.5
	var cracks = map.group(pane,Vector3(0,1.26,0.12))
	for j in 7:
		var ray = Vector3.RIGHT.rotated(Vector3.BACK,j*0.9)
		map.box(cracks,ray*0.35,Vector3(0.7,0.026,0.02),"d9fbff").rotation.z = j*0.9
	cracks.hide()
	var rect = Rect2(mid-Vector2(1.25,0.46),Vector2(2.5,0.92))
	map.obstacles.append(rect)
	glazing.panes.append({pane=true,node=pane,rect=rect,hp=2,cracks=cracks,wood=false})

func _garage(map):
	gate = Rect2(at+Vector2(1.5,-0.46),Vector2(2.5,0.92))
	map.obstacles.append(gate)
	shutter = map.group(_front,Vector3(GARAGE_X,0,0))
	shutter.name = "GarageDoor"
	map.box(shutter,Vector3(0,1.2,0),Vector3(2.5,2.4,0.09),TIMBER)
	for row in 8:
		map.box(shutter,Vector3(0,0.15+row*0.3,0.062),Vector3(2.48,0.278,0.064),"b95343")
	for col in [-1,0,1]:
		map.box(shutter,Vector3(col*0.75,1.95,0.1),Vector3(0.64,0.23,0.058),TRIM)
		map.box(shutter,Vector3(col*0.75,1.95,0.14),Vector3(0.54,0.14,0.04),"314059")
	map.box(shutter,Vector3(0,0.49,0.14),Vector3(0.52,0.08,0.09),TRIM)
	map.box(shutter,Vector3(0,0.074,0.12),Vector3(2.5,0.148,0.12),TIMBER)

func _roof(map):
	map.box(roof,Vector3(0,2.62,0),Vector3(9,0.46,0.24),SIDING)
	map.box(roof,Vector3(0,2.41,0.1),Vector3(9.04,0.12,0.18),TRIM)
	map.box(roof,Vector3(0,2.83,-3.48),Vector3(9.32,0.14,7.42),TIMBER)
	# Tapered courses of clapboard under both gables.
	for end in [0,-6.9]:
		for row in 11:
			map.box(roof,Vector3(0,2.94+row*0.17,end),Vector3(8.96-row*0.8,0.182,0.15),
				"4d9290" if row%2 else SIDING)
	for side in [-1,1]:
		var pitch = map.group(roof,Vector3(2.42*side,3.77,-3.5))
		pitch.rotation.z = -side*0.41
		map.box(pitch,Vector3.ZERO,Vector3(5.33,0.19,7.96),"363451")
		for row in 8:
			map.box(pitch,Vector3((row-3.5)*0.66,0.098,0),Vector3(0.09,0.07,7.96),"494460")
		map.box(pitch,Vector3(0,0,3.99),Vector3(5.36,0.24,0.16),TRIM)
		map.box(pitch,Vector3(2.54*side,0,0),Vector3(0.18,0.25,8.05),TIMBER)
	map.box(roof,Vector3(0,4.86,-3.5),Vector3(0.25,0.17,8.08),TIMBER)
	map.box(roof,Vector3(-2.44,4.18,-5.58),Vector3(0.79,1.87,0.88),"964937")
	map.box(roof,Vector3(-2.44,5.08,-5.58),Vector3(0.96,0.22,1.06),"c37b55")
	var attic = Vector3(0,3.65,0.1)
	map.ball(roof,attic,Vector3(0.84,0.84,0.09),"+ffa450")
	map.hoop(roof,attic,0.45,0.075,TRIM).rotation.x = PI/2
	for axis in [0,PI/2]:
		map.box(roof,attic+Vector3.BACK*0.05,Vector3(0.066,0.86,0.065),TIMBER).rotation.z = axis

func _room(map,home):
	map.box(_back,Vector3(0,1.42,-6.88),Vector3(9,2.84,0.24),"e6aa77")
	map.box(_back,Vector3(0,0.51,-6.74),Vector3(8.54,1.02,0.07),TIMBER)
	for y in [0.14,1.05,2.69]:
		map.box(_back,Vector3(0,y,-6.69),Vector3(8.56,0.12,0.12),TRIM)
	for i in [-1,1]:
		var frame = map.group(_back,Vector3(2.5*i,1.92,-6.68))
		map.box(frame,Vector3.ZERO,Vector3(1.31,1,0.12),TIMBER)
		map.box(frame,Vector3(0,0,0.068),Vector3(1.11,0.8,0.03),SIDING)
		map.ball(frame,Vector3(0.25*i,0.16,0.09),Vector3(0.28,0.28,0.04),"ffbd61")
		map.box(frame,Vector3(0,-0.22,0.094),Vector3(1.1,0.34,0.02),"30506e")
	# Flat floor pads stay visible through the door, even with the roof on.
	map.box(home,Vector3(0,0.005,-3.5),Vector3(9,0.022,7),TIMBER)
	for i in 18:
		map.box(home,Vector3(-1.5,0.017,-0.24-i*0.38),Vector3(5.72,0.012,0.364),
			["b67452","ca8358","bf7652"][i%3])
	map.box(home,Vector3(2.79,0.018,-3.5),Vector3(2.78,0.016,6.99),"69768b")
	for x in [1.57,3.94]:
		map.box(home,Vector3(x,0.03,-1.76),Vector3(0.078,0.01,3.39),"efbc61")
	for layer in 3:
		map.box(home,Vector3(0,0.019+layer*0.009,0.62),Vector3(1.68-0.16*layer,0.012,0.91-0.15*layer),
			["8f4037",TRIM,"b95038"][layer])
		map.box(inside,Vector3(-1,0.033+layer*0.009,-1.88),Vector3(3.9-0.24*layer,0.012,2.18-0.22*layer),
			["4a2747","ffbb68","9b404b"][layer])
	for i in [-1,0,1]:
		map.box(inside,Vector3(-1+i*1.05,0.061,-1.88),Vector3(0.65,0.01,0.65),"ef9953").rotation.y = PI/4
	map.light(home,Vector3(-1,2.68,-3.14),"ffbf86",3.3,6.4)
	map.light(home,Vector3(3.2,2.46,-2.36),"91dcff",2.4,5.8)

func _cutaway(cut: bool,behind: bool):
	if inside.visible == cut and (_back.scale.y < 1) == behind:
		return
	roof.visible = not cut
	inside.visible = cut
	_front.scale.y = 0.12 if cut else 1.0
	glazing.panes[0].node.scale.y = _front.scale.y
	_back.scale.y = 0.12 if behind else 1.0

func sight_lines(hero: Vector3,camera: Vector3):
	var bounds = AABB(Vector3(at.x-4.5,0,at.y-7),Vector3(9,4.94,7.08))
	var cut = bounds.intersects_segment(hero+Vector3.UP,camera) != null
	_cutaway(cut,cut and not bounds.has_point(hero+Vector3.UP))

func near_gate(pos: Vector3) -> bool:
	return gate.grow_individual(0.24,1.34,0.24,1.34).has_point(Vector2(pos.x,pos.z))

func prompt(pos: Vector3) -> String:
	if not near_gate(pos):
		return ""
	if not is_equal_approx(shutter.position.y,LIFT if _opening else 0.0):
		return ""
	return "CLOSE GARAGE" if _opening else "OPEN GARAGE"

func _under_door(actor) -> bool:
	return is_instance_valid(actor) and gate.grow(0.08).has_point(Vector2(actor.position.x,actor.position.z))

func _occupied(game) -> bool:
	if _under_door(game.hero) or _under_door(game.sidekick.model):
		return true
	for enemy in game.enemies:
		if _under_door(enemy.node):
			return true
	for contract in game.mission.contracts():
		if contract.crew.members.any(_under_door):
			return true
	return false

func toggle(game) -> bool:
	if prompt(game.hero.position).is_empty():
		return false
	if _opening:
		if _occupied(game):
			game.sound("clang")
			return false
		# Reserve the empty threshold before lowering, never after.
		game.district.add_block(gate)
	_opening = not _opening
	game.sound("clang")
	return true

func step(game,dt):
	var target = LIFT if _opening else 0.0
	if is_equal_approx(shutter.position.y,target):
		return
	shutter.position.y = move_toward(shutter.position.y,target,dt*3.48)
	shutter.scale.y = 1.0-shutter.position.y/2.4
	if _opening and is_equal_approx(shutter.position.y,LIFT):
		game.district.remove_block(gate)

func reset(map):
	glazing.reset(map)
	if gate not in map.obstacles:
		map.add_block(gate)
	_opening = false
	shutter.position.y = 0.0
	shutter.scale.y = 1.0
	_cutaway(false,false)
