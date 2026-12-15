extends "res://shapes.gd"

const Fade = preload("res://foreground_fade.gd")
const AQUA = "63fff2"
const ROSE = "ff639b"
var parking = preload("res://mall_parking.gd").new()
var signs := []
var foreground := []
var fade = Fade.new()
var powered := true

func load_models(map):
	var kit = preload("res://models/block/mall.glb").instantiate()
	for part in kit.find_children("*","MeshInstance3D",true,false):
		map.models[part.name] = part.mesh
		part.mesh.surface_get_material(0).vertex_color_use_as_albedo = true
	kit.free()

func build_block(map,kind,mid):
	if kind == "parking":
		parking.build(map,self,mid)
		return mid
	if kind == "food":
		_food_court(map,mid)
	if kind == "arcade" or (kind == "storefront" and absf(mid.x)>20):
		# Broken-up seating islands leave a continuous route past the cabinets.
		var gap = 7.8 if kind == "arcade" else 12.0
		for side in [-1,1]:
			var seat = mid+Vector2(side*gap,-3.3)
			map._bench(seat,side)
			for offset in [-1,1]:
				var fern = _fixture(map,"MallFern",seat+Vector2(offset*2.3,0))
				watch(fern,fern.transform*fern.get_aabb())
	return mid+Vector2(0,6)

func watch(node,bounds: AABB):
	var parts = node.find_children("*","GeometryInstance3D",true,false)
	if node is GeometryInstance3D:
		parts.append(node)
	foreground.append({parts=parts,bounds=bounds.grow(.35),blocked=false})

func sight_lines(hero: Vector3,camera: Vector3):
	parking.sight_lines(hero)
	for prop in foreground:
		var blocked = prop.bounds.intersects_segment(hero+Vector3.UP,camera) != null \
			or prop.bounds.intersects_segment(hero+Vector3.UP*2.4,camera) != null
		if blocked != prop.blocked:
			prop.blocked = blocked
			for part in prop.parts:
				fade.attraction(part,blocked)

func register_sign(label: Label3D,bulb: OmniLight3D = null):
	signs.append({label=label,bulb=bulb})
	_switch(signs.back(),powered)

func _switch(sign,on):
	sign.label.visible = on
	if sign.bulb:
		sign.bulb.visible = on

func set_power(on):
	powered = on
	for sign in signs:
		_switch(sign,on)

func step(time: float,flashes: bool):
	parking.step(time)
	if powered:
		for i in signs.size():
			var phase = fposmod(time+i*1.73,5.3)
			_switch(signs[i],not flashes or time < 1.0 or phase < 4.93 or (phase > 5.02 and phase < 5.18))

func neon(node,at,text,size,tint):
	var label := Label3D.new()
	label.position = at
	label.font_size = 100
	label.pixel_size = size/100.
	label.outline_size = 7
	label.outline_modulate = Color("261329")
	label.modulate = Color(tint)
	label.text = text
	node.add_child(label)
	register_sign(label,light(node,at+Vector3(0,-.8,1.3),tint,5.2,8.5))
	return label

func _fixture(map,kind,p,yaw = 0.):
	var node = map._place(kind,p.x,p.y,.124,yaw)
	var bounds = node.transform*node.get_aabb()
	var half = Vector2(bounds.size.x,bounds.size.z)*.5
	if kind == "MallFern":
		half = Vector2.ONE*.82
	map._block(p,half+Vector2.ONE*.32)
	shade(map.street,Vector3(p.x,.143,p.y),half.x*1.53,half.y*1.5)
	return node

func _food_court(map,mid):
	for i in 3:
		var at = mid+Vector2((i-1)*11,-5.33)
		var bar = _fixture(map,"Diner" if i == 1 else "Counter",at)
		neon(bar,Vector3(0,3.47,1.72),["SODA   POP","BURGER   CLUB","NOODLES"][i],1.02,ROSE if i==1 else AQUA)
		watch(bar,bar.transform*bar.get_aabb())
	for side in [-1,1]:
		for i in 3:
			var p = mid+Vector2(side*(4.4+i*4.8),2.44 if i%2 else 4.66)
			var booth = _fixture(map,"Booth",p,side*.17*(i-1))
			watch(booth,booth.transform*booth.get_aabb())
		var plant = _fixture(map,"MallFern",mid+Vector2(side*10,8))
		watch(plant,plant.transform*plant.get_aabb())
	_marquee(map,Vector3(mid.x,4.36,mid.y+8.23),"FOOD   COURT",0.)

func _marquee(map,at,text,yaw):
	var frame = group(map.street,at)
	frame.rotation.y = yaw
	box(frame,Vector3.ZERO,Vector3(10,1.53,.32),"241930")
	for side in [-1,1]:
		box(frame,Vector3(4.2*side,2.1,0),Vector3(.06,3.2,.06),"534758")
		box(frame,Vector3(0,.71*side,.17),Vector3(10,.064,.06),"2cb1ae")
		var jewel = box(frame,Vector3(side*4.88,0,.2),Vector3(1.47,1.47,.15),"cf306d")
		jewel.rotation.z = PI/4
	var label = neon(frame,Vector3(0,0,.21),text,.88,ROSE)
	for side in [-1,1]:
		var jewel = box(label,Vector3(4.88*side,0,.11),Vector3(.85,.85,.075),"+"+AQUA)
		jewel.rotation.z = PI/4
		for i in 3:
			box(label,Vector3(side*(5.72+i*.2),.19*(1-i),0),Vector3(1.5,.06,.05),"+"+ROSE)
	watch(frame,frame.transform*AABB(Vector3(-6.9,-1,-.2),Vector3(13.8,2,.56)))

func perimeter(map):
	_marquee(map,Vector3(-5,4.6,-5),"MIDNIGHT MALL",.69)
	# Follow the outer edge, not the inner curb, so bays meet at the bends.
	var points = map.outline()
	var length = 0.
	for i in range(1,points.size()):
		length += points[i].distance_to(points[i-1])
	var spacing = length/roundf(length/7.9)
	var distance = spacing*.5
	var n = 0
	for i in range(1,points.size()):
		var edge = points[i]-points[i-1]
		var normal = edge.normalized().rotated(-PI/2)
		while distance < edge.length():
			var p = points[i-1]+edge.normalized()*distance
			var at = p+normal*6.86
			var bay = map._place("ShutterBay",at.x,at.y,.124,-edge.angle())
			if absf(normal.x*normal.y) > 0.001:
				bay.scale.x = 1.64
			if n%3 == 1:
				neon(bay,Vector3(0,3.83,.21),["VINYL","MALL  86","SALE","GIFT SHOP"][n%4],.82,ROSE if n%2 else AQUA)
			if n%3 == 0:
				map._lamp(p+normal*5.77,AQUA if n%2 else ROSE)
			watch(bay,bay.transform*bay.get_aabb())
			distance += spacing
			n += 1
		distance -= edge.length()

func carry(pos: Vector3,dt: float) -> Vector3:
	return parking.carry(pos,dt)
