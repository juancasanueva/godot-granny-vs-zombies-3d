extends RefCounted

const Props = preload("res://props.gd")
const Fade = preload("res://foreground_fade.gd")
const Traffic = preload("res://traffic.gd")
const FireBarrel = preload("res://fire_barrel.gd")
const CURB := -0.006
const ASPHALT := -0.04

var gates := []
var barrels := []
var wrecks := []
var signals := []
var lenses := []
var fire := ShaderMaterial.new()

func layout(town):
	for x in [-13,13]:
		for z in [-13,-39]:
			var junction := Vector2(x,z)
			_add(town,"SignalPole",junction-Vector2.ONE*4,Vector2.ONE*0.52)
			_add(town,"SignalPole",junction+Vector2.ONE*4,Vector2.ONE*0.52,PI/2)

	# Span the centreline of each avenue, leaving the two kerbs, crossings
	# and the seeded patrol starts 10 m from each block centre clear.
	for p in [Vector2(12.9,-5.5),Vector2(-13,-21),Vector2(13,-31.6),
			Vector2(-13,-46),Vector2(13,-47),Vector2(-13,-72.6),
			Vector2(13,-83),Vector2(-13,-83)]:
		_closure(town,p,0.0)
	for p in [Vector2(12.5,-13),Vector2(-13,-39)]:
		_closure(town,p,PI/2)
	for p in [Vector2(8.7,-6.2),Vector2(-17.2,5.6),Vector2(-29,-43.2),
			Vector2(8.7,-55),Vector2(34.7,-23.5)]:
		_add(town,"FireBarrel",p,Vector2.ONE*0.96)

	# Wrecks face along the avenues. Leave one lane clear around each crash.
	_add(town,"BurntCar",Vector2(-11.8,-5.4),Vector2(4.54,2.3),-PI/2)
	_add(town,"BurntPickup",Vector2(14.2,4.8),Vector2(4.64,2.3),PI/2)
	_add(town,"BurntVan",Vector2(-14.2,-32),Vector2(4.54,2.3),-PI/2)
	_add(town,"BurntCar",Vector2(14.2,-54.7),Vector2(4.54,2.3),PI/2)

	for p in [Vector2(-8.7,-5.5),Vector2(17.3,-29),Vector2(-34.7,-23),Vector2(8.7,-49)]:
		_add(town,"StopSign",p,Vector2.ONE*0.42,0.42)
	for p in [Vector2(8.7,5.7),Vector2(-17.3,-30),Vector2(17.3,-56),Vector2(-34.7,-49)]:
		_add(town,"BendSign",p,Vector2.ONE*0.42,0.52)
	for p in [Vector2(-4.5,8.7),Vector2(-28,-17.3),Vector2(23,-17.3),Vector2(23.5,-60.7)]:
		_add(town,"NoParking",p,Vector2.ONE*0.42,0.26)

func _closure(town, p: Vector2, yaw: float):
	_add(town,"Barrier",p,Vector2(2.7,1.08),yaw)
	var gate = town.props.back()
	gate.slot = town.solids.size()-1
	gate.axis = Vector2.RIGHT if yaw==0 else Vector2.DOWN
	gate.home = gate.rect
	town.roadblocks[p] = gate
	# Set cones back from the gate so it can slide across the lane.
	for offset in [Vector2(-2.01,-1.45),Vector2(2.01,1.35),Vector2(-1.85,2.28)]:
		_add(town,"Cone",p+offset.rotated(-yaw),Vector2.ONE*0.7)

func _add(town, model: String, p: Vector2, size: Vector2, yaw := 0.0):
	if absf(yaw) == PI/2:
		size = Vector2(size.y,size.x)
	town._prop("Road"+model,p,size,"",model!="Cone")
	town.props.back().yaw = yaw

func build(view, town):
	var traffic = Traffic.new()
	var kit = Traffic.KIT.instantiate()
	for piece in kit.find_children("*","MeshInstance3D",true,false):
		if piece.name in ["Support","Stripe","Beacon","Placard"]:
			view.models[piece.name] = piece.mesh
			piece.mesh.surface_get_material(0).vertex_color_use_as_albedo = true
	kit.free()
	fire.shader = FireBarrel.FIRE
	for color in Props.COLORS:
		var paint = view.material("+"+color).duplicate()
		paint.emission_energy_multiplier = 4.2
		lenses.append(paint)
	for prop in town.props:
		if not prop.kind.begins_with("Road"):
			continue
		var p = prop.rect.get_center()
		view.street = view._districts[town.zone(p)]
		var model = prop.kind.trim_prefix("Road")
		match model:
			"Barrier":
				_roadblock(traffic,view,p,prop)
			"Cone":
				var play = view.playground.play
				play._movable(view,p,false)
				play.cones.back().model.name = "Cone"
			"FireBarrel":
				var drum = FireBarrel.new(view,view._at(p,CURB))
				view.street.add_child(drum,true)
				barrels.append(drum)
			"BurntCar","BurntVan","BurntPickup":
				_wreck(view,p,model,prop)
			_:
				var piece = view._place(model,p.x,p.y,CURB,prop.yaw)
				view.shade(piece,Vector3.UP*0.018,0.65,0.52)
				if model == "SignalPole":
					_signal(traffic,view,piece,prop)
				else:
					view._cut(piece,prop.rect,2.8,true)
					if model == "StopSign":
						var label = view._sign(piece,Vector3(0,2.16,0.197),"STOP","ffffff",0.007)
						label.outline_size = 0
						view._cut(label,prop.rect,2.8,true)

func _roadblock(traffic, view, p: Vector2, prop):
	var gate = view.group(view.street,view._at(p,ASPHALT))
	gate.name = "Roadblock"
	gate.rotation.y = prop.yaw
	for side in [-1,1]:
		traffic._part(view,gate,"Support",Vector3(side*1.24,0,0))
		traffic._part(view,gate,"Beacon",Vector3(side*0.88,1.49,0))
		var signboard = traffic._part(view,gate,"Placard",Vector3(0,0.952,side*0.124))
		signboard.rotation.y = PI if side < 0 else 0
	for h in [0.57,1.22]:
		traffic._part(view,gate,"Stripe",Vector3(0,h,0))
	view.shade(gate,Vector3.UP*0.018,1.97,0.78)
	gates.append({prop=prop,node=gate,blocked=false})

func position_gates(player: Vector2, sight: Vector2):
	for gate in gates:
		var rect: Rect2 = gate.prop.rect
		var p = rect.get_center()
		gate.node.position = Vector3(p.x,ASPHALT,p.y)
		# Fade only when the sign crosses the camera's view of Granny.
		# The generic building cutaway would flatten it on contact.
		var area = rect.grow(.18)
		var blocked = area.has_point(player+sight*.5) or area.has_point(player+sight*1.05)
		if blocked != gate.blocked:
			gate.blocked = blocked
			for mesh in gate.node.find_children("*","MeshInstance3D",true,false):
				Fade.apply(mesh,.72 if blocked else 0.)

func _signal(traffic, view, pole, prop):
	var lens = traffic._part(view,pole,"LitLens",Vector3(2.04,3.48,0.279))
	signals.append({pole=pole,lens=lens,phase=5.0 if prop.yaw else 0.0,current=-1})
	# The projecting arm can block the camera, but only its post blocks feet.
	var reach = prop.rect.expand(prop.rect.get_center()+Vector2(2.4,0).rotated(-prop.yaw))
	view._cut(pole,reach,4.0,true)

func _wreck(view, p: Vector2, model: String, prop):
	var car = view._place(model,p.x,p.y,ASPHALT,prop.yaw)
	view._cut(car,prop.rect,car.get_aabb().size.y,true)
	view.shade(car,Vector3.UP*0.018,3.54,1.81)
	# The van's exposed coals sit in the cargo bay, not under the hood.
	var coals := Vector3(-0.59,0.92,0) if model == "BurntVan" else Vector3(1.63,1.0,0)
	var glow = view.light(car,coals+Vector3.UP*0.5,"ff702b",4.0,4.4)
	var flames := []
	for side in [-1,1]:
		var sheet := QuadMesh.new()
		sheet.size = Vector2(2.2,2.85) * (1.45 if side > 0 else 0.94)
		var flame := MeshInstance3D.new()
		flame.name = "Flame"
		flame.mesh = sheet
		flame.material_override = fire
		flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flame.position = coals + Vector3(side*0.09,sheet.size.y*0.25,side*0.25)
		car.add_child(flame,true)
		flames.append(flame)
	wrecks.append({car=car,flames=flames,glow=glow,phase=p.x+p.y})

func headlights(view, base, piece, model: String):
	# Responders already have emissive glass. The neighborhood kit uses
	# painted discs, so overlay the two lenses at their scaled mount points.
	var h := 0.87
	if model in ["Van","Coupe"]:
		h = 0.679 if model == "Van" else 0.815
		var x := 1.92 if model == "Van" else 2.085
		for side in [-1,1]:
			view.ball(piece,Vector3(x,h,side*0.537),Vector3(0.065,0.23,0.23),"+fff4bb")
	var beam := SpotLight3D.new()
	beam.name = "Headlights"
	beam.position = Vector3(piece.get_aabb().end.x*piece.scale.x,h,0)
	beam.rotation = Vector3(-0.22,-PI/2,0)
	beam.light_color = Color("ffe6ac")
	beam.light_energy = 3.8
	beam.spot_range = 6.0
	beam.spot_angle = 33.0
	base.add_child(beam)

func sync(s):
	for drum in barrels:
		drum.animate(s.time)
	for wreck in wrecks:
		var t: float = s.time + wreck.phase
		wreck.glow.light_energy = 4.2+0.6*sin(t*9.1)+0.4*sin(t*17.4)
		for i in wreck.flames.size():
			wreck.flames[i].visible = wreck.car.transparency == 0
			wreck.flames[i].set_instance_shader_parameter("burn_time",t+i*0.47)
	for head in signals:
		head.lens.visible = not s.outage and head.pole.transparency == 0
		var phase := fposmod(s.time+head.phase,10.0)
		var color := 0 if phase < 5.0 else (2 if phase < 8.75 else 1)
		if head.current != color:
			head.current = color
			head.lens.position.y = 3.48-0.43*color
			head.lens.material_override = lenses[color]
