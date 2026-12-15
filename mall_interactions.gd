extends RefCounted

const Fade = preload("res://foreground_fade.gd")
const STORES = [
	["Discs","VINYL  FEVER","ff5895"],
	["Photo","FLASH  PHOTO","34fff2"],
	["Skates","ROLLER  CITY","ffba42"],
]
const FLOOR = 0.124
var glazing = preload("res://downtown.gd").new()
var walls: Array[Rect2] = []
var stores := []
var games := []
var marquee: Node3D
var arcade_bounds: AABB

func build(map):
	var kit = preload("res://models/block/mall_props.glb").instantiate()
	for part in kit.find_children("*","MeshInstance3D",true,false):
		map.models[part.name] = part.mesh
		part.mesh.surface_get_material(0).vertex_color_use_as_albedo = true
	kit.free()
	glazing.glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glazing.glass.albedo_color = Color("6dcffa55")
	glazing.glass.roughness = 0.15
	for block in map.blocks:
		var mid = block.rect.get_center()
		if block.kind == "storefront":
			_shop(map,mid+Vector2(0,3),STORES[stores.size()])
		elif block.kind == "arcade":
			_arcade(map,mid+Vector2(0,1.5))
	map.obstacles.append_array(walls)

func _label(parent,at,title,tint,size):
	var label := Label3D.new()
	label.text = title
	label.position = at
	label.font_size = 100
	label.pixel_size = size
	label.outline_size = 6
	label.outline_modulate = Color(tint).darkened(0.75)
	label.modulate = Color(tint)*2.5
	label.modulate.a = 1.0
	parent.add_child(label)
	return label

func _sign(map,parent,at,title,tint):
	var sign_label = _label(parent,at,title,tint,0.0105)
	var bulb = map.light(parent,at+Vector3(0,-0.83,0.96),tint,3.8,6.1)
	map.mall.register_sign(sign_label,bulb)

func _shop(map,at,style):
	var name = style[0]
	var tint = style[2]
	var front = map._place(name+"Front",at.x,at.y,FLOOR)
	var displays = []
	for bay in [-4.65,0,4.65]:
		var stock = map._place(name+"Stock",at.x+bay,at.y,FLOOR)
		displays.append({mesh=stock,bounds=stock.transform*stock.get_aabb()})
	_sign(map,front,Vector3(0,3.36,0.68),style[1],tint)
	var base = map.group(map.street,Vector3(at.x,FLOOR,at.y))
	map.box(base,Vector3(0,0.015,-4.08),Vector3(14.55,0.03,8.35),"302446")
	for side in [-1,1]:
		map.box(base,Vector3(side*7.26,0.17,-4.1),Vector3(0.44,0.34,8.52),tint)
		map.light(base,Vector3(side*3.65,2.6,-5.7),tint,2.8,6.4)
		walls.append(Rect2(at+Vector2(side*7.26-0.56,-8.7),Vector2(1.12,9.33)))
	walls.append(Rect2(at+Vector2(-7.82,-8.7),Vector2(15.64,2.02)))
	# Old leaflets spill through the half-open shutter.
	for i in 7:
		var paper = map.box(base,Vector3(4.7+1.3*sin(i*3.4),0.045,0.64*i-1.6),
			Vector3(0.35,0.01,0.48),tint if i%3==0 else "deccb1")
		paper.rotation.y = 1.4*i
	var windows = []
	# Keep the last bay open even before a window breaks.
	for i in 3:
		windows.append(_window(map,at+Vector2(-5.2+i*3.6,0),tint))
	var sale = map.group(windows[stores.size()],Vector3(0.61,1.66,0.1))
	sale.rotation.z = -0.22
	map.box(sale,Vector3.ZERO,Vector3(1.73,0.83,0.06),"c63850")
	_label(sale,Vector3(0,0,0.05),["-70%","SALE","-50%"][stores.size()],"ffec89",0.0056)
	stores.append({front=front,windows=windows,displays=displays,bounds=front.transform*front.get_aabb(),
		area=Rect2(at-Vector2(7.26,8.4),Vector2(14.52,8.4))})

func _window(map,at,tint):
	# Downtown's hit, blast and repair paths expect world-space pane roots.
	var root = map.group(map.street,Vector3(at.x,FLOOR,at.y))
	# Keep a glowing sill under the cutaway so the remaining glass is legible inside.
	map.box(root,Vector3(0,0.10,0),Vector3(3.57,0.20,0.16),"35426d")
	map.box(root,Vector3(0,0.21,0),Vector3(3.57,0.04,0.17),"+"+tint)
	var pane = map.group(root)
	var face = map.box(pane,Vector3(0,1.36,0),Vector3(3.6,2.68,0.056),"ffffff")
	face.material_override = glazing.glass
	for side in [-1,1]:
		map.box(pane,Vector3(side*1.76,1.36,0),Vector3(0.08,2.69,0.11),"5f6389")
	for i in 2:
		map.box(pane,Vector3(-1+i*0.25,1.78,0.06),Vector3(0.085,1.15,0.04),"b6faff").rotation.z = -0.5
	map.box(pane,Vector3(0,0.65,0.06),Vector3(3.59,0.074,0.05),"+"+tint)
	var cracks = map.group(pane,Vector3(0,1.34,0.12))
	for j in 7:
		var angle = j*TAU/7
		var ray = Vector3.RIGHT.rotated(Vector3.BACK,angle)
		map.box(cracks,ray*0.35,Vector3(0.7,0.037,0.02),"deffff").rotation.z = angle
	cracks.hide()
	var rect = Rect2(at-Vector2(1.8,0.46),Vector2(3.6,0.92))
	map.obstacles.append(rect)
	glazing.panes.append({pane=true,node=root,rect=rect,hp=2,cracks=cracks,wood=false})
	return pane

func _arcade(map,at):
	marquee = map.group(map.street,Vector3(at.x,FLOOR,at.y))
	map.box(marquee,Vector3(0,3.19,0),Vector3(8.43,1.31,1.26),"271844")
	for side in [-1,1]:
		map.box(marquee,Vector3(0,3.19+side*0.57,0.65),Vector3(8.42,0.048,0.06),"+fe4384")
	_sign(map,marquee,Vector3(0,3.19,0.68),"PIXEL  PALACE","8cfcff")
	walls.append(Rect2(at-Vector2(4.54,1.02),Vector2(9.08,2.23)))
	arcade_bounds = AABB(marquee.position-Vector3(4.25,0,0.7),Vector3(8.5,3.9,1.55))
	for i in range(-2,3):
		var model = "StarRush" if i%2 else "ByteRace"
		var node = map._place(model,at.x+i*1.68,at.y,FLOOR)
		var tint = "ff68b3" if i%2 else "42feff"
		var screen = _label(node,Vector3(0,1.76,0.47),"PLAY",tint,0.0037)
		var bar = map.box(node,Vector3(0,1.49,0.46),Vector3(0.24,0.043,0.028),"+"+tint)
		games.append({node=node,screen=screen,bar=bar,used=false})

func step(time):
	for i in games.size():
		games[i].bar.position.x = sin(time*3.2+i)*0.41

func nearby(pos: Vector3) -> Dictionary:
	for machine in games:
		var delta = pos-machine.node.position
		if not machine.used and absf(delta.x)<=0.84 and delta.z>0.8 and delta.z<2.42:
			return {title="PLAY • FREE JAM BURST",room=self,action=machine}
	return {}

func use(game,machine):
	machine.used = true
	machine.screen.text = "OVER"
	machine.bar.hide()
	# The credit bypasses the cooldown and leaves a regular burst ready.
	game.jam = 0.0
	game.burst()
	game.jam = 0.0

func reset(map):
	glazing.reset(map)
	for machine in games:
		machine.used = false
		machine.screen.text = "PLAY"
		machine.bar.show()
	sight_lines(Vector3.ZERO,Vector3.UP)

func near_store(p: Vector2) -> bool:
	for store in stores:
		if store.area.grow(1.0).has_point(p):
			return true
	return false

func sight_lines(hero,camera) -> bool:
	var eye = hero+Vector3.UP
	var indoor = false
	for store in stores:
		var clear = store.bounds.intersects_segment(eye,camera) == null
		store.front.visible = clear
		for window in store.windows:
			window.visible = clear
		for display in store.displays:
			var blocked = display.bounds.intersects_segment(eye,camera) != null
			Fade.apply(display.mesh,0.87 if blocked else 0.0)
		if store.area.has_point(Vector2(hero.x,hero.z)):
			indoor = true
	if marquee:
		var blocked = arcade_bounds.intersects_segment(eye,camera) != null
		marquee.visible = not blocked
		for machine in games:
			Fade.apply(machine.node,0.87 if blocked else 0.0)
			machine.screen.visible = not blocked
			machine.bar.visible = not blocked and not machine.used
	return indoor
