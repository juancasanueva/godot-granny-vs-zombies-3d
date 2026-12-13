extends RefCounted

const WALL = "25223d"
const DEPTH = 7.0
const REAR = -DEPTH-0.35
const FRONT = 0.46
const DECOR = {
	"ARCADE": ["232041","382952","HIGH SCORE    099900"],
	"DONUTS": ["803f55","c08d80","FRESH DAILY"],
	"MOTEL": ["23334d","304561","VACANCY"],
	"NIGHT MART": ["315260","446577","OPEN   24 / 7"],
	"VIDEO": ["3a254a","513453","BE KIND   •   REWIND"],
}

# Register side-by-side stores together. Shared walls must be a single
# rectangle: constrain() projects spawns to the nearest edge of each block.
static func register_walls(map,rooms):
	var sides: Array[Rect2] = []
	for room in rooms:
		for sign_x in [-1,1]:
			var x = sign_x*(room.half-0.12)
			var side = Rect2(room.at+Vector2(x-0.5,REAR),Vector2(1,FRONT-REAR))
			var index = sides.find_custom(func(w): return w.intersects(side))
			if index < 0:
				index = sides.size()
				sides.append(side)
			else:
				sides[index] = sides[index].merge(side)
			room.walls.append(index)
	map.obstacles.append_array(sides)
	for room in rooms:
		var left = sides[room.walls[0]]
		var right = sides[room.walls[1]]
		var rear = Rect2(left.position,Vector2(right.end.x-left.position.x,0.9))
		room.walls = [left,right,rear]
		# Keep the nearest projected point clear of rounding at pane edges.
		room.footprint = left.merge(right).grow(0.001)
		map.obstacles.append(rear)

static func closed_areas(rooms) -> Array[Rect2]:
	# Each row is built in frontage order. Project a spawn beyond the
	# entire sealed run, not into the wall of the next closed shop.
	var areas: Array[Rect2] = []
	for room in rooms:
		if not room.open:
			if not areas.is_empty() and areas.back().intersects(room.footprint):
				areas[-1] = areas.back().merge(room.footprint)
			else:
				areas.append(room.footprint)
	return areas

static func cutaway(room,blocked,hero):
	room.shell.visible = not blocked
	room.front.visible = not blocked
	room.floor_root.visible = blocked
	# Don't replace the hidden shell with tall furniture on the same sight line.
	room.inside.visible = blocked and hero.z > room.at.y-DEPTH and hero.x > room.at.x-room.half

static func build(map,shell,front,at,half,text,tint):
	var floor_root = map.group(map.street,shell.position)
	floor_root.name = "Floor"+text.replace(" ","")
	var inside = map.group(map.street,shell.position)
	inside.name = "Inside"+text.replace(" ","")
	var lights = map.group(inside)
	var palette = DECOR[text]
	var width = 2*half
	_floor(map,floor_root,half,text,tint,palette)
	# Low partitions on the two camera-facing sides keep the aisle readable.
	for side in [-1,1]:
		var x = side*(half-0.11)
		map.box(floor_root,Vector3(x,0.22,-3.5),Vector3(0.22,0.44,DEPTH),WALL)
		map.box(floor_root,Vector3(x,0.45,-3.5),Vector3(0.23,0.04,DEPTH),tint)
		map.box(floor_root,Vector3(side*(half-0.2),0.36,-0.1),Vector3(0.4,0.72,0.38),WALL)
		map.box(floor_root,Vector3(side*(half-0.2),0.74,-0.1),Vector3(0.4,0.04,0.38),"+"+tint)
	map.box(floor_root,Vector3(0,0.22,-6.89),Vector3(width,0.44,0.22),WALL)
	map.box(inside,Vector3(0,1.98,-6.89),Vector3(width,3.08,0.22),palette[0])
	map.box(inside,Vector3(0,3.52,-6.89),Vector3(width,0.14,0.31),WALL)
	for side in [-1,1]:
		map.box(inside,Vector3(side*(half-0.2),1.98,-6.74),Vector3(0.24,3.08,0.15),WALL)
		map.box(lights,Vector3(side*(half-0.2),2.65,-6.65),Vector3(0.08,1.1,0.05),"+"+tint)
		map.light(lights,Vector3(side*(half-1.6),2.7,-4.8),tint,2.4,4.2)
	map.light(lights,Vector3(0,3.4,-2.3),"fff0de",3.9,6.6)
	_marquee(map,inside,lights,palette[2],tint,half)
	floor_root.hide()
	inside.hide()
	return {at=at,half=half,inside=inside,floor_root=floor_root,lights=lights,shell=shell,
		front=front,walls=[],open=false}

static func _marquee(map,inside,lights,copy,tint,half):
	map.box(inside,Vector3(0,2.84,-6.73),Vector3(2*half-1.13,0.91,0.12),WALL)
	for side in [-1,1]:
		map.box(lights,Vector3(0,2.84+side*0.4,-6.65),Vector3(2*half-1.27,0.04,0.04),"+"+tint)
	var label = Label3D.new()
	label.text = copy
	label.font_size = 82
	label.pixel_size = minf(0.007,(2*half-1.45)/(copy.length()*58.0))
	label.outline_size = 7
	label.modulate = Color(tint).lightened(0.45)
	label.position = Vector3(0,2.84,-6.62)
	inside.add_child(label)

static func _floor(map,parent,half,text,tint,palette):
	map.box(parent,Vector3(0,0,-3.5),Vector3(2*half,0.025,DEPTH),palette[0])
	for z in 7:
		for x in range(-int(half),int(half)):
			if (x+z)%2 == 0:
				map.box(parent,Vector3(x+0.5,0.015,-z-0.5),Vector3(0.985,0.008,0.985),palette[1])
	for side in [-1,1]:
		map.box(parent,Vector3(side*(half-0.46),0.022,-3.5),Vector3(0.075,0.012,6.38),tint)
	map.box(parent,Vector3(0,0.022,-0.31),Vector3(2*half-0.84,0.012,0.075),tint)
	var mat = map.group(parent,Vector3(0,0.029,-1.58))
	map.box(mat,Vector3.ZERO,Vector3(3.21,0.012,1.54),WALL)
	for side in [-1,1]:
		map.box(mat,Vector3(side*1.45,0.01,0),Vector3(0.05,0.012,1.31),tint)
	match text:
		"DONUTS":
			for i in 3:
				var ring = map.hoop(mat,Vector3((i-1)*0.84,0.015,0),0.32,0.16,["f9c491","ff80bf","a1f7e1"][i])
				ring.scale.y = 0.02
		"NIGHT MART":
			for turn in 2:
				map.box(mat,Vector3(0,0.014+turn*0.002,0),Vector3(0.36,0.01,1.12),tint).rotation.y = turn*PI/2
		"MOTEL":
			for i in 3:
				map.box(mat,Vector3((i-1)*0.78,0.014,0),Vector3(0.45,0.01,0.45),tint).rotation.y = PI/4
		"VIDEO":
			for i in 2:
				for side in [-1,1]:
					map.box(mat,Vector3(i-0.5,0.014,side*0.22),Vector3(0.86,0.01,0.18),tint).rotation.y = -side*0.57
		"ARCADE":
			var pixels = [Vector2(0.1,0),Vector2(0.3,-0.2),Vector2(0.5,-0.2),Vector2(0.7,0),
				Vector2(0.7,0.2),Vector2(0.5,0.4),Vector2(0.5,-0.4)]
			for side in [-1,1]:
				for pixel in pixels:
					map.box(mat,Vector3(side*pixel.x,0.014,pixel.y),Vector3(0.2,0.01,0.2),tint)
