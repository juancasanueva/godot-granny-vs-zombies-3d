extends "res://block.gd"

# Street coordinates are relative to the southern arrival lane.
const LEVELS = [
	{title="Willow Park", rating="NORMAL", half=Vector2(35,17), roads=[8], blocks=["park","lot"]},
	{title="Motor Row", rating="HARD", half=Vector2(41,23), roads=[-11], blocks=["grave","park","park","lot"]},
	{title="Hollow Hill", rating="NIGHTMARE", half=Vector2(47,24), roads=[-16,16], blocks=["park","grave","lot","lot","grave","park"]},
	{title="Downtown", rating="CHAOS", half=Vector2(49,25), roads=[-16,16], blocks=["site","shops","fuel","fuel","market","site"], layout=2},
	{title="Abandoned Carnival", rating="MAYHEM", half=Vector2(52,26), roads=[-16,16], blocks=["midway","haunted","sideshow","circus","wheel","dodgems"], layout=2},
	{title="Central Station", rating="LAST STOP", half=Vector2(56,28), roads=[-16,16], blocks=["platform","platform","platform","platform","platform","platform"], layout=2},
	{title="Deadwater Beach", rating="HIGH TIDE", half=Vector2(60,30), roads=[-16,16], blocks=["restaurant","beach","hotel","beach","hotel","restaurant"], layout=2},
	{title="Midnight Mall", rating="AFTER HOURS", half=Vector2(64,32), roads=[-16,16], blocks=["parking","storefront","food","storefront","arcade","storefront"], layout=2},
]
const MALL = 7
const BEACH = 6
const RADIUS = 12.0
const BLOCK_INSET = 5.65
const EDGE = 5.18
var interiors = preload("res://interiors.gd").new()
var traffic = preload("res://traffic.gd").new()
var marks = preload("res://damage_marks.gd").new()
var index: int
var road_layout: int
var city
var carnival
var station
var railway
var beach
var mall
var extent: Vector2
var center: Vector2
var avenues: Array
var stops: Array[Vector2] = []
var blocks: Array = []
var obstacles: Array[Rect2] = []
const GRID_SCALE = 2
var grid := AStarGrid2D.new()
var tall: Array[Node3D] = []

func build_level(parent, selected):
	index = selected
	var spec = LEVELS[index]
	road_layout = spec.get("layout",index)
	if spec.blocks.has("market"):
		city = preload("res://downtown.gd").new()
		city.load_models(self)
	elif spec.blocks.has("wheel"):
		carnival = preload("res://carnival.gd").new()
	elif spec.blocks.has("platform"):
		station = preload("res://station_scenery.gd").new()
		railway = preload("res://railway.gd").new()
	elif index == BEACH:
		beach = preload("res://beach.gd").new()
		beach.load_models(self)
	elif index == MALL:
		mall = preload("res://mall.gd").new()
		mall.load_models(self)
	extent = spec.half
	center = Vector2(0,-extent.y)
	marks.setup(center,extent + Vector2.ONE*(EDGE+1))
	avenues = spec.roads
	street = group(parent)
	street.name = "District"
	_load_models()
	var xs = [-extent.x] + avenues + [extent.x]
	var zs = [-extent.y*2,0] if not index else [-extent.y*2,-extent.y,0]
	for row in zs.size()-1:
		for col in xs.size()-1:
			var corner = Vector2(xs[col],zs[row])
			var bounds = Rect2(corner, Vector2(xs[col+1],zs[row+1])-corner).grow(-BLOCK_INSET)
			var kind = spec.blocks[blocks.size()]
			blocks.append({kind=kind, rect=bounds})
			var mid = bounds.get_center()
			if city:
				stops.append(city.build_block(self,kind,mid))
				continue
			if carnival:
				stops.append(carnival.build_block(self,kind,mid))
				continue
			if beach:
				stops.append(beach.build_block(self,kind,mid))
				continue
			if mall:
				stops.append(mall.build_block(self,kind,mid))
				continue
			stops.append(mid+Vector2(0,2.4) if kind=="park" else mid)
			match kind:
				"park": _park(mid,bounds.size)
				"lot": _lot(mid,bounds.size)
				"grave": _graves(mid,bounds.size)
	if station:
		station.build(self)
		railway.build(self,station)
	_surface()
	if city:
		city.perimeter(self)
	elif carnival:
		carnival.perimeter(self)
	elif beach:
		beach.perimeter(self)
	elif mall:
		mall.perimeter(self)
	elif not station:
		_perimeter()
	interiors.build(self)
	traffic.build(self)
	_build_grid()

# Signed distance to the racetrack's centerline; also used by the road shader.
func ring(p: Vector2) -> float:
	var q = (p-center).abs()-extent+Vector2.ONE*RADIUS
	return q.max(Vector2.ZERO).length()+minf(maxf(q.x,q.y),0.0)-RADIUS

func elevation(p: Vector2) -> float:
	var d = absf(ring(p))
	for x in avenues:
		d = minf(d,absf(p.x-x))
	if index:
		d = minf(d,absf(p.y-center.y))
	var height = 0.124*smoothstep(3.55,3.91,d)
	if mall:
		return height-mall.parking.depth(p)
	return height-railway.depth(p) if railway else height

func outline():
	var points := PackedVector2Array()
	for i in 4:
		var corner = center + (extent-Vector2.ONE*RADIUS)*[Vector2.ONE,Vector2(-1,1),-Vector2.ONE,Vector2(1,-1)][i]
		for j in 17:
			points.append(corner+Vector2.from_angle((i+j/16.0)*PI/2)*RADIUS)
	points.append(points[0])
	return points

func constrain(pos: Vector3) -> Vector3:
	var p = Vector2(pos.x,pos.z)
	var bounds = extent - Vector2.ONE*RADIUS
	var base = center + (p-center).clamp(-bounds,bounds)
	p = base + (p-base).limit_length(RADIUS+EDGE)
	var projected = _project(p)
	# A spawn inside a shelf can project into its adjoining rear wall.
	if projected != p and interiors.near_building(p):
		projected = _project(projected)
	return Vector3(projected.x,0,projected.y)

func _project(p: Vector2) -> Vector2:
	for rect in obstacles:
		if not rect.has_point(p):
			continue
		var offset = p-rect.get_center()
		var margin = rect.size*0.5-offset.abs()
		if margin.x < margin.y:
			p.x = rect.end.x if offset.x > 0 else rect.position.x-0.001
		else:
			p.y = rect.end.y if offset.y > 0 else rect.position.y-0.001
	return p

func _build_grid():
	var r = (Vector2i(extent)+Vector2i(6,6))*GRID_SCALE
	grid.region = Rect2i(Vector2i(center)*GRID_SCALE-r,2*r+Vector2i.ONE)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for rect in obstacles:
		_mark_cells(rect,true)

func _mark_cells(rect: Rect2,solid: bool):
	var area = Rect2(rect.position*GRID_SCALE,rect.size*GRID_SCALE).grow(0.18)
	for x in range(ceili(area.position.x),floori(area.end.x)+1):
		for z in range(ceili(area.position.y),floori(area.end.y)+1):
			grid.set_point_solid(Vector2i(x,z),solid)

func add_block(rect: Rect2):
	obstacles.append(rect)
	_mark_cells(rect,true)

func remove_block(rect: Rect2):
	obstacles.erase(rect)
	_mark_cells(rect,false)
	# Adjacent obstacles can share edge cells after rounding to the grid.
	for neighbor in obstacles:
		if neighbor.intersects(rect.grow(0.2)):
			_mark_cells(neighbor,true)

func _cell_projection(p: Vector2):
	return Vector2i((p*GRID_SCALE).round())

func _cell(p: Vector2):
	var cell = _cell_projection(p)
	if grid.is_point_solid(cell):
		for dir in [Vector2i.UP,Vector2i.DOWN,Vector2i.RIGHT,Vector2i.LEFT]:
			if not grid.is_point_solid(cell+dir):
				return cell+dir
	return cell

func route(a: Vector2,b: Vector2):
	return grid.get_id_path(_cell(a),_cell(b))

func _clear(a: Vector2,b: Vector2):
	for rect in obstacles:
		var bounds = AABB(Vector3(rect.position.x,-1,rect.position.y),Vector3(rect.size.x,2,rect.size.y))
		if bounds.intersects_segment(Vector3(a.x,0,a.y),Vector3(b.x,0,b.y)) != null:
			return false
	return true

func chase(enemy, goal: Vector3, dt: float) -> Vector3:
	var pos = enemy.node.position
	var a = Vector2(pos.x,pos.z)
	var b = Vector2(goal.x,goal.z)
	if a.distance_squared_to(b)<2.25 and _clear(a,b):
		return Vector3(b.x-a.x,0,b.y-a.y).normalized()
	enemy.repath -= dt
	if enemy.repath <= 0 or a.distance_squared_to(enemy.waypoint) < 0.12:
		enemy.repath = 0.29
		enemy.waypoint = b
		if not _clear(a,b):
			var path = route(a,b)
			for i in range(path.size()-1,0,-1):
				enemy.waypoint = Vector2(path[i])/GRID_SCALE
				if _clear(a,enemy.waypoint):
					break
	var delta = enemy.waypoint-a
	return Vector3(delta.x,0,delta.y).normalized()

func _surface():
	var plane := PlaneMesh.new()
	plane.size = extent*2+Vector2.ONE*40
	plane.subdivide_width = ceili(plane.size.x*5)
	plane.subdivide_depth = ceili(plane.size.y*5)
	var road := MeshInstance3D.new()
	road.mesh = plane
	road.position.z = center.y
	var mat := paving_material()
	marks.bind_surface(mat)
	mat.set_shader_parameter("half_size",extent)
	mat.set_shader_parameter("radius",RADIUS)
	mat.set_shader_parameter("streets",Vector2(avenues[0],avenues[-1]))
	mat.set_shader_parameter("cross_town",index>0)
	mat.set_shader_parameter("urban",city != null or carnival != null or station != null)
	if mall:
		mall.parking.surface = mat
		mat.set_shader_parameter("mall",true)
		mat.set_shader_parameter("garage",mall.parking.center)
	if railway:
		railway.surface = mat
		var lines = railway.LINES
		mat.set_shader_parameter("station",true)
		mat.set_shader_parameter("subways",Vector4(lines[0].x,lines[0].y,lines[1].x,lines[1].y))
	var first = true
	for block in blocks:
		if block.kind == "park":
			var mid = block.rect.get_center()
			var half = block.rect.size/2
			mat.set_shader_parameter("park_a" if first else "park_b",Vector4(mid.x,mid.y,half.x,half.y))
			first = false
	road.material_override = mat
	street.add_child(road)

func set_power(powered: bool):
	if station:
		station.set_power(powered)
	if city:
		city.set_power(powered)
	if carnival:
		carnival.set_power(powered)
	if beach:
		beach.set_power(powered)
	if mall:
		mall.set_power(powered)
	super.set_power(powered)

func _lamp(p: Vector2, tint := "ffd195"):
	var lantern = _place("Lantern",p.x,p.y,0.12)
	wire_lamp(lantern,light(street,Vector3(p.x,3.66,p.y),tint,4.35,8.5))
	shade(street,Vector3(p.x,0.14,p.y),0.88,0.67)

func _perimeter():
	var span = int((extent.x-RADIUS)/LOT)
	for i in range(-span,span+1):
		var x = i*LOT
		var z = -extent.y*2
		var choice = posmod(i+index,3)
		var house = _place(COTTAGES[choice],x,z-8.73,0.12)
		var door = x+(-1.57 if choice == 0 else 1.57)
		_place("Walk",door,z-7.25,0.12)
		_wire_porch(house,light(street,Vector3(door-0.95,2,z-8.07),"ff9953",1.94,3.2))
		_place("Postbox" if i%2 else "Mower",x+3.45,z-6.3,0.12)
		_place("Pickets",x+4.32,z-7.5,0.12)
		_lamp(Vector2(x-3.1,z-5.8))
		_place("Grate",x+1.6,z+1.52)
		_place("Hedge",x+1.4,6.6,0.12,PI/2)
		_place("Coupe" if i%2 else "Van",x-1.6,8.86,0.12)
		_place("Grate",x-2.8,1.67)
		_lamp(Vector2(x-3.3,6.25))
	# Evenly sample the same rounded curb for dressing beyond the play area.
	var points = outline()
	var distance = 0.0
	var n = 0
	for i in range(1,points.size()):
		var edge = points[i]-points[i-1]
		var normal = edge.normalized().rotated(-PI/2)
		while distance < edge.length():
			var p = points[i-1]+edge.normalized()*distance
			var out = p+normal*7
			_place("Grass",out.x,out.y,0.08,-edge.angle()).scale.z = 1.4
			if abs(p.x) > span*LOT+4:
				if n%3 == 0:
					_lamp(p+normal*5.87)
				if n%2 == 0:
					_place("Hedge",out.x,out.y,0.12,PI/2-edge.angle())
			out = p+normal*(10.3 if abs(p.x)>span*LOT+4 else 15.6)
			var tree = _place("Fir",out.x,out.y,0.11,n)
			tree.scale *= 0.9+0.14*(n%4)
			n += 1
			distance += 3.25
		distance -= edge.length()

func _block(p: Vector2, half: Vector2):
	obstacles.append(Rect2(p-half,half*2))

func _park(mid: Vector2, size: Vector2):
	for side in [-1,1]:
		var p = mid+Vector2(side*(size.x*0.5-2.4),0)
		var tree = _place("Fir",p.x,p.y,0.12,side)
		tall.append(tree)
		_block(p,Vector2(0.89,0.89))
		_place("Grass",p.x,p.y,0.10)
		var bench = mid+Vector2(side*3.6,side*3.1)
		_bench(bench,side)
		_lamp(bench+Vector2(side*1.94,0))
		_block(bench+Vector2(side*1.94,0),Vector2.ONE*0.53)
	# Stone basin, luminous water and a tiered fountain.
	var at = Vector3(mid.x,0.12,mid.y)
	_block(mid,Vector2.ONE*1.88)
	tube(street,at+Vector3.UP*0.24,1.52,1.58,0.48,"808594")
	tube(street,at+Vector3.UP*0.49,1.39,1.39,0.04,"+268da1")
	hoop(street,at+Vector3.UP*0.5,1.49,0.105,"c4c0ac")
	tube(street,at+Vector3.UP*0.9,0.37,0.19,0.88,"a6abb4")
	tube(street,at+Vector3.UP*1.32,0.26,0.8,0.31,"c4c0ac")
	tube(street,at+Vector3.UP*1.49,0.73,0.73,0.05,"+5adafa")
	for k in 8:
		var dir = Vector3.RIGHT.rotated(Vector3.UP,k*PI/4)
		ball(street,at+dir*0.75+Vector3.UP,Vector3(0.09,1.08,0.09),"+57c9dc")
	light(street,at+Vector3.UP*2,"7affff",2.4,5.6)

func _bench(p: Vector2, side: int):
	var base = Vector3(p.x,0.12,p.y)
	_block(p,Vector2(1.37,0.71))
	for s in [-1,1]:
		box(street,base+Vector3(0.77*s,0.24,0),Vector3(0.12,0.5,0.62),"292734")
	for i in 3:
		box(street,base+Vector3(0,0.52,0.22*(i-1)),Vector3(2.07,0.12,0.19),"b36c3d")
		box(street,base+Vector3(0,0.63+0.19*i,side*0.3),Vector3(2.07,0.16,0.085),"965131")

func _pave_lot(mid: Vector2, size: Vector2):
	# Only the outer corners follow the ring. Keep interior junctions square.
	var rim := PackedVector2Array()
	var radius = RADIUS-BLOCK_INSET
	for i in 4:
		var side = [Vector2.ONE,Vector2(-1,1),-Vector2.ONE,Vector2(1,-1)][i]
		var corner = mid+side*size*0.5
		if ring(corner)<=-BLOCK_INSET+0.001:
			rim.append(corner)
			continue
		var pivot = corner-side*radius
		for j in 17:
			rim.append(pivot+Vector2.from_angle((i+j/16.0)*PI/2)*radius)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_normal(Vector3.UP)
	for i in rim.size():
		for p in [mid,rim[i-1],rim[i]]:
			surface.add_vertex(Vector3(p.x,0.133,p.y))
	var paving := MeshInstance3D.new()
	paving.mesh = surface.commit()
	var asphalt := paving_material()
	marks.bind_surface(asphalt)
	asphalt.set_shader_parameter("parking",true)
	paving.material_override = asphalt
	street.add_child(paving)

func _north_lot_edge(x: float, half_width: float) -> float:
	var radius = RADIUS-BLOCK_INSET
	var dx = clampf(absf(x)+half_width-(extent.x-RADIUS),0.,radius)
	return center.y-extent.y+RADIUS-sqrt(radius*radius-dx*dx)+0.03

func _lot(mid: Vector2, size: Vector2):
	_pave_lot(mid,size)
	var bays = int((size.x-1)/3.35)
	var radius = RADIUS-BLOCK_INSET
	# Only occupied bays need a full car's depth. Shorten the paint at the
	# bend instead of pushing the whole row into the driving aisle.
	var start = mid.y-size.y/2
	for i in bays:
		if i%3!=1:
			var car_x = mid.x+(i+0.5-bays*0.5)*3.35
			start = maxf(start,_north_lot_edge(car_x,1.05)-0.5)
	var at = Vector3(mid.x,0.127,start)
	for i in bays+1:
		var x = (i-bays*0.5)*3.35
		var trim = maxf(0.,_north_lot_edge(mid.x+x,0.06)-start)
		box(street,at+Vector3(x,0.014,2.7+trim/2),Vector3(0.12,0.012,5.4-trim),"e5deb9")
		if i == bays or i%3 == 1:
			continue
		var pos = at+Vector3(x+1.675,0,2.72)
		var car = _place("Van" if i%3 else "Coupe",pos.x,pos.z,0.14,PI/2 if i%2 else -PI/2)
		traffic.vehicles.register(car)
		shade(street,pos+Vector3.UP*0.02,1.98,3.52)
		# Close the non-walkable sliver between adjacent pairs of parked cars.
		if i%3 == 2 and i+1 < bays:
			_block(Vector2(pos.x+1.675,pos.z),Vector2(3.145,2.88))
		elif i == 0 or i%3 == 2:
			_block(Vector2(pos.x,pos.z),Vector2(1.47,2.88))
	for s in [-1,1]:
		var p = mid+Vector2(s*(size.x/2-0.72),size.y/2-1.24)
		if ring(p)>-BLOCK_INSET-0.6:
			var pivot = mid+Vector2(s,1)*(size/2-Vector2.ONE*radius)
			p = pivot+(p-pivot).limit_length(radius-0.85)
		_lamp(p,"bee4ff")
		_block(p,Vector2.ONE*0.58)
		var sign = Vector3(p.x,2.31,p.y+0.22)
		box(street,sign,Vector3(0.94,1.04,0.1),"2859ae")
		var letter = Label3D.new()
		letter.text = "P"
		letter.font_size = 100
		letter.pixel_size = 0.009
		letter.position = sign+Vector3.BACK*0.07
		street.add_child(letter)

func _graves(mid: Vector2, size: Vector2):
	for i in range(-5,6):
		var slab = box(street,Vector3(mid.x,0.125,mid.y+i*1.03),Vector3(1.86,0.029,0.93),"676074" if i%2 else "746f83")
		slab.rotation.y = 0.04*sin(i*1.7)
	var count = floori((size.x*0.5-0.6)/3.4)
	for side in [-1,1]:
		for i in range(1,count+1):
			for row in [-1,1]:
				var p = mid+Vector2(i*3.4*side,row*2.85)
				_headstone(p,(i+row+side)%3==0)
		var gate = mid+Vector2(2.34*side,size.y/2-0.6)
		_lamp(gate,"bba3ff")
		_block(gate+Vector2(1.31*side,0),Vector2(1.9,0.56))
		var post = Vector3(gate.x,0.124,gate.y)
		for j in [0,1]:
			var column = post+Vector3.RIGHT*side*j*2.7
			box(street,column+Vector3.UP*0.66,Vector3(0.54,1.32,0.54),"4f4b60")
			box(street,column+Vector3.UP*1.33,Vector3(0.69,0.14,0.69),"878195")
			tube(street,column+Vector3.UP*1.5,0.39,0.08,0.23,"707080",4).rotation.y = PI/4
			box(street,post+Vector3(side*1.35,0.44+j*0.58,0),Vector3(2.7,0.09,0.07),"272437")
		for j in 8:
			var bar = post+Vector3(side*(0.39+j*0.27),0.64,0)
			tube(street,bar,0.043,0.043,1.28,"211f31",6)
			tube(street,bar+Vector3.UP*0.72,0.086,0.0,0.2,"545064",5)
		var tree = mid+Vector2(side*(size.x*0.5-1.2),0)
		tall.append(_place("Fir",tree.x,tree.y,0.12,side))
		_block(tree,Vector2.ONE*0.91)
		for k in 2:
			var p = gate+Vector2(side*(0.62+k*0.74),0)
			_place("Grass",p.x,p.y,0.08).scale*=0.58

func _headstone(p: Vector2, cross: bool):
	var at = Vector3(p.x,0.124,p.y)
	_block(p,Vector2(1.01,0.66))
	shade(street,at+Vector3.UP*0.02,1.22,0.82)
	box(street,at+Vector3.UP*0.13,Vector3(1.38,0.26,0.72),"56556a")
	var color = "858093" if cross else "9a9aad"
	if cross:
		box(street,at+Vector3.UP*0.91,Vector3(0.32,1.4,0.34),color)
		box(street,at+Vector3.UP*1.13,Vector3(1.08,0.29,0.36),color)
	else:
		box(street,at+Vector3.UP*0.65,Vector3(1.04,0.92,0.38),color)
		ball(street,at+Vector3.UP*1.1,Vector3(1.04,0.85,0.39),color)
		var epitaph := Label3D.new()
		epitaph.text = "RIP"
		epitaph.font_size = 44
		epitaph.pixel_size = 0.008
		epitaph.modulate = Color("373448")
		epitaph.outline_size = 0
		epitaph.position = at+Vector3(0,0.95,0.206)
		street.add_child(epitaph)
	for i in 2:
		var candle = at+Vector3(-0.49+i*0.22,0.14,0.51)
		tube(street,candle,0.072,0.072,0.27,"ffe2a7",8)
		ball(street,candle+Vector3.UP*0.19,Vector3(0.079,0.17,0.079),"+ff981b")
	light(street,at+Vector3(-0.44,0.5,0.69),"ffae51",0.9,1.55)
