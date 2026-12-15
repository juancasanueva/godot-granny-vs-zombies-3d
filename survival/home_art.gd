extends RefCounted

# A cutaway at night: moonlight at the windows, warm pools around the desk.
const WOOD = "693d35"
const TRIM = "ca8651"
const IVORY = "ffd99d"
const BRASS = "+ffbf56"
var a
var lamp
var models := {}

func furnish(root,art):
	a = art
	for source in [preload("res://models/block/ravenwood_granny.glb"),
			preload("res://models/block/ravenwood_foyer.glb")]:
		var kit = source.instantiate()
		for part in kit.find_children("*","MeshInstance3D",true,false):
			models[part.name] = part.mesh
			part.mesh.surface_get_material(0).vertex_color_use_as_albedo = true
		kit.free()
	_piece(root,"FoyerFloor")
	_piece(root,"FoyerBack",Vector3(0,0,-5))
	for side in [-1,1]:
		var wall = a.group(root,Vector3(side*3.5,0,0))
		wall.rotation.y = -side*PI/2
		_piece(wall,"FoyerSide",Vector3(0,0,-5))
		_window(wall,0)
		_door(root,3.28*side,side>0)
		_piece(root,"FoyerPlanter",Vector3(side*4.77,0,-4.2))
	_window(root,0)
	_piece(root,"GrannyClock",Vector3(-5.04,1.52,-5))
	_piece(root,"GrannyLandscape",Vector3(6.43,.68,-5),Vector3.ONE*1.24)
	_piece(root,"FoyerRug",Vector3(0,0,1.18))
	_piece(root,"GrannyBed",Vector3(-6.61,0,3.29),Vector3(1.59,1.38,1.35))
	_piece(root,"FoyerArmchair",Vector3(6.62,0,3.1)).rotation.y = -.81
	_tv(root)
	_wardrobe(root)
	var desk = _piece(root,"FoyerJournal",Vector3(6.23,0,-3.18))
	desk.rotation.y = -.25
	lamp = a.light(desk,Vector3(.95,1.86,.48),"ffbb65",2.4,4.4)
	a.light(root,Vector3(0,4,0),"ffdaaa",2.4,11)
	a.light(root,Vector3(-5,3,-2),"ffd492",2.0,6)
	a.light(root,Vector3(2,2,-3),"a7daff",1.3,5)

func _piece(parent,id,at := Vector3.ZERO,size := Vector3.ONE):
	var piece := MeshInstance3D.new()
	piece.name = id
	piece.mesh = models[id]
	piece.position = at
	piece.scale = size
	parent.add_child(piece)
	return piece

func _window(parent,x):
	var base = a.group(parent,Vector3(x,2.68,-4.72))
	a.box(base,Vector3.ZERO,Vector3(2.36,2.26,.18),IVORY)
	a.box(base,Vector3(0,0,.1),Vector3(2.09,2,.07),"+142452")
	a.ball(base,Vector3(.46,.51,.16),Vector3(.52,.52,.025),"+fff7c0")
	for i in 8:
		var h = .32+.17*((i*3)%4)
		a.box(base,Vector3(-.91+.26*i,h/2-.99,.16),Vector3(.265,h,.05),"101932")
		a.box(base,Vector3(-.91+.26*i,h-.99-.14,.2),Vector3(.07,.09,.04),"+ffca60")
	_piece(base,"FoyerDrapes")
	a.box(base,Vector3(0,0,.22),Vector3(.085,2.06,.08),IVORY)
	a.box(base,Vector3(0,0,.22),Vector3(2.16,.09,.08),IVORY)
	a.box(base,Vector3(0,-1.1,.12),Vector3(2.7,.13,.65),IVORY)

func _door(parent,x,hard):
	var door = a.group(parent,Vector3(x,0,-4.54))
	var color = "96323a" if hard else "238875"
	var glow = "+ff5636" if hard else "+4bffad"
	a.box(door,Vector3(0,1.63,0),Vector3(2.45,3.26,.28),WOOD)
	a.box(door,Vector3(0,1.56,.16),Vector3(2.08,3.12,.12),color)
	for side in [-1,1]:
		a.box(door,Vector3(1.13*side,1.63,.19),Vector3(.17,3.26,.17),TRIM)
		for y in [.77,2.24]:
			a.box(door,Vector3(.47*side,y,.24),Vector3(.8,1.16,.055),"592c39" if hard else "19535b")
			a.box(door,Vector3(.47*side,y,.28),Vector3(.69,1.04,.05),color)
		if hard:
			a.box(door,Vector3(0,2.18,.36),Vector3(1.52,.19,.09),"e4a247").rotation.z = .66*side
	a.box(door,Vector3(0,3.24,.15),Vector3(2.56,.16,.22),IVORY)
	a.ball(door,Vector3(.84,1.43,.41),Vector3.ONE*.2,BRASS)
	a.box(door,Vector3(0,.035,.24),Vector3(2,.05,.22),glow)
	a.box(door,Vector3(0,3.65,.14),Vector3(.87,.21,.23),glow)
	a.light(door,Vector3(0,2.84,.85),"ff6549" if hard else "5effc3",1.6,3.3)

func _wardrobe(parent):
	var base = a.group(parent,Vector3(-6.36,0,-3.35))
	base.rotation.y = .29
	_piece(base,"GrannyWardrobe",Vector3.ZERO,Vector3(1.79,1.43,1.39))
	# Keep the hanger symbol on the louvred doors.
	for side in [-1,1]:
		a.box(base,Vector3(side*.4,2.1,.742),Vector3(.96,.075,.09),IVORY).rotation.z = -.5*side
	a.box(base,Vector3(0,1.88,.742),Vector3(1.64,.077,.07),IVORY)
	a.hoop(base,Vector3(0,2.44,.742),.12,.04,IVORY).rotation.x = PI/2

func _tv(parent):
	var base = a.group(parent,Vector3(0,0,-3.43))
	_piece(base,"GrannyTelevision",Vector3.ZERO,Vector3(1.31,1.22,1.48))
	for i in 6:
		a.box(base,Vector3(-.196,1.21+i*.118,.582),Vector3(1.27,.016,.018),"+91dafe")
	a.light(base,Vector3(0,1.3,1.06),"91dfff",1.2,3)
