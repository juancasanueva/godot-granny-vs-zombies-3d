extends RefCounted

const Fade = preload("res://foreground_fade.gd")

const KIT = preload("res://models/block/props.glb")
const COLORS = ["ff252a","ffb413","36ff8a"]
var cones := []
var balls := []
var bins := []
var carts := []
var seats := []
var signals := []
var loose := []
var uprights := []
var wires := []
var sign_text := {}
var flashers := []
var barrels := []

func build(map):
	var kit = KIT.instantiate()
	for part in kit.find_children("*","MeshInstance3D",true,false):
		map.models[part.name] = part.mesh
		part.mesh.surface_get_material(0).vertex_color_use_as_albedo = true
	kit.free()

	if map.mall:
		for block in map.blocks:
			if block.kind in ["storefront","arcade"]:
				var mid = block.rect.get_center()
				_cart(map,mid+Vector2(-3.2,6.1),0.17)
				_cart(map,mid+Vector2(5.8,7.3),-1.08)
		for side in [-1,1]:
			_lamp(map,Vector2(side*22,-4.5),0)
			_lamp(map,Vector2(side*40,-4.5),0)
			_lamp(map,Vector2(side*22,map.center.y*2+4.5),PI)
		return
	_cart(map,Vector2(-0.9,2.88),-1.12)
	if map.beach:
		_beach_balls(map)
	if map.station:
		# The platform edges and underpass ramps replace the suburban sidewalk.
		for side in [-1,1]:
			for x in [20.7,33.6,45.0]:
				_lamp(map,Vector2(x*side,-4.5),0)
				_lamp(map,Vector2(x*side,-51.5),PI)
			_bin(map,Vector2(side*22,-4.4))
			_bin(map,Vector2(side*22,-51.6))
			_cart(map,Vector2(side*29,-5.7),side*1.3)
		return
	if map.city:
		_cart(map,Vector2(4.16,-6.18),-0.7)
		_cart(map,Vector2(6.7,-6.39),1.12)
	for block in map.blocks:
		if block.kind == "lot":
			var aisle = Vector2(block.rect.get_center().x,block.rect.end.y-2.85)
			_cart(map,aisle+Vector2(-3.2,0),0.42)
			_cart(map,aisle+Vector2(3.2,0.42),-1.28)
			_cart(map,aisle+Vector2(-1.65,3.98),1.87)
		if block.kind == "park":
			var mid = block.rect.get_center()
			var offset = Vector2(8.65,7.3) if map.index == 0 else Vector2(3.9,-3.47)
			var frame = mid+offset
			_garden(map,mid,block.rect.size)
			_swings(map,frame)
			_movable(map,frame+Vector2(-0.74,2.38),true)
	for avenue in map.avenues:
		var rows = [0,map.center.y*2]
		if map.index:
			rows.append(map.center.y)
		for z in rows:
			var corner = Vector2(avenue-4.23,z-4.23)
			_signal(map,corner,0.0,false)
			_signal(map,Vector2(avenue+4.23,z+4.23),PI/2,true)

	_street_details(map)
	for at in [Vector2(-5.71,2.74),Vector2(-4.37,2.13),Vector2(-9.13,-2.81),
			Vector2(-5.83,-2.73),Vector2(-4.37,-2.21),Vector2(-3.06,1.56),
			Vector2(map.avenues[-1]+2.88,-6.7),Vector2(map.avenues[-1]-2.87,-10.16),
			Vector2(map.extent.x-2.81,map.center.y+1.23)]:
		_movable(map,at,false)
	if map.index:
		_movable(map,Vector2(-3.73,map.center.y+2.55),false)
		_movable(map,Vector2(0.39,map.center.y-2.38),false)

func mark_lane(map, at, approach):
	# A diagonal taper points toward the open lane.
	var across = approach.orthogonal()
	for i in 3:
		_movable(map,at+approach*(1.55+i*1.32)+across*(i-1)*0.61,false)
	var p = at+approach*2.15-across*0.99
	var beacon = map._place("Flasher",p.x,p.y,map.elevation(p))
	flashers.append(map.light(beacon,Vector3.UP*0.29,"ff3821",1.3,1.98))

func _garden(map,mid,size):
	var edge = size.x/2-2.22
	for side in [-1,1]:
		var color = "BloomSun" if side<0 else "BloomRose"
		# Follow the outer grass and flank the paths, not the walking surface.
		for offset in [Vector2(edge,2.4),Vector2(edge,4.0),Vector2(3.66,4.72)]:
			var p = mid+offset*side
			var flowers = map._place(color,p.x,p.y,0.12,side*0.18)
			flowers.scale *= 0.87
			map.shade(map.street,Vector3(p.x,0.137,p.y),1.37,0.93)
		for offset in [Vector2(edge-1.09,2.04),Vector2(edge+0.74,1.31),
				Vector2(2.31,4.42),Vector2(-1.92,1.93)]:
			var p = mid+offset*side
			var shrub = map._place("Fern",p.x,p.y,0.117,offset.x)
			shrub.scale *= 0.85 if offset.x<3 else 1.24
			map.shade(map.street,Vector3(p.x,0.14,p.y),0.94,0.77)
	if size.y>17:
		for i in 4:
			var p = mid+Vector2(-5.4+i*1.62,7.85+sin(i)*0.52)
			map._place("BloomSun" if i%2 else "BloomRose",p.x,p.y,0.12,i)
			map._place("Fern",p.x+0.55,p.y-0.8,0.12,i)

func _fixture(map,kind,p,radius,yaw=0.0):
	var y = map.elevation(p)
	var node = map._place(kind,p.x,p.y,y,yaw)
	map._block(p,Vector2.ONE*radius)
	map.shade(node,Vector3.UP*0.022,radius*1.45,radius*1.14)
	return node

func _lamp(map,p,yaw):
	var lamp = _fixture(map,"StreetLamp",p,0.49,yaw)
	map.wire_lamp(lamp,map.light(lamp,Vector3(0,3.98,1.94),"fff0cd",5.2,7.7))
	uprights.append(lamp)

func _street_details(map):
	var w = map.extent.x
	var north = map.center.y*2
	var near_spawn = Vector2(-5.84 if map.index==0 else 5.85,-4.76)
	# Keep a navigable strip between the north barrel and the district edge.
	var east = Vector2(w-4.5,north+(16.0 if map.road_layout==2 else 16.5))
	for at in [near_spawn,Vector2(-2,north-4.35),east]:
		var barrel = preload("res://fire_barrel.gd").new(map,Vector3(at.x,map.elevation(at),at.y))
		map.street.add_child(barrel,true)
		map._block(at,Vector2.ONE*0.82)
		barrels.append(barrel)
	# The west avenue cuts through a different stretch of curb in each district.
	var west_lamp = [-14.63,-17.7,-27.15][map.road_layout]
	var west_mailbox = [-10.49,-23.6,-9.24][map.road_layout]
	_lamp(map,Vector2(-1.57,-4.42),0.)
	_lamp(map,Vector2(west_lamp,-4.42),0.)
	_lamp(map,Vector2(17.2 if map.road_layout!=2 else 25.9,-4.42),0.)
	_lamp(map,Vector2(-2.44,north+4.41),PI)
	_lamp(map,Vector2(-18.22 if map.road_layout!=2 else -25.1,north+4.41),PI)
	for side in [-1,1]:
		_lamp(map,Vector2(side*(w-4.4),-12.5),-side*PI/2)
		_lamp(map,Vector2(side*(w-4.4),north+12.65),-side*PI/2)
		var radial = Vector2(side*0.86,-0.51).normalized()
		var p = Vector2(side*(w-12),north+12)+radial*7.65
		_lamp(map,p,atan2(radial.x,radial.y))
		var bend = Vector2(side*(w-12),-12)+Vector2(side,1).normalized()*16.13
		var signpost = _fixture(map,"BendSign",bend,0.51,0.56)
		if side<0:
			signpost.scale.x = -1
		uprights.append(signpost)
	for x in map.avenues:
		_lamp(map,Vector2(x-4.51,-12.63),PI/2)
		if map.index:
			_lamp(map,Vector2(x+4.51,north+10.2),-PI/2)
		_fixture(map,"Hydrant",Vector2(x+4.59,-4.72),0.55)
		_fixture(map,"DropBox",Vector2(x-4.7,north+4.74),0.83,0.36)
	for p in [Vector2(0.35,-3.04),Vector2(-10.2,4.35),Vector2(10.43,4.37),
			Vector2(-12.4,north-4.25),Vector2(5.2,north-4.25),
			Vector2(-w-4.27,map.center.y-3.1),Vector2(w+4.24,map.center.y+1.6)]:
		_bin(map,p)
	# Willow Park's avenue crosses the north sidewalk at x=8.
	var east_parking = [14.75,9.95,7.77][map.road_layout]
	for x in [-4.82,east_parking]:
		var parking = _fixture(map,"NoParking",Vector2(x,north+4.42),0.55,0.35)
		uprights.append(parking)
	_fixture(map,"Hydrant",Vector2(-4.14,-4.72),0.54)
	_fixture(map,"DropBox",Vector2(west_mailbox,-4.74),0.82,0.25)
	var stop_z = map.center.y-(4.55 if map.index else 2.33)
	for side in [-1,1]:
		var stop = _fixture(map,"StopSign",Vector2(side*(w-4.55),stop_z),0.55,0.42)
		var letters = Label3D.new()
		letters.text = "STOP"
		letters.position = Vector3(0,2.16,0.197)
		letters.font_size = 70
		letters.pixel_size = 0.005
		letters.outline_size = 0
		stop.add_child(letters)
		sign_text[stop] = letters
		uprights.append(stop)
	var xs = [[-21,-7.3,14.4,22],[-27,-20.3,2.52,10.4,24],[-32,-24,-7.4,8.2,23.1,32]][map.road_layout]
	_power_line(map,xs,-4.94,true)
	var end = int((w-map.RADIUS)/map.LOT)
	var houses = []
	for i in range(-end,end+1,2):
		houses.append(i*map.LOT)
	_power_line(map,houses,north-6.02,false)

func _power_line(map,xs,z,walkable):
	for i in xs.size():
		var pole = map._place("LinePole",xs[i],z,0.124)
		if walkable:
			map._block(Vector2(xs[i],z),Vector2.ONE*0.52)
		map.shade(pole,Vector3.UP*0.018,0.69,0.44)
		uprights.append(pole)
		if i>0:
			var span = map._place("PowerSpan",xs[i-1],z,pole.position.y)
			span.scale.x = (xs[i]-xs[i-1])/14.0
			wires.append(span)

func _sight_lines(game):
	# Fade only the foreground sections that cross Granny's silhouette.
	var eye = game.hero.position+Vector3.UP
	var ray = game.camera.position-eye
	for pole in uprights:
		var delta = pole.position-eye
		var distance = delta.dot(game.NEAR)
		var behind = distance>0 and distance<8.5
		var fade = 1.-smoothstep(0.45,1.12,absf(delta.dot(game.RIGHT))) if behind else 0.
		if pole.name.begins_with("StreetLamp"):
			var cap = delta+pole.basis*Vector3(0,4.32,1.86)
			var depth = cap.dot(game.NEAR)
			if depth>0 and depth<9:
				var across = absf(cap.dot(game.RIGHT))
				var height = absf(cap.y-ray.y*depth/ray.dot(game.NEAR))
				fade = maxf(fade,(1.-smoothstep(0.66,1.24,across))*(1.-smoothstep(1.0,1.66,height)))
		Fade.apply(pole,0.85*fade)
		if sign_text.has(pole):
			Fade.apply(sign_text[pole],pole.transparency)
	for span in wires:
		var t = (span.position.z-eye.z)/ray.z
		var local = eye+ray*t-span.position
		var u = local.x/(span.scale.x*14.0)
		var y = 5.53-2.36*u*(1.0-u)
		var crosses = t>0 and t<1 and u>-0.15 and u<1.15
		Fade.apply(span,0.84*(1.-smoothstep(1.35,2.12,absf(y-local.y))) if crosses else 0.)

func _swings(map, at):
	var frame = map._place("SwingFrame",at.x,at.y,0.124)
	map._block(at,Vector2(2.22,1.31))
	map.shade(frame,Vector3.UP*0.02,2.59,1.52)
	for side in [-1,1]:
		var seat = map._place("SwingSeat",at.x+side*0.85,at.y,3.074)
		seats.append(seat)
		map.shade(frame,Vector3(side*0.85,0.026,0),0.89,0.48)

func _signal(map, at, yaw, perpendicular):
	var pole = map._place("SignalPole",at.x,at.y,map.elevation(at),yaw)
	map._block(at,Vector2.ONE*0.5)
	map.shade(pole,Vector3.UP*0.017,0.52,0.52)
	var lens = MeshInstance3D.new()
	lens.mesh = map.models.LitLens
	lens.position = Vector3(2.04,3.48,0.279)
	pole.add_child(lens)
	var glow = map.light(lens,Vector3.BACK*0.21,COLORS[0],1.85,1.85)
	var colors = []
	for tint in COLORS:
		var paint = map.material("+"+tint)
		paint.emission_energy_multiplier = 4.2
		colors.append(paint)
	signals.append({lens=lens,glow=glow,colors=colors,phase=5.0 if perpendicular else 0.0,current=-1})

func _animate(time):
	for barrel in barrels:
		barrel.animate(time)
	for i in flashers.size():
		flashers[i].light_energy = 0.37+2.2*pow(maxf(0.0,sin(time*6.4+i)),3)
	for i in seats.size():
		seats[i].rotation.x = 0.21*sin(time*2.15+i*2.36)
	for head in signals:
		var phase = fmod(time+head.phase,10.0)
		var color = 0 if phase<5.0 else (2 if phase<8.75 else 1)
		if head.current != color:
			head.current = color
			head.lens.position.y = 3.48-0.43*color
			head.lens.material_override = head.colors[color]
			head.glow.light_color = Color(COLORS[color])

func _beach_balls(map):
	var kit = preload("res://models/block/beach_ball.glb").instantiate()
	var mesh = kit.get_node("BeachBall").mesh
	mesh.surface_get_material(0).vertex_color_use_as_albedo = true
	kit.free()
	var spots = [Vector2(-2.4,-2.4),Vector2(2.65,-1.2)]
	for block in map.blocks:
		if block.kind == "beach":
			for side in [-1,1]:
				spots.append(block.rect.get_center()+Vector2(side,side*3.55))
	for at in spots:
		_movable(map,at,true)
		var ball = balls.back()
		ball.model.name = "BeachBall"
		ball.model.mesh = mesh

func _movable(map, at, ball):
	var start = Vector3(at.x,map.elevation(at),at.y)
	var root = map.group(map.street,start)
	var model = MeshInstance3D.new()
	model.mesh = map.models["Football" if ball else "Cone"]
	root.add_child(model)
	map.shade(root,Vector3.UP*0.023,0.56,0.48)
	var item = {root=root,model=model,home=start,ball=ball}
	loose.append(item)
	if ball:
		balls.append(item)
	else:
		cones.append(item)

func _cart(map, at, yaw):
	var home = Vector3(at.x,map.elevation(at),at.y)
	var root = map.group(map.street,home)
	var model = MeshInstance3D.new()
	model.name = "ShoppingCart"
	model.mesh = map.models.ShoppingCart
	root.add_child(model)
	var wheels = []
	for x in [-0.37,0.37]:
		for z in [-0.54,0.54]:
			var fork = MeshInstance3D.new()
			fork.mesh = map.models.CartFork
			fork.position = Vector3(x,0.244,z)
			model.add_child(fork)
			var wheel = MeshInstance3D.new()
			wheel.mesh = map.models.CartWheel
			wheel.position = Vector3(0,-0.118,-0.036)
			fork.add_child(wheel)
			wheels.append(wheel)
	map.shade(root,Vector3.UP*0.02,1.35,1.91)
	var item = {root=root,model=model,home=home,ball=false,yaw=yaw,wheels=wheels}
	carts.append(item)
	loose.append(item)

func _bin(map, at):
	var home = Vector3(at.x,map.elevation(at),at.y)
	var root = map.group(map.street,home)
	var model = MeshInstance3D.new()
	model.name = "WheelieBin"
	model.mesh = map.models.WheelieBin
	root.add_child(model)
	var lid = MeshInstance3D.new()
	lid.mesh = map.models.BinLid
	lid.position.y = 1.249
	model.add_child(lid)
	map.shade(root,Vector3.UP*0.02,1.31,1.17)
	var item = {root=root,model=model,home=home,ball=false,lid=lid,debris=[]}
	bins.append(item)
	loose.append(item)

func reset():
	for item in loose:
		item.root.position = item.home
		item.model.basis = Basis.IDENTITY
		item.model.position = Vector3.UP*0.32 if item.ball else Vector3.ZERO
		if item.has("wheels"):
			item.root.rotation.y = item.yaw
			for wheel in item.wheels:
				wheel.get_parent().basis = Basis.IDENTITY
				wheel.basis = Basis.IDENTITY
		if item.has("lid"):
			item.lid.show()
			for piece in item.debris:
				piece.node.free()
			item.debris.clear()
			item.fall = 0.
			item.spill_time = 0.
		item.speed = Vector3.ZERO
		item.lift = 0.
		item.height = 0.
		item.tilt = 0.
		item.axis = Vector3.RIGHT
	_animate(0.0)

func _kick(item, direction, power):
	item.speed = direction*power
	if item.ball:
		item.lift = power*0.42
	elif item.tilt<0.1:
		item.axis = Vector3.UP.cross(direction).normalized()

func blast(center, radius):
	for item in loose:
		var delta = item.root.position-center
		delta.y = 0
		if delta.length() < radius+0.5:
			_kick(item,Vector3.RIGHT if delta.is_zero_approx() else delta.normalized(),8.5 if item.ball else 5.2)

func step(game,dt, motion):
	_animate(game.clock)
	_sight_lines(game)
	for bin in bins:
		if not bin.debris.is_empty() and bin.spill_time<1.0:
			_scatter(bin,minf(dt,0.1))
	var next = game.district.constrain(game.hero.position+motion)
	var movement = next-game.hero.position
	movement.y = 0
	for item in loose:
		var away = item.root.position-next
		away.y = 0
		var reach_sq = 1.04 if item.has("lid") else 0.69
		if item.has("wheels"):
			# The handle and nose stick out farther than the sides.
			var along = absf(away.normalized().dot(item.root.basis.z))
			reach_sq = pow(1.01+0.32*along,2)
		if away.length_squared()<reach_sq and away.dot(movement)>0 and item.speed.length_squared()<22:
			_kick(item,away.normalized(),6.7 if item.ball else 5.15)
		var resting = item.tilt==0 or item.tilt>=1.88
		if item.has("lid"):
			resting = item.fall==0 or item.fall>=1
		if item.speed.is_zero_approx() and item.lift==0 and resting:
			continue
		_advance(game,item,minf(dt,0.1))

func _advance(game,item,dt):
	var old = item.root.position
	var target = old+item.speed*dt
	var pos = game.district.constrain(target)
	if item.has("wheels"):
		pos = _cart_clearance(game.district,item,pos)
	var normal = pos-target
	normal.y = 0
	if normal.length_squared()>0.000001:
		item.speed = item.speed.bounce(normal.normalized())*0.49
	var travel = pos-old
	travel.y = 0
	pos.y = game.ground(pos)
	item.root.position = pos
	var drag = 3.25 if item.ball else 8.5
	if item.has("wheels"):
		drag = 3.75
	item.speed = item.speed.move_toward(Vector3.ZERO,dt*drag)
	if item.has("wheels"):
		_roll_cart(item,travel,dt)
	elif item.has("lid"):
		_topple(game.district,item,dt)
	elif item.ball:
		if travel.length_squared()>0.000001:
			var axis = Vector3.UP.cross(travel).normalized()
			item.model.basis = (Basis(axis,travel.length()/0.32)*item.model.basis).orthonormalized()
		if item.lift!=0 or item.height>0:
			item.lift -= dt*12.5
			item.height += item.lift*dt
			if item.height<=0:
				item.height = 0.
				item.lift = -item.lift*0.48 if item.lift < -0.75 else 0.
		item.model.position.y = 0.32+item.height
	else:
		item.tilt = minf(1.88,item.tilt+dt*6.7)
		item.model.basis = Basis(item.axis,item.tilt)
		item.model.position.y = 0.345*sin(item.tilt)

func _cart_clearance(map,cart,pos):
	# The district already accounts for a walker's radius. Check the extra
	# length of the trolley without adding moving obstacles to zombie routes.
	for side in [-1,1]:
		var offset = cart.root.basis.z*(side*0.42)
		pos = map.constrain(pos+offset)-offset
	for other in loose:
		if other.root == cart.root:
			continue
		var gap = pos-other.root.position
		gap.y = 0
		if not other.has("wheels"):
			if gap.length_squared()<1.15*1.15 and gap.dot(cart.speed-other.speed)<0:
				_kick(other,-gap.normalized(),maxf(2.4,cart.speed.length()))
			continue
		if gap.length_squared()<1.55*1.55 and gap.dot(cart.speed)<0:
			var normal = gap.normalized()
			var impulse = normal*cart.speed.dot(normal)*0.75
			other.speed += impulse
			cart.speed -= impulse
			pos = map.constrain(pos+normal*(1.55-gap.length()))
	return pos

func _roll_cart(cart,travel,dt):
	if travel.is_zero_approx():
		return
	var frame = cart.root.basis
	var forward = frame.z if frame.z.dot(travel)>=0 else -frame.z
	# Follow the push gently, leaving the casters free to turn more sharply.
	var turn = clampf(forward.cross(travel).y*0.83,-dt*2.7,dt*2.7)
	cart.root.rotation.y += turn
	for wheel in cart.wheels:
		var fork = wheel.get_parent()
		var offset = frame*fork.position
		var delta = travel+cart.root.basis*fork.position-offset
		var local = cart.root.basis.inverse()*delta
		fork.rotation.y = atan2(local.x,local.z)
		wheel.basis = (Basis(Vector3.RIGHT,delta.length()/0.126)*wheel.basis).orthonormalized()

func _topple(map, bin, dt):
	if bin.fall>=1.0:
		return
	bin.fall = minf(1.0,bin.fall+dt*1.7)
	var progress = smoothstep(0.15,0.88,bin.fall)
	bin.tilt = PI*0.5*progress
	var direction = bin.axis.cross(Vector3.UP)
	bin.model.basis = Basis(bin.axis,bin.tilt)
	# Keep the contact edge on the ground and the body over its moving shadow.
	var rim = 0.505*absf(direction.x)+0.455*absf(direction.z)
	bin.model.position = (Vector3.UP*rim-direction*0.58)*sin(bin.tilt)
	if bin.lid.visible and progress>0.46:
		bin.lid.hide()
		_spill(map,bin,direction)

func _spill(map, bin, direction):
	var start = bin.root.position+bin.model.position+bin.model.basis.y*bin.lid.position.y
	var across = bin.axis
	# Mesh, forward and sideways travel, resting height and rotation, flight time.
	var contents = [
		["BinLid",1.94,-1.37,0.05,0.,0.63],
		["BinBag",1.48,0.29,0.0,0.,0.48],
		["SodaCan",2.84,-0.27,0.12,PI/2,0.54],
		["Bottle",1.11,1.21,0.12,PI/2,0.59],
		["Newsprint",2.32,1.02,0.025,0.,0.71],
		["SodaCan",1.13,-0.65,0.12,PI/2,0.39],
		["Newsprint",3.17,-1.06,0.025,0.,0.76]]
	for row in contents:
		var end = map.constrain(start+direction*row[1]+across*row[2])
		# Deflect blocked throws along the kerb instead of piling up under the bin.
		if (end-bin.root.position).length_squared()<1.15:
			end = map.constrain(bin.root.position+across*signf(row[2])*row[1]-direction*absf(row[2]))
		end.y = map.elevation(Vector2(end.x,end.z))+row[3]
		var node = map._place(row[0],start.x,start.z,start.y)
		node.basis = bin.model.basis
		bin.debris.append({node=node,start=start,end=end,angle=bin.tilt,rest=row[4],duration=row[5]})

func _scatter(bin,dt):
	bin.spill_time += dt
	for i in bin.debris.size():
		var piece = bin.debris[i]
		var t = minf(1.,bin.spill_time/piece.duration)
		var bounce = clampf((bin.spill_time-piece.duration)/0.22,0.,1.)
		var arc = 9.*piece.duration*piece.duration*t*(1.-t)+0.53*bounce*(1.-bounce)
		piece.node.position = piece.start.lerp(piece.end,t)+Vector3.UP*arc
		var spin = lerpf(piece.angle,piece.rest+TAU,t)+0.45*sin(PI*bounce)
		piece.node.basis = Basis(Vector3.UP,i*2.35*t)*Basis(bin.axis,spin)
