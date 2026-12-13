extends RefCounted

const Fade = preload("res://foreground_fade.gd")

# Match the ribbon windows on the hotel shell in art/block/beach.py.
const FRONT = 2.6
const SPAN = 1.94
const Shop = preload("res://shop_interior.gd")
var glazing = preload("res://downtown.gd").new()

func build(map):
	map.interiors.glass = glazing
	glazing.glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glazing.glass.albedo_color = Color("57cfe58c")
	glazing.glass.roughness = 0.15
	for hotel in map.beach.hotels:
		var room = _room(map,hotel)
		glazing.rooms.append(room)
		map.obstacles.append_array(room.walls)
		map.interiors.walls.append_array(room.walls)
		for x in [-4.09,-2.15,2.15,4.09]:
			_window(map,room,x)
	glazing.seals = Shop.closed_areas(glazing.rooms)
	map.obstacles.append_array(glazing.seals)

func _room(map,hotel):
	var origin = hotel.node.position
	var at = Vector2(origin.x,origin.z)
	var inside = preload("res://models/block/beach_lobby.glb").instantiate()
	map.street.add_child(inside)
	inside.position = origin
	for part in inside.find_children("*","MeshInstance3D",true,false):
		part.mesh.surface_get_material(0).vertex_color_use_as_albedo = true
	var lights = map.group(inside)
	for side in [-1,1]:
		var color = "ffd0a3" if side<0 else "ff88a0"
		map.beach.lights.append(map.light(lights,Vector3(side*2.9,2.56,0),color,3.8,5.3))
	var sign_node := Label3D.new()
	sign_node.text = "CHECK IN"
	sign_node.position = Vector3(0,2.64,-1.92)
	sign_node.font_size = 88
	sign_node.pixel_size = 0.005
	sign_node.modulate = Color("ffe6ac")
	inside.add_child(sign_node)
	var floor_root = map.group(map.street,origin)
	inside.hide()
	floor_root.hide()
	# The desk and banquettes share the rear wall's collision strip.
	var walls = [
		Rect2(at+Vector2(-5.9,-2.8),Vector2(11.8,2.1)),
		Rect2(at+Vector2(-1.18,FRONT-0.46),Vector2(2.36,0.92)),
	]
	for side in [-1,1]:
		walls.append(Rect2(at+Vector2(side*5.42-0.48,-2.8),Vector2(0.96,5.86)))
	var footprint = walls[2].merge(walls[3]).grow(0.001)
	return {at=at,hotel=hotel,shell=hotel.node,inside=inside,lights=lights,floor_root=floor_root,
		front=map.group(map.street),open=false,walls=walls,footprint=footprint}

func _window(map,room,x):
	var mid = room.at+Vector2(x,FRONT)
	var pane = map.group(room.front,Vector3(mid.x,room.shell.position.y,mid.y))
	pane.name = "LobbyWindow"
	var face = map.box(pane,Vector3(0,1.36,0),Vector3(SPAN-0.08,2.08,0.05),"ffffff")
	face.material_override = glazing.glass
	for side in [-1,1]:
		map.box(pane,Vector3(side*0.91,1.36,0.04),Vector3(0.08,2.16,0.08),"203046")
		map.box(pane,Vector3(0,1.36+side*1.04,0.04),Vector3(SPAN,0.08,0.08),"66dcc4")
	for i in 2:
		map.box(pane,Vector3(-0.49+i*0.18,1.71,0.04),Vector3(0.075,0.77,0.02),"daffff").rotation.z = -0.5
	var cracks = map.group(pane,Vector3(0,1.23,0.08))
	for i in 7:
		var angle = i*TAU/7
		var ray = Vector3.RIGHT.rotated(Vector3.BACK,angle)
		map.box(cracks,ray*0.32,Vector3(0.65,0.043,0.03),"efffff").rotation.z = angle
	cracks.hide()
	var rail = map.group(room.floor_root,Vector3(x,0,FRONT))
	map.box(rail,Vector3(0,0.23,0),Vector3(SPAN,0.38,0.16),"20688a")
	map.box(rail,Vector3(0,0.44,0),Vector3(SPAN,0.05,0.17),"98ffff")
	var rect = Rect2(mid-Vector2(SPAN/2,0.46),Vector2(SPAN,0.92))
	map.obstacles.append(rect)
	glazing.panes.append({pane=true,node=pane,rect=rect,hp=2,cracks=cracks,wood=false,room=room,rail=rail})

func sight_lines(hero,_camera):
	for room in glazing.rooms:
		var offset = Vector2(hero.x,hero.z)-room.at
		var nearby = absf(offset.x)<8.5 and offset.y>-2.35 and offset.y<8.5
		var outside = offset.y > FRONT
		var reveal = nearby and (room.open or (outside and room.hotel.faded))
		# Under the awning, show the full panes against the lounge. Inside,
		# swap intact glass for low rails so it never obscures Granny.
		room.inside.visible = reveal
		room.floor_root.visible = reveal and not outside
		room.front.visible = outside and (reveal or not room.hotel.faded)
		# Keep the wired shell in the tree during the cutaway.
		var fade = 1.0 if reveal else (0.99 if room.hotel.faded else 0.0)
		if not is_equal_approx(room.shell.transparency,fade):
			for part in room.hotel.parts:
				Fade.apply(part,fade)

func reset(map):
	glazing.reset(map)
	for room in glazing.rooms:
		room.hotel.faded = false
		for part in room.hotel.parts:
			Fade.apply(part,0.0)
