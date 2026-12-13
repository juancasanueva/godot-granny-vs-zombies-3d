extends "res://carnival.gd"

# Ticket booths share the fairground's damage, occlusion and replay rules.
# The district owns the platform lamps; the train runs on independent power.
var booths := attractions
var boards := []
var models := {}

func _init():
	var kit = preload("res://models/block/station.glb").instantiate()
	for part in kit.find_children("*","MeshInstance3D",true,false):
		models[part.name] = part.mesh
		part.mesh.surface_get_material(0).vertex_color_use_as_albedo = true
	kit.free()

func _model(parent,kind):
	var node = MeshInstance3D.new()
	node.mesh = models[kind]
	node.name = kind
	parent.add_child(node,true)
	return node

func train_car(parent: Node3D,engine: bool) -> Node3D:
	var car = _model(parent,"Locomotive" if engine else "Coach")
	if engine:
		light(car,Vector3(4.44,1.58,0),"ffda87",6.4,6.1)
	return car

func _letter(node,at,text,size,color):
	var label = Label3D.new()
	label.position = at
	label.font_size = 88
	label.pixel_size = size/88.
	label.text = text
	label.outline_size = 3
	label.outline_modulate = Color("20192c")
	label.modulate = Color(color)
	node.add_child(label)
	return label

func _place_prop(map,kind,x,z):
	var node = _model(map.street,kind)
	node.position = Vector3(x,0.124,z)
	var bounds = node.transform*node.get_aabb()
	var rect = Rect2(bounds.position.x,bounds.position.z,bounds.size.x,bounds.size.z).grow(0.26)
	map.obstacles.append(rect)
	shade(node,Vector3.UP*0.024,rect.size.x*0.86,rect.size.y*0.81)
	match kind:
		"TicketBooth":
			_letter(node,Vector3(0,2.833,1.055),"TICKETS",0.419,"fff6ce")
			booths.append({booth=true,node=node,rect=rect,bounds=bounds,hp=3,max_hp=3,wobble=0.})
			map.wire_lamp(node,light(node,Vector3(0,2.54,1.36),"ff9845",2.5,3.8))
		"ClockHall":
			_letter(node,Vector3(0,3.31,2.49),"CENTRAL STATION",0.594,"ffdd95")
			map.wire_lamp(node,light(node,Vector3(0,4.36,3.11),"ffc55f",4.4,7.6))
		"WaitingRoom":
			map.wire_lamp(node,light(node,Vector3(3.21,2.4,2.27),"ff9749",3.3,5.6))
		"VendingMachine":
			_letter(node,Vector3(0,2.151,0.466),"F I Z Z",0.234,"732747")
			map.wire_lamp(node,light(node,Vector3(0,1.74,0.81),"ffc356",2.7,3.9))
		"DepartureBoard":
			var rows = "DEPARTURES\n23:41   WILLOW PARK    01\n23:53   MOTOR ROW      04\n00:03   DOWNTOWN       02\n00:14   HOLLOW HILL     03"
			var label = _letter(node,Vector3(0,2.658,0.22),rows,0.254,"ffc553")
			var glow = light(node,Vector3(0,2.35,0.73),"ffaa32",2.1,4.8)
			signs.append(label)
			lights.append(glow)
			boards.append({label=label,glow=glow})
	_watch(node,bounds)
	# Unlike the fairground's group roots the GLB root is itself geometry.
	foreground.back().parts.append(node)

func build(map):
	_place_prop(map,"ClockHall",0,-20.3)
	_place_prop(map,"DepartureBoard",-2.54,-5.37)
	_place_prop(map,"Luggage",3.91,-5.32)
	_place_prop(map,"DepartureBoard",0,-36.8)
	for s in [-1,1]:
		_place_prop(map,"TicketBooth",s*3.7,-13.68)
		_place_prop(map,"TicketBooth",s*30,-42)
		_place_prop(map,"WaitingRoom",s*36,-36.22)
		_place_prop(map,"WaitingRoom",s*40,-20)
		_place_prop(map,"DepartureBoard",s*27,-14.53)
		_place_prop(map,"VendingMachine",s*8.46,-20.86)
		_place_prop(map,"VendingMachine",s*42,-42)
		_place_prop(map,"VendingMachine",s*46,-13.69)
		_place_prop(map,"Luggage",s*32.1,-13.8)
		_place_prop(map,"Luggage",s*24,-37.4)
		_place_prop(map,"Luggage",s*39.7,-42.25)
		_place_prop(map,"Luggage",s*3.8,-41.6)
		for x in [9.47,25.9,47.51]:
			for z in [-22.47,-33.5]:
				map._lamp(Vector2(s*x,z),"ffba6b")
				map._block(Vector2(s*x,z),Vector2.ONE*0.39)
		# Repeat the station sheds along the perimeter beyond the ring road.
		for z in [-22.35,-33.65]:
			var shed = _model(map.street,"WaitingRoom")
			shed.position = Vector3(s*65,0,z)
			shed.rotation.y = -s*PI/2
		for i in range(1,5):
			for z in [-66,10]:
				var shed = _model(map.street,"WaitingRoom")
				shed.position = Vector3(s*i*11.55,0,z)
	step(0.,0.)

func step(time,dt,flicker := true):
	for booth in booths:
		if booth.wobble>0:
			booth.wobble = maxf(0,booth.wobble-dt)
			booth.node.rotation.x = sin(booth.wobble*46)*booth.wobble*0.22
	if not powered:
		return
	for i in boards.size():
		var phase = time+i*1.14 if flicker else 0.0
		var dip = fposmod(phase,4.7)
		var energy = 0.18 if dip>4.38 and dip<4.53 else 1.53+0.21*sin(phase*12)
		var label = boards[i].label
		label.modulate = Color(energy,energy*0.69,energy*0.21,label.modulate.a)
		boards[i].glow.light_energy = energy*1.36
