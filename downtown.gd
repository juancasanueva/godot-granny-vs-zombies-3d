extends RefCounted

const KITS = [
	preload("res://models/block/retail.glb"),
	preload("res://models/block/worksites.glb"),
	preload("res://models/block/responders.glb"),
	preload("res://models/block/wreck.glb"),
]
const GROUND = 0.124
const Shop = preload("res://shop_interior.gd")
var rooms := []
var seals: Array[Rect2] = []
var panes := []
var signs := []
var beacons := []
var buildings := []
var powered := true
var glass := StandardMaterial3D.new()

func load_models(map):
	for source in KITS:
		var kit = source.instantiate()
		for part in kit.find_children("*","MeshInstance3D",true,false):
			map.models[part.name] = part.mesh
			part.mesh.surface_get_material(0).vertex_color_use_as_albedo = true
		kit.free()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color("57bad04d")
	glass.roughness = 0.15

func _structure(map, model, at, yaw := 0.0):
	var mesh = map._place(model,at.x,at.y,GROUND,yaw)
	var bounds = mesh.transform * mesh.get_aabb()
	buildings.append({mesh=mesh,bounds=bounds})
	var footprint = Rect2(Vector2(bounds.position.x,bounds.position.z),Vector2(bounds.size.x,bounds.size.z))
	map.obstacles.append(footprint.grow(0.35))
	return mesh

func build_block(map, kind, mid):
	var side = signf(mid.x)
	match kind:
		"market":
			_shop(map,mid+Vector2(1.75,4.9),"Market","NIGHT MART","38ffde")
			_shop(map,mid+Vector2(-6.5,4.9),"Shutter","VIDEO","ff549d")
			return mid + Vector2(0,6.35)
		"shops":
			_shop(map,mid+Vector2(-6.5,4.7),"Shutter","ARCADE","e254ff")
			_shop(map,mid+Vector2(0,4.7),"Shutter","DONUTS","ff7154")
			_shop(map,mid+Vector2(6.5,4.7),"Shutter","MOTEL","55baff")
			return mid + Vector2(0,6.35)
		"fuel":
			for x in [-4.6,4.6]:
				var island = _structure(map,"FuelIsland",mid+Vector2(x,-1.2))
				map.light(island,Vector3(0,2.85,0),"8affee",3.9,5.6)
				for stripe in [-1,1]:
					map.box(island,Vector3(stripe*2.35,0.015,3.54),Vector3(0.11,0.015,3.7),"ffcb65")
			_structure(map,"FuelSign",mid+Vector2(6.4*side,3.8))
		"site":
			_structure(map,"BuildingSite",mid+Vector2(3.2*side,-1.8))
			_structure(map,"Digger",mid+Vector2(-4.4*side,1.9),0.0 if side>0 else PI)
			_structure(map,"Stockpile",mid+Vector2(-4.6*side,-2.25))
			_structure(map,"Stockpile",mid+Vector2(4.5*side,3.55))
			map.light(map.street,Vector3(mid.x,3.6,mid.y+1.6),"ff9833",3.3,6.4)
	return mid+Vector2(0,2.6)

func perimeter(map):
	Shop.register_walls(map,rooms)
	seals = Shop.closed_areas(rooms)
	map.obstacles.append_array(seals)
	var north = -map.extent.y*2
	for i in range(-5,6):
		var tower = map._place("CityTower",8.6*i,north-14.5,0.1)
		tower.scale.y = 0.65+0.12*posmod(i*3,7)
		if abs(i)<5:
			map._lamp(Vector2(8.6*i+1.7,north-5.02))
	for i in 6:
		var west = map._place("CityTower",-map.extent.x-6.5,-4.5-i*8.1,0.12,PI/2)
		west.scale.y = 0.59+0.17*(i%4)
	for i in range(-3,4):
		var x = i*10.6
		map._place("Market" if i%2 == 0 else "Shutter",x,north-6.9,GROUND)
		_neon(map,map.street,Vector2(x,north-6.9),["GROCER","DISCS","NIGHT MART","BAR"][posmod(i,4)],
			"fb58af" if i%2 else "6be9ff",4.9 if i%2 else 8.6)
		map._lamp(Vector2(x,4.65))

func _neon(map, parent, at, text, tint, width):
	var base = Vector3(at.x,GROUND+3.28,at.y+0.32)
	map.box(parent,base,Vector3(width,0.99,0.10),"1e1836")
	var sign_node = map.group(parent,base)
	sign_node.name = "Neon"+text.replace(" ","")
	var title = Label3D.new()
	title.text = text
	title.font_size = 100
	title.pixel_size = minf(0.009,width/(text.length()*83.0))
	title.outline_size = 8
	title.outline_modulate = Color(tint).darkened(0.65)
	title.modulate = Color(tint)*2.7
	title.modulate.a = 1.0
	title.position.z = 0.072
	sign_node.add_child(title)
	for side in [-1,1]:
		map.box(sign_node,Vector3(0,side*0.46,0.06),Vector3(width-0.09,0.043,0.05),"+"+tint)
	map.light(sign_node,Vector3(0,-0.65,0.86),tint,3.2,5.2)
	signs.append(sign_node)

func _shop(map, at, model, text, tint):
	var market = model == "Market"
	var half = 5.0 if market else 3.0
	var shell = map._place(model,at.x,at.y,GROUND)
	var front = map.group(map.street)
	_neon(map,front,at,text,tint,half*1.72)
	var bounds = shell.transform*shell.get_aabb()
	# Don't fade the shop just for standing under its awning.
	bounds.size.z = at.y - bounds.position.z
	var room = Shop.build(map,shell,front,at,half,text,tint)
	room.bounds = bounds
	rooms.append(room)
	var count = 3 if market else 2
	var span = (2*half-0.8)/count
	for i in count:
		var mid = at+Vector2(span*(i-(count-1)*0.5),0)
		var pane = map.group(front,Vector3(mid.x,GROUND,mid.y))
		pane.name = "Window"
		var face = map.box(pane,Vector3(0,1.34,0),Vector3(span,2.31,0.055),"ffffff")
		face.material_override = glass
		for side in [-1,1]:
			map.box(pane,Vector3(side*(span/2-0.03),1.32,0.04),Vector3(0.065,2.47,0.09),"394960")
		map.box(pane,Vector3(0,0.82,0.04),Vector3(span,0.09,0.05),tint)
		if market:
			for j in 2:
				map.box(pane,Vector3(-0.74+j*0.2,1.8,0.05),Vector3(0.07,0.81,0.02),"8cd6dc").rotation.z = -0.5
		else:
			for j in 3:
				var wood = map.box(pane,Vector3(0,0.55+j*0.66,0.12),Vector3(span+0.05,0.23,0.095),"97613b" if j%2 else "805032")
				wood.rotation.z = 0.19 if j%2 else -0.13
		var cracks = map.group(pane,Vector3(0,1.28,0.17))
		for j in 6:
			var ray = Vector3.RIGHT.rotated(Vector3.BACK,j*1.04)
			map.box(cracks,ray*0.26,Vector3(0.53,0.028,0.02),"d9fbff").rotation.z = j*1.04
		cracks.hide()
		var rect = Rect2(mid-Vector2(span/2,0.46),Vector2(span,0.92))
		map.obstacles.append(rect)
		var rail = map.group(room.floor_root,Vector3(mid.x-at.x,0,0))
		map.box(rail,Vector3(0,0.12,0),Vector3(span,0.24,0.12),"31415c")
		map.box(rail,Vector3(0,0.25,0),Vector3(span,0.03,0.14),"+"+tint)
		panes.append({pane=true,node=pane,rect=rect,hp=2,cracks=cracks,wood=not market,room=room,rail=rail})

func wire_beacons(map, car):
	var police = car.name.begins_with("PoliceCruiser")
	for i in car.mesh.get_surface_count():
		var mat = car.get_active_material(i)
		if mat.resource_name not in ["BeaconRed","BeaconBlue"]:
			continue
		var red = mat.resource_name == "BeaconRed"
		var bulb = mat.duplicate()
		car.set_surface_override_material(i,bulb)
		var at = Vector3(-0.12,2.05,-0.43 if red else 0.43) if police else Vector3(0.32,2.69,0)
		var beam = map.light(car,at,"ff2042" if red else "278aff",2.0,4.6)
		beacons.append({light=beam,bulb=bulb,phase=car.position.x+float(red)*PI})

func sight_lines(hero, camera):
	for b in buildings:
		var blocked = b.bounds.intersects_segment(hero+Vector3.UP,camera) != null
		b.mesh.transparency = 0.87 if blocked else 0.0
	for room in rooms:
		var blocked = room.bounds.intersects_segment(hero+Vector3.UP,camera) != null
		Shop.cutaway(room,blocked,hero)

func set_power(on):
	powered = on
	for room in rooms:
		room.lights.visible = on
	for sign_node in signs:
		sign_node.visible = on

func step(time):
	for i in signs.size():
		var t = fposmod(time+i*1.79,5.8+i*0.12)
		signs[i].visible = powered and not (t<0.11 or (t>0.22 and t<0.37))
	for beacon in beacons:
		if not beacon.light.visible:
			continue
		var strength = pow(maxf(0.0,sin(time*6.6+beacon.phase)),2.0)
		beacon.light.light_energy = strength*5.0
		beacon.bulb.emission_energy_multiplier = 0.12+strength*4.2

func first_hit(start, end, closest):
	var distance = start.distance_squared_to(closest.point) if closest else INF
	for pane in panes:
		if pane.hp <= 0:
			continue
		var half = Vector3(pane.rect.size.x/2,1.24,0.14)
		var bounds = AABB(pane.node.position+Vector3.UP*1.27-half,half*2)
		var point = bounds.intersects_segment(start,end)
		if point != null and start.distance_squared_to(point) < distance:
			distance = start.distance_squared_to(point)
			closest = {gate=pane,point=point}
	return closest

func blast(game,center,radius):
	for pane in panes:
		var delta = center-pane.node.position
		delta.x = maxf(0,absf(delta.x)-pane.rect.size.x/2)
		delta.y = 0
		if pane.hp>0 and delta.length() <= radius:
			hit(game,pane,2)

func hit(game,pane,amount):
	var pos = pane.node.position+Vector3.UP*1.23
	pane.hp = maxi(0,pane.hp-amount)
	pane.cracks.show()
	game.sound("clang")
	if pane.hp > 0:
		game.spray(pos,"+9cffff",5)
		return
	_remove(game.district,pane.rect)
	if pane.has("room"):
		pane.rail.hide()
		if not pane.room.open:
			pane.room.open = true
			_reseal(game.district)
	pane.node.hide()
	game.shake = maxf(game.shake,0.14)
	for i in 21:
		var offset = Vector3(sin(i*7.7),cos(i*9.1),0)
		var wood = pane.wood and i%3==0
		var piece = game.art.box(game.effects,pos+offset,Vector3(0.74 if wood else 0.18,0.095,0.039),
			"995536" if wood else "97e9f4")
		game.effects._add(piece,"chip",1.3,offset*2.3+Vector3(0,2.2,1.2+(i%5)*0.58))

func _remove(map,rect):
	map.remove_block(rect)
	# Grid rounding shares edge cells with jambs, panes and furnishings.
	for obstacle in map.obstacles:
		if obstacle.intersects(rect.grow(0.2)):
			map._mark_cells(obstacle,true)

func _reseal(map):
	for rect in seals:
		_remove(map,rect)
	seals = Shop.closed_areas(rooms)
	for rect in seals:
		map.add_block(rect)

func reset(map):
	for pane in panes:
		if pane.hp == 0:
			map.add_block(pane.rect)
		pane.hp = 2
		pane.node.show()
		pane.cracks.hide()
		if pane.has("room"):
			pane.rail.show()
	for room in rooms:
		Shop.cutaway(room,false,Vector3.ZERO)
		room.open = false
	if not rooms.is_empty():
		_reseal(map)
	set_power(true)
