extends "res://shapes.gd"

const RED = "de2648"
const TEAL = "159a9c"
const GOLD = "ed9832"
const IVORY = "ffe6b2"
const IRON = "28243e"
const AMBER = "+ffad36"
const PINK = "+ff275e"
const MINT = "+23ffda"

var rotor: Node3D
var gondolas := []
var lights := []
var signs := []
var circuits := []

func material(tint: String):
	var paint = super.material(tint)
	if tint.begins_with("+") and not circuits.has(paint):
		circuits.append(paint)
	return paint

func _glow(parent,at,tint,reach := 6.5):
	lights.append(light(parent,at,tint.trim_prefix("+"),4.7,reach))

# Batch the hundreds of incandescent lamps on strings, signs and moving rims.
func _bulbs(parent,points,tint,size := 0.13):
	if not meshes.has("bulb"):
		var globe := SphereMesh.new()
		globe.radial_segments = 8
		globe.rings = 4
		meshes.bulb = globe
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = meshes.bulb
	batch.instance_count = points.size()
	for i in points.size():
		batch.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*size),points[i]))
	var bulbs := MultiMeshInstance3D.new()
	bulbs.multimesh = batch
	bulbs.material_override = material(tint)
	bulbs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(bulbs)

func _panel(parent,pos,text,width,tint := AMBER):
	var frame = group(parent,pos)
	var height = clampf(width/6.3,0.64,1.58)
	box(frame,Vector3.ZERO,Vector3(width,height,0.17),GOLD)
	box(frame,Vector3.BACK*0.06,Vector3(width-0.1,height-0.1,0.11),IRON)
	var title := Label3D.new()
	title.text = text
	title.font_size = 100
	title.pixel_size = minf(height*0.009,width/(text.length()*78.))
	title.outline_size = 6
	title.outline_modulate = Color("7e113a")
	title.modulate = Color(tint.trim_prefix("+"))*3.1
	title.modulate.a = 1.
	title.position.z = 0.14
	frame.add_child(title)
	signs.append(title)
	var dots = []
	var count = ceili(width/0.32)
	for s in [-1,1]:
		for i in count:
			dots.append(Vector3((i+0.5-count/2.)*width/count,s*(height/2-0.05),0.14))
	_bulbs(frame,dots,tint,0.095)

func marquee(parent,pos,text,width):
	for s in [-1,1]:
		box(parent,pos+Vector3(s*(width*0.5-0.18),-pos.y/2,0),Vector3(0.17,pos.y,0.17),TEAL)
	_panel(parent,pos,text,width,PINK)
	_glow(parent,pos+Vector3(0,-1.,0.8),PINK,9.)

func wheel(root):
	root.rotation.y = 0.31
	var hub = Vector3.UP*6.57
	var radius = 4.65
	box(root,Vector3.UP*0.23,Vector3(9.9,0.46,2.1),TEAL)
	for s in [-1,1]:
		box(root,Vector3(0,0.41,s*1.08),Vector3(9.95,0.11,0.11),AMBER)
		for foot in [-1,1]:
			var brace = Vector3(3.88*foot,0,0)-hub
			var beam = box(root,hub+brace*0.5+Vector3.BACK*s*0.85,Vector3(0.36,brace.length(),0.35),RED)
			beam.rotation.z = atan2(brace.x,-brace.y)
			box(beam,Vector3.BACK*s*0.58,Vector3(0.29,1,0.2),GOLD)
	_glow(root,Vector3(-3.5,2.3,1.7),PINK)
	_glow(root,Vector3(3.5,2.3,1.7),MINT)
	_panel(root,Vector3(0,0.96,1.22),"MOON WHEEL",5.5)
	rotor = group(root,hub)
	rotor.name = "Rotor"
	for s in [-1,1]:
		hoop(rotor,Vector3.BACK*s*0.51,radius,0.115,TEAL).rotation.x = PI/2
		hoop(rotor,Vector3.BACK*s*0.51,radius-0.49,0.06,RED).rotation.x = PI/2
	var lamps = []
	for i in 12:
		var angle = TAU*i/12
		var point = Vector3.RIGHT.rotated(Vector3.BACK,angle)*radius
		for s in [-1,1]:
			var spoke = box(rotor,point*0.5+Vector3.BACK*0.51*s,Vector3(radius,0.12,0.11),GOLD)
			spoke.rotation.z = angle
		for j in 6:
			lamps.append(point.rotated(Vector3.BACK,j*TAU/72)+Vector3.BACK*0.64)
			lamps.append(point*(0.25+j*0.118)+Vector3.BACK*0.62)
		var pin = group(rotor,point)
		pin.name = "Gondola"+str(i)
		gondolas.append(pin)
		var paint = [RED,TEAL,GOLD][i%3]
		tube(pin,Vector3.DOWN*0.13,0.82,0.18,0.32,paint,8)
		for s in [-1,1]:
			box(pin,Vector3(0.53*s,-0.6,0),Vector3(0.065,0.76,0.07),IVORY)
		tube(pin,Vector3.DOWN*1.08,0.54,0.76,0.53,paint,8)
		tube(pin,Vector3.DOWN*0.83,0.78,0.78,0.09,IVORY,8)
		tube(pin,Vector3.DOWN*0.77,0.61,0.61,0.05,IRON,8)
		ball(pin,Vector3(0,-1.03,0.68),Vector3.ONE*0.19,AMBER)
	_bulbs(rotor,lamps,AMBER,0.175)
	tube(root,hub,0.96,0.96,2.39,RED).rotation.x = PI/2
	hoop(root,hub+Vector3.BACK*1.21,0.91,0.072,AMBER).rotation.x = PI/2
	for i in 8:
		var ray = box(rotor,Vector3.BACK*1.25,Vector3(0.14,1.44,0.1),AMBER)
		ray.rotation.z = i*PI/8
	ball(root,hub+Vector3.BACK*1.31,Vector3(0.91,0.91,0.26),PINK)
	_glow(root,hub+Vector3.BACK*2.5,AMBER,7.6)

func haunted_house(root):
	var violet = "623b77"
	box(root,Vector3.UP*2.5,Vector3(8.7,5,5.3),violet)
	box(root,Vector3.UP*4.86,Vector3(9.2,0.31,5.7),IRON)
	for i in range(-1,2):
		var tower = group(root,Vector3(3.35*i,0,1.41))
		var roof = 5.95 if i else 6.9
		tube(tower,Vector3.UP*roof/2,1.53,1.42,roof,violet,8)
		tube(tower,Vector3.UP*roof,1.77,1.77,0.25,TEAL,8)
		tube(tower,Vector3.UP*(roof+1.35),1.96,0.05,2.7,IRON,8)
		ball(tower,Vector3.UP*(roof+2.7),Vector3.ONE*0.25,MINT)
		for y in [1.73,4.23]:
			var p = Vector3(0,y,1.5)
			if not i and y<2:
				box(tower,p,Vector3(1.97,3.54,0.31),IRON)
				for s in [-1,1]:
					box(tower,p+Vector3(0,0.14*s,0.18),Vector3(2.42,0.25,0.1),"ae633d").rotation.z = 0.39*s
				continue
			box(tower,p,Vector3(1.23,1.65,0.25),IRON)
			box(tower,p+Vector3.BACK*0.16,Vector3(0.98,1.41,0.09),MINT)
			for size in [Vector3(0.12,1.51,0.1),Vector3(1.,0.1,0.11)]:
				box(tower,p+Vector3.BACK*0.23,size,IRON)
	_panel(root,Vector3(0,3.58,3.22),"GRIM MANOR",6.3,MINT)
	# A glowing, hollow-eyed ghost over the entrance.
	var ghost = group(root,Vector3(0,5.55,3.11))
	ball(ghost,Vector3.ZERO,Vector3(1.61,1.74,0.41),MINT)
	for x in [-1,0,1]:
		tube(ghost,Vector3(x*0.48,-0.74,0),0.05,0.46,0.82,MINT,8)
		ball(ghost,Vector3(x*0.265,0.1 if x else -0.37,0.21),Vector3(0.27,0.46,0.1),IRON)
	for s in [-1,1]:
		_glow(root,Vector3(s*3,2.47,3.95),MINT)
		for i in 3:
			var candle = Vector3(s*(1.15+0.22*i),0.21,3.12)
			tube(root,candle,0.088,0.088,0.42,IVORY,8)
			ball(root,candle+Vector3.UP*0.29,Vector3(0.11,0.23,0.11),AMBER)
	_glow(root,Vector3(0,6.6,4.11),"+c250ff",9.)

func ticket_booth(root):
	box(root,Vector3.UP*1.32,Vector3(2.45,2.64,2),RED)
	for i in range(-2,3):
		box(root,Vector3(i*0.48,0.52,1.01),Vector3(0.23,1.04,0.04),IVORY)
		box(root,Vector3(1.23,0.52,i*0.39),Vector3(0.04,1.04,0.19),IVORY)
	box(root,Vector3(1.23,1.74,0),Vector3(0.04,1.2,1.46),IRON)
	for s in [-1,1]:
		box(root,Vector3(1.28,1.79,0),Vector3(0.08,0.18,1.77),"aa5934").rotation.x = 0.41*s
	box(root,Vector3.UP*2.53,Vector3(2.78,0.15,2.68),GOLD)
	box(root,Vector3(0,1.74,1),Vector3(2.16,1.45,0.1),IRON)
	for i in range(-3,4):
		box(root,Vector3(i*0.29,1.77,1.06),Vector3(0.038,1.36,0.06),GOLD)
	box(root,Vector3(0,1.06,1.1),Vector3(2.73,0.12,0.54),GOLD)
	tube(root,Vector3.UP*3.15,1.97,0.08,1.17,TEAL,4).rotation.y = PI/4
	ball(root,Vector3.UP*3.8,Vector3.ONE*0.27,AMBER)
	_panel(root,Vector3(0,2.68,1.26),"TICKETS",3.1)
	_glow(root,Vector3(0,2.1,1.88),AMBER,4.7)

func food_truck(root,variant):
	var paint = TEAL if variant else RED
	box(root,Vector3(-0.74,1.65,0),Vector3(4.86,2.49,2.41),paint)
	box(root,Vector3(2.44,1.16,0),Vector3(1.56,1.34,2.35),paint)
	box(root,Vector3(2.3,2.15,0),Vector3(1.23,0.89,2.19),IRON)
	box(root,Vector3(2.3,2.68,0),Vector3(1.45,0.17,2.41),IVORY)
	box(root,Vector3(3.24,1.16,0),Vector3(0.08,0.46,1.13),IRON)
	box(root,Vector3(3.24,0.61,0),Vector3(0.19,0.17,2.38),"aea5af")
	for i in range(-2,3):
		box(root,Vector3(3.29,1.16,i*0.22),Vector3(0.03,0.39,0.055),"aea5af")
	for side in [-1,1]:
		box(root,Vector3(2.88,2.16,side*1.1),Vector3(0.1,0.93,0.1),paint)
		box(root,Vector3(1.97,1.64,side*1.19),Vector3(0.25,0.06,0.08),IVORY)
		for x in [-2.04,2.29]:
			var at = Vector3(x,0.54,side*1.11)
			tube(root,at,0.56,0.56,0.48,IRON).rotation.x = PI/2
			tube(root,at+Vector3.BACK*side*0.25,0.39,0.39,0.03,"a6a2b3").rotation.x = PI/2
			tube(root,at+Vector3.BACK*side*0.26,0.25,0.25,0.1,GOLD).rotation.x = PI/2
		box(root,Vector3(3.24,1.2,0.89*side),Vector3(0.08,0.3,0.41),AMBER)
	box(root,Vector3(-0.74,1.89,1.22),Vector3(4.,1.24,0.11),IRON)
	box(root,Vector3(-0.74,1.31,1.45),Vector3(4.35,0.11,0.67),IVORY)
	for i in 3:
		var cup = Vector3(0.12+i*0.26,1.54,1.43)
		tube(root,cup,0.095,0.122,0.35,RED,8)
		tube(root,cup+Vector3.UP*0.18,0.13,0.13,0.044,IVORY,8)
	for i in 11:
		var strip = box(root,Vector3(-2.74+i*0.4,2.56,1.6),Vector3(0.4,0.14,0.88),IVORY if i%2 else RED)
		strip.rotation.x = 0.26
	_panel(root,Vector3(-0.74,3.13,1.24),"POPCORN" if variant else "HOT DOGS",4.56)
	_glow(root,Vector3(-0.74,2.3,2.),PINK if variant else AMBER)

func bumper_car(root,variant):
	root.rotation.y = [0.83,-0.33,2.1,-1.47][variant]
	var paint = [RED,TEAL,"d53d9c",GOLD][variant]
	var skirt = tube(root,Vector3.UP*0.26,1.24,1.24,0.32,IRON,16)
	skirt.scale.x *= 0.73
	var body = tube(root,Vector3.UP*0.6,1.08,0.94,0.45,paint,16)
	body.scale.x *= 0.71
	hoop(root,Vector3.UP*0.37,1.23,0.04,"c8a9a2").scale.x = 0.73
	box(root,Vector3(0,0.83,-0.24),Vector3(0.92,0.17,0.94),IRON)
	box(root,Vector3(0,1.09,-0.61),Vector3(1.,0.67,0.16),IRON).rotation.z = 0.14
	hoop(root,Vector3(0,1.04,0.32),0.25,0.04,IRON).rotation.x = 0.87
	for s in [-1,1]:
		ball(root,Vector3(0.31*s,0.59,0.88),Vector3(0.24,0.22,0.15),IVORY)
		box(root,Vector3(s*0.72,0.62,0),Vector3(0.025,0.1,0.57),IVORY).rotation.x = 0.27
	var pole = group(root,Vector3(0.42,0.72,-0.62))
	pole.rotation.z = [0.29,-0.76,-0.1,0.12][variant]
	tube(pole,Vector3.UP,0.038,0.038,2.,GOLD,6)
	ball(pole,Vector3.UP*2.,Vector3.ONE*0.18,PINK)

# One striped canvas mesh per tent: wall panels continue into the conical roof.
func canopy(parent,at,radius,height,paint):
	var tent = group(parent,at)
	for parity in 2:
		var canvas := SurfaceTool.new()
		canvas.begin(Mesh.PRIMITIVE_TRIANGLES)
		canvas.set_material(material(paint if parity else IVORY))
		for i in range(parity,16,2):
			var a = Vector3.RIGHT.rotated(Vector3.UP,i*TAU/16)*radius
			var b = Vector3.RIGHT.rotated(Vector3.UP,(i+1)*TAU/16)*radius
			var top = Vector3.UP*height
			var tip = top*1.98
			for p in [a,a+top,b,b,a+top,b+top,a+top,tip,b+top]:
				canvas.add_vertex(p)
		canvas.generate_normals()
		var stripe := MeshInstance3D.new()
		stripe.mesh = canvas.commit()
		tent.add_child(stripe)
	hoop(tent,Vector3.UP*height,radius,0.12,GOLD)
	var lamps = []
	for i in 48:
		lamps.append(Vector3.RIGHT.rotated(Vector3.UP,TAU*i/48)*(radius+0.12)+Vector3.UP*height)
	_bulbs(tent,lamps,AMBER,0.17)
	tube(tent,Vector3.UP*height*2.15,0.065,0.065,height*0.52,GOLD,8)
	box(tent,Vector3(0.61,height*2.32,0),Vector3(1.22,0.56,0.08),paint)
	_glow(tent,Vector3(0,height-0.8,radius+1.6),AMBER,7.)

func big_top(root,variant):
	canopy(root,Vector3.ZERO,4.14,3.54,TEAL if variant else RED)
	box(root,Vector3(0,1.33,4.08),Vector3(2.42,2.66,0.19),IRON)
	for s in [-1,1]:
		box(root,Vector3(s*1.06,1.32,4.22),Vector3(0.54,2.94,0.21),RED).rotation.z = 0.21*s
	_panel(root,Vector3(0,2.91,4.28),"ODDITIES" if variant else "BIG TOP",5.2)

func festoon(parent,at,yaw):
	var line = group(parent,at)
	line.rotation.y = yaw
	tube(line,Vector3(-4.5,1.74,0),0.11,0.11,3.48,TEAL,8)
	var dots = []
	for i in 12:
		var x = (i-5.5)*0.75
		var p = Vector3(x,2.86+0.029*x*x,0)
		dots.append(p+Vector3.UP*0.07)
		box(line,p,Vector3(0.79,0.046,0.045),IRON).rotation.z = 0.058*x
		var flag = tube(line,p-Vector3.UP*0.33,0.31,0.,0.66,[RED,GOLD,TEAL,IVORY][i%4],3)
		flag.rotation.z = PI
		flag.scale.z = 0.05
	_bulbs(line,dots,PINK if yaw else AMBER,0.17)
	return line
