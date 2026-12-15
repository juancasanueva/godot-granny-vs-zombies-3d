extends "res://block.gd"

const INK := "29304b"
const BRASS := "d5944f"
const CREAM := "ffe3b1"
const CYAN := "+64edf1"
const AMBER := "+ffb653"
const SEAGLASS := "+54ef99"

var _districts := {}
var _roofs := {}
var _doorways := {}
var _lamps := {}
var _streetlights := {}
var _room_contents := {}
var _supplies := {}
var _stories := {}
var _cutaways := []
var _powered := true
var _signal: OmniLight3D
var _fader := Fade.new()

func populate(town, parent: Node3D, art):
	materials = art.materials
	meshes = art.meshes
	var world = group(parent)
	world.name = "Ravenwood"
	street = world
	_load_models()
	preload("res://downtown.gd").new().load_models(self)
	_paving(town)
	for district in town.zones:
		street = group(world)
		street.name = district
		_districts[district] = street
		_block(district, town.zones[district])
	_waterfront(town)
	for id in town.buildings:
		var plan = town.buildings[id]
		street = _districts[town.zone(plan.area.get_center())]
		_building(id, plan)
	street = _districts.Hospital
	_hospital(town)
	for id in town.initial_doors:
		var site = town.sites[id]
		street = _districts[town.zone(site.center)]
		_door(id, site)
	for prop in town.props:
		var p = prop.rect.get_center()
		street = _districts[town.zone(p)]
		_object(town, prop, p)
	street = world

func _at(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x,y,p.y)

func _sign(parent, p: Vector3, text: String, tint := "fff3cf", size := 0.013):
	var label := Label3D.new()
	label.position = p
	label.text = text.to_upper()
	label.font_size = 48
	label.pixel_size = size
	label.outline_size = 9
	label.outline_modulate = Color("19152f")
	label.modulate = Color(tint)
	parent.add_child(label)
	return label

func _paving(town):
	var center = _at(town.bounds.get_center(), -0.10)
	var road = box(street, center, Vector3(96,0.12,122), INK)
	road.material_override = paving_material()
	road.material_override.set_shader_parameter("parking",true)
	for side in [-1,1]:
		for i in 13:
			_place("Pickets", 39.25 * side, 12 - i * 8, -0.03, PI/2).scale.x = 2.6
			if i in [6,7,8,9]:
				_place("CityTower", 42*side, 11-i*8, -0.03, -side*PI/2).scale.y = 0.6+i%3*0.15
			else:
				_place("Fir", 42.0 * side, 11 - i * 8, -0.03, i).scale *= 1.6
		for i in 10:
			_place("Pickets", -36 + i * 8, -39 + 52.3 * side, -0.03).scale.x = 2.6
			_place("CottageOak" if i%2 else "CottageBlue", -36 + 8*i, -39+56*side, -0.03, PI if side>0 else 0.0)

func _block(district: String, p: Vector2):
	var base = group(street, _at(p))
	var urban = district in ["Downtown","Police station","Shopping mall","Industrial area","Hospital","Gas station"]
	box(base,Vector3(0,-0.05,0),Vector3(19,0.07,19),"706f84")
	box(base,Vector3(0,-0.02,0),Vector3(16,0.028,16),"474964" if urban else "305442")
	for side in [-1,1]:
		for i in range(-2,3):
			if side > 0 or p.y == -78:
				box(base,Vector3(i*3.4,-0.03,13*side),Vector3(1.7,0.015,0.10),"dea44c")
			if side > 0 or p.x == -26:
				box(base,Vector3(13*side,-0.03,i*3.4),Vector3(0.10,0.015,1.7),"dea44c")
		if not urban:
			_place("Grass", p.x+5*side, p.y-6, -0.015).scale *= 1.2
	_place("Grate",p.x+7,p.y+10,-0.05)
	for i in 6:
		box(base,Vector3(10.75+0.9*i,-0.029,8.35),Vector3(0.45,0.015,1.45),"dfd6bf")
	if district in ["Cemetery","Forest","Farmland","Industrial area"]:
		_sign(base,Vector3(0,0.025,7),district,"c5d6cd").rotation.x = -PI/2
	if district == "Farmland":
		for i in 5:
			box(base,Vector3(-6+3*i,0.012,5),Vector3(1.6,0.09,3.8),"875039")
			_place("Grass",p.x-6+3*i,p.y+5,0.05,PI/2).scale.y = 2
	if district == "Park":
		hoop(base,Vector3(0,0,-6),2.1,0.08,"b89c7e")

func _waterfront(town):
	for i in town.PUDDLES.size():
		var p: Vector2 = town.PUDDLES[i]
		var pool = group(_districts[town.zone(p)], _at(p,0.008))
		pool.name = "Puddle_%d" % i
		pool.scale = _at(town.PUDDLE_SIZE,1.0)
		tube(pool,Vector3.ZERO,1.0,1.0,0.016,"397391")
		hoop(pool,Vector3(0.32,0.011,0.18),0.32,0.013,"+77abc6")
		hoop(pool,Vector3(-0.49,0.011,-0.21),0.16,0.014,"86d1e6")
	for x in town.CROSSINGS:
		var p := Vector2(x,town.CANAL_Z)
		var deck = group(_districts[town.zone(p)], _at(p))
		deck.name = "Bridge_%d" % x
		_bridge(deck,town.CROSSINGS[x],town.CHANNEL,x)

func _bridge(base, width: float, depth: float, x: int):
	var timber := x < 0
	var paint := AMBER if timber else (CREAM if x == 0 else CYAN)
	box(base,Vector3(0,-0.04,0),Vector3(width,0.10,depth),"986040" if timber else "63798d")
	if x == 0:
		for i in [-1,0,1]:
			box(base,Vector3(0,0.018,i*0.9),Vector3(0.14,0.01,0.61),"edab39")
	else:
		for i in range(1,8):
			box(base,Vector3(0,0.018,depth*(i/8.0-0.5)),Vector3(width,0.01,0.042),INK)
	for side in [-1,1]:
		# Put the rails just inside the blocked channel, never across a landing.
		var rail = group(base,Vector3(side*(width/2+0.1),0,0))
		box(rail,Vector3.ZERO,Vector3(0.22,0.18,depth),INK)
		box(rail,Vector3(0,0.95,0),Vector3(0.16,0.12,depth),paint)
		for i in [-1,0,1]:
			box(rail,Vector3(0,0.46,i*(depth/2-0.11)),Vector3(0.17,0.94,0.17),INK)
			if i:
				box(rail,Vector3(0,1.1,i*(depth/2-0.11)),Vector3(0.23,0.23,0.23),AMBER)

func _channel(base, dims: Vector2):
	box(base,Vector3(0,-0.02,0),_at(dims,0.04),"13536d")
	for side in [-1,1]:
		var bank = group(base,Vector3(0,0,(dims.y/2-0.13)*side))
		box(bank,Vector3(0,0.32,0),Vector3(dims.x,0.64,0.26),"435368")
		box(bank,Vector3(0,0.69,0),Vector3(dims.x,0.1,0.26),"a0b2bd")
	for i in 8:
		var p := Vector3((i-3.5)*dims.x/9,0.008,0.64*sin(i*2.15))
		box(base,p,Vector3(0.49+i%3*0.22,0.012,0.062),"+568da6" if i%3 else "77c7cf")

func _sealed(base, dims: Vector2, p: Vector2):
	var tint = ["785663","635e77","805248"][posmod(int(p.y+p.x),3)]
	box(base,Vector3(0,1.35,0),_at(dims,2.7),tint)
	box(base,Vector3(0,2.78,0),_at(dims+Vector2.ONE*0.32,0.22),INK)
	box(base,Vector3(-1.32,3.08,-1.03),Vector3(0.55,0.81,0.65),tint)
	var front = group(base,Vector3(0,0,dims.y/2))
	box(front,Vector3(0,1,0),Vector3(1.05,2,0.09),INK)
	for side in [-1,1]:
		box(front,Vector3(side*1.28,1.44,0),Vector3(0.8,0.89,0.09),"2b3850")
		box(front,Vector3(0,1.18,0.06),Vector3(1.72,0.21,0.08),"bc8657").rotation.z = side*0.68

func _building(id: String, plan):
	var area: Rect2 = plan.area
	var base = group(street, _at(area.get_center()))
	base.name = id + "_building"
	var home = id == "home"
	box(base,Vector3(0,-0.03,0),Vector3(10,0.075,8),"995e49" if home else "666980")
	for i in range(-3,4):
		box(base,Vector3(0,0.008,i),Vector3(10,0.01,0.024),"653f3c" if home else INK)
	for side in [-1,1]:
		box(base,Vector3(0,0,6.6*side),Vector3(1.88,0.024,5.25),"8f8790")
	if home:
		for i in 3:
			box(base,Vector3(-1,0.013+i*0.004,1.35),Vector3(4.6-i*0.35,0.01,3-i*0.35),
				["873048",CREAM,"b44052"][i])
		for i in range(-2,3):
			box(base,Vector3(-1+i*0.66,0.031,1.35),Vector3(0.4,0.01,0.4),"e7a25b").rotation.y = PI/4
	var roof = group(base, Vector3(0,2.88,0))
	roof.name = "Roof"
	_roofs[id] = roof
	box(roof,Vector3.ZERO,Vector3(10.6,0.25,8.6),INK)
	if home:
		for side in [-1,1]:
			var slope = group(roof,Vector3(side*2.65,0.95,0))
			slope.rotation.z = -side*0.32
			box(slope,Vector3.ZERO,Vector3(5.65,0.25,8.8),"713c51")
			for i in range(-3,4):
				box(slope,Vector3(0.74*i,0.13,0),Vector3(0.065,0.10,8.8),"a64f50")
		box(roof,Vector3(3,1.38,-2),Vector3(0.85,2.1,1),"aa614c")
	else:
		box(roof,Vector3(0,0.34,4.14),Vector3(9.8,1,0.4),plan.tint)
		box(roof,Vector3(0,-0.16,4.39),Vector3(9.95,0.08,0.08),AMBER)
		_sign(roof,Vector3(0,0.32,4.38),plan.title)
		if id == "shop":
			for i in 16:
				box(roof,Vector3(-4.5+0.6*i,-0.42,4.64),Vector3(0.6,0.12,1.1),
					CREAM if i%2 else "cd4146").rotation.x = 0.32
		elif id == "school":
			box(base,Vector3(-3.1,1.96,-3.8),Vector3(2.94,1.46,0.12),"284c45")
			_sign(base,Vector3(-3.1,2.1,-3.69),"KEEP QUIET","ebffed",0.008)
		elif id == "downtown":
			for angle in [0,PI/2]:
				box(roof,Vector3(-3.5,1.54,4.1),Vector3(0.55,1.58,0.24),SEAGLASS).rotation.z = angle
	for side in [-1,1]:
		var porch = light(base,Vector3(-1.3,1.9,4.5*side),"ffa562",1.3,3.85)
		_streetlights[porch] = street.name

func _hospital(town):
	var base = group(street, Vector3(0,0,-76))
	box(base,Vector3(0,1.77,-5),Vector3(15,3.64,10),"545e71")
	box(base,Vector3(0,-0.01,3.5),Vector3(15,0.04,7),"66949e")
	for i in 18:
		var h = (i+1)*town.RISE/18.0
		var tread = Vector3(0,h/2,4.375-i*0.25)
		box(base,tread,Vector3(2.94,h,0.25),"506277")
		box(base,Vector3(0,h+0.005,tread.z+0.1),Vector3(2.88,0.016,0.045),AMBER if i%3==0 else CREAM)
	for side in [-1,1]:
		box(base,Vector3(side*4.5,2.34,0.18),Vector3(5.55,0.76,0.13),"263457")
		_sign(base,Vector3(side*4.5,2.34,0.27),"Ravenwood" if side<0 else "General","ebfbff",0.012)
		light(base,Vector3(side*4.1,2.65,3.3),"86cdff",2.5,6.5)
	var pad = group(street, _at(town.sites.board.p,town.RISE))
	hoop(pad,Vector3.ZERO,3.05,0.075,"ffd051")
	box(pad,Vector3(0,0.012,0),Vector3(2.6,0.03,0.54),CREAM)
	for side in [-1,1]:
		box(pad,Vector3(side*1.1,0.012,0),Vector3(0.48,0.03,3.7),CREAM)
	for i in 8:
		box(pad,Vector3(0,0.09,3.28).rotated(Vector3.UP,i*TAU/8),Vector3(0.22,0.18,0.22),CYAN)
	_sign(base,Vector3(0,0.04,5.6),"↑ Roof","abf8ff",0.009).rotation.x = -PI/2

func _door(id: String, site):
	var base = group(street, _at(site.center))
	var window = site.kind=="window"
	for side in [-1,1]:
		box(base,Vector3(0.97*side,1.32,0),Vector3(0.11,2.64,0.37),CREAM)
		box(base,Vector3(0.965*side,1.96,0),Vector3(0.13,0.40,0.40),CYAN if window else AMBER)
	var panel = group(base)
	panel.name = id + "_panel"
	box(panel,Vector3(0,1.21,0),Vector3(1.9,2.42,0.15),"467593" if window else "853f35")
	if window:
		for i in 3:
			box(panel,Vector3(0,0.28+i*0.94,0),Vector3(1.9,0.08,0.20),CREAM)
		box(panel,Vector3(0,1.21,0),Vector3(0.08,2.42,0.20),CREAM)
	else:
		box(panel,Vector3(0,1.68,0),Vector3(1.29,0.67,0.18),INK)
		box(panel,Vector3(0.69,1.10,0),Vector3(0.24,0.13,0.36),BRASS)
	var lock = box(panel,Vector3(0,1.06,0),Vector3(0.21,0.26,0.24),"+ff6359")
	var brace = box(panel,Vector3(0,1.21,0),Vector3(2.35,0.4,0.33),"d49557")
	brace.rotation.z = 0.47
	_doorways[id] = {panel=panel, lock=lock, brace=brace}
	_cut(base,site.rect,3.0)

func _object(town, prop, p: Vector2):
	var id: String = prop.id
	var rect: Rect2 = prop.rect
	var dims := rect.size
	var y: float = town.height(p)
	if prop.kind=="Wall":
		y = town.RISE if id=="deck" else 0.0
	var base = group(street, _at(p,y))
	if id != "" and prop.kind != "Wall":
		base.name = id
	var room = town.room(p)
	if room != "" and prop.kind != "Wall":
		if not _room_contents.has(room):
			_room_contents[room] = []
		_room_contents[room].append(base)
	match prop.kind:
		"Canal":
			_channel(base,dims)
		"Sealed":
			_sealed(base,dims,p)
			_cut(base,rect,3.5)
		"Dumpster":
			box(base,Vector3(0,0.69,0),_at(dims,1.14),"267061")
			box(base,Vector3(0,1.27,0),_at(dims,0.17),INK)
			for side in [-1,1]:
				box(base,Vector3(side*0.69,0.71,0.58),Vector3(0.16,0.85,0.08),"44907a")
				box(base,Vector3(side*0.51,1.39,0),Vector3(0.1,0.09,0.8),"465774")
			box(base,Vector3(0,0.85,0.58),Vector3(0.57,0.31,0.05),CREAM)
			_cut(base,rect,1.43)
		"Wall":
			var tint = town.buildings.get(id,{}).get("tint","547794")
			var h = 0.94 if id=="deck" else 2.8
			if id in ["foundation","stairwell"]:
				h = town.RISE
			box(base,Vector3(0,h/2,0),Vector3(dims.x,h,dims.y),tint)
			box(base,Vector3(0,h,0),Vector3(dims.x+0.06,0.12,dims.y+0.06),CREAM)
			box(base,Vector3(0,0.23,0),Vector3(dims.x+0.04,0.46,dims.y+0.04),INK)
			_cut(base,rect,h)
		"Fir","alarm","Barrier","Lantern","Digger","FuelSign":
			var model = prop.kind
			if model=="alarm":
				match id:
					"car_Police station": model = "PoliceCruiser"
					"car_Downtown": model = "Ambulance"
					_: model = "Van" if p.x<0 else "Coupe"
			var piece = _place(model,p.x,p.y)
			if prop.kind=="Lantern":
				var lamp = light(base,Vector3(0,3.6,0.5),"ffcb81",5,9)
				lamp.name = "Streetlight"
				_streetlights[lamp] = street.name
				wire_lamp(piece,lamp)
			elif prop.kind=="Barrier":
				piece.scale = Vector3(2.6,2.3,0.415)
			elif prop.kind=="alarm":
				piece.scale.x = dims.x / piece.get_aabb().size.x
			elif model=="Fir":
				piece.scale *= 0.85
			_cut(piece,rect,piece.get_aabb().size.y,true)
		"safe":
			box(base,Vector3(0,1.18,0),Vector3(3,2.36,3),"246153")
			box(base,Vector3(0,2.46,0),Vector3(3.43,0.25,3.54),INK)
			box(base,Vector3(0,1,1.52),Vector3(1.22,2,0.12),"9d6747")
			box(base,Vector3(0,2.26,1.74),Vector3(0.42,0.5,0.4),SEAGLASS)
			tube(base,Vector3(0,2.6,1.74),0.46,0.14,0.22,INK,4)
			light(base,Vector3(0,2.2,2.1),"61ff9a",3.9,6.4)
			_cut(base,rect,2.9)
		"Bed":
			for x in [-1,1]:
				for z in [-1,1]:
					box(base,Vector3(0.75*x,0.23,1.12*z),Vector3(0.18,0.46,0.18),"674139")
			box(base,Vector3(0,0.47,0),Vector3(1.75,0.14,2.5),"674139")
			box(base,Vector3(0,0.61,0),Vector3(1.69,0.25,2.4),CREAM)
			box(base,Vector3(0,0.74,0.41),Vector3(1.76,0.16,1.67),"ab5378")
			box(base,Vector3(0,0.78,-0.83),Vector3(1.32,0.29,0.52),"fcedd0")
		"container","hide","Shelf","Vent":
			if id=="bush":
				_place("Hedge",p.x,p.y,0,PI/2).scale.y = 1.6
				return
			var h = 2.36 if prop.kind=="hide" else 1.27
			var tint = "617590" if prop.kind=="Vent" else "784839"
			box(base,Vector3(0,h/2,0),Vector3(dims.x,h,dims.y),tint)
			for i in 3:
				box(base,Vector3(0,0.22+i*h*0.32,dims.y/2),Vector3(dims.x-0.1,h*0.24,0.08),INK if tint=="617590" else "af7043")
			if prop.kind=="container":
				_supplies[id] = box(base,Vector3(0,h,0),Vector3(dims.x,0.08,dims.y),AMBER)
			elif prop.kind=="Shelf":
				for i in 4:
					var color = ["578e79","b34953","d99852","6985a7"][i]
					box(base,Vector3(0.4*i-0.6,h+0.22,0),Vector3(0.29,0.45,0.41),color)
			_cut(base,rect,h)
		"light":
			box(base,Vector3(0,0.84,0),Vector3(0.09,1.68,0.09),BRASS)
			tube(base,Vector3(0,1.84,0),0.43,0.21,0.54,CREAM,8)
			_lamps[id] = light(base,Vector3(-0.74,2.18,-0.57),"ffb967",4.7,8)
		"story":
			# Leave the crate behind after pickup; it still blocks sight and movement.
			box(base,Vector3(0,0.17,0),Vector3(1.3,0.34,0.8),"87523d")
			var story = group(base,Vector3.UP*0.34)
			_story(story,id)
			_stories[id] = story
		"fountain":
			tube(base,Vector3(0,0.56,0),0.34,0.21,1.12,"65728b")
			tube(base,Vector3(0,1.1,0),0.28,0.59,0.32,"d2dadb")
			tube(base,Vector3(0,1.27,0),0.52,0.52,0.02,CYAN)
		"beacon":
			box(base,Vector3(0,0.61,0),Vector3(1.3,1.22,0.8),INK)
			tube(base,Vector3(0,1.52,0),0.34,0.27,0.6,"+ff424d",8)
			_signal = light(base,Vector3(0,1.87,0),"ff4650",3,6)
		"Mast":
			for side in [-1,1]:
				box(base,Vector3(0.51*side,5,0),Vector3(0.18,10,0.18),CREAM).rotation.z = 0.075*side
			for i in 8:
				box(base,Vector3(0,i+1,0),Vector3(1.72-i*0.12,0.29,0.22),"bb4a45")
			ball(base,Vector3(0,10,0),Vector3.ONE*0.46,"+ff424d")
			_cut(base,rect,10)
		"Grave":
			box(base,Vector3(0,0.65,0),Vector3(1,1.3,0.38),"7d8290")
			box(base,Vector3(0,0.16,0),Vector3(1.1,0.32,0.7),"55586c")
			box(base,Vector3(0,1,0.20),Vector3(0.55,0.1,0.02),INK)
			box(base,Vector3(0,0.9,0.20),Vector3(0.1,0.63,0.02),INK)
		"Bales":
			for x in [-1,0,1]:
				tube(base,Vector3(1.21*x,0.6,0),0.61,0.61,1.6,"b68236",9).rotation.x = PI/2
		_:
			_console(base,prop.kind)

func _console(base, kind):
	var pump = kind=="Pump"
	var tv = kind=="Television"
	var width = 1.7 if tv else 1.2
	box(base,Vector3(0,0.59,0),Vector3(width,1.18,0.8),"bb4141" if pump else "394565")
	box(base,Vector3(0,1.48,0),Vector3(width,0.83,0.6),CREAM)
	box(base,Vector3(0,1.48,0.31),Vector3(width-0.22,0.55,0.04),INK if tv else CYAN)
	if kind in ["police","tower"]:
		box(base,Vector3(-0.37,2.18,0),Vector3(0.04,1.5,0.04),INK)
		light(base,Vector3(0,1.62,0.56),"4adfdf",1.9,3.5)

func _story(base, id):
	match id:
		"survivor":
			tube(base,Vector3(0,0.7,0),0.42,0.33,1.3,"e17933",7)
			ball(base,Vector3(0,1.57,0),Vector3(0.61,0.63,0.61),"dc935f")
			tube(base,Vector3(0,1.8,0),0.38,0.23,0.22,"e17933",8)
		"cat":
			ball(base,Vector3(0,0.28,0),Vector3(0.6,0.62,0.52),"f99843")
			for side in [-1,1]:
				tube(base,Vector3(0.17*side,0.62,0),0.1,0.01,0.23,"f99843",4)
				ball(base,Vector3(0.13*side,0.34,0.235),Vector3.ONE*0.085,SEAGLASS)
		"restore":
			_console(base,"power")
			_sign(base,Vector3(0,1,0.43),"⚡","ffdb43")
		_:
			box(base,Vector3(0,0.42,0),Vector3(1.3,0.84,0.8),"514461")
			if id=="cache":
				box(base,Vector3(0,0.86,0),Vector3(1.37,0.16,0.86),SEAGLASS)
			else:
				box(base,Vector3(0,0.93,0),Vector3(0.53,0.18,0.64),CREAM if id=="origin" else "c74558").rotation.y = -0.4
	light(base,Vector3(0,1.5,0.65),"ffc46f",2.0,3.9)

func _cut(node, rect: Rect2, h: float, mesh := false):
	_cutaways.append({node=node, area=rect, h=h, mesh=mesh, cut=false})

func sync(town, s: Dictionary, camera: Vector3):
	var p: Vector2 = s.pos
	var view := Vector2(camera.x,camera.z)-p
	var sight := view / maxf(camera.y-town.height(p),1.0)
	var direction := sight.normalized()
	var current = town.room(p)
	for name in _districts:
		_districts[name].visible = p.distance_squared_to(town.zones[name]) < 45*45
	for id in _roofs:
		var area: Rect2 = town.rooms[id].grow(0.7)
		_roofs[id].visible = not (area.has_point(p) or area.has_point(p+sight*3.0) or area.has_point(p+sight*4.5))
	for id in _room_contents:
		var explored = current == id or s.get("rooms",{}).has(id)
		for node in _room_contents[id]:
			node.visible = explored
	for part in _cutaways:
		var area: Rect2 = part.area
		var blocked := false
		if area.get_center().distance_squared_to(p) < 400:
			var closest: Vector2 = (p+sight*part.h*0.5).clamp(area.position,area.end)
			var along: float = (closest-p).dot(direction)
			blocked = along > 0 and along < sight.length()*part.h+1 and absf((closest-p).cross(direction)) < 1.9
		if blocked != part.cut:
			part.cut = blocked
			if part.mesh:
				_fader.attraction(part.node,blocked)
			else:
				part.node.scale.y = 0.18 if blocked else 1.0
	for id in _doorways:
		var state: int = s.doors.get(id,0)
		_doorways[id].panel.visible = state != 1
		_doorways[id].lock.visible = state == 2
		_doorways[id].brace.visible = state == 3
	for id in _supplies:
		_supplies[id].visible = not s.loot.get(id,[]).is_empty()
	for id in _stories:
		_stories[id].visible = not s.get("stories",{}).has(id)
	if _powered == s.outage:
		_powered = not s.outage
		set_power(_powered)
	for lamp in _streetlights:
		lamp.visible = _powered or _streetlights[lamp] in ["Hospital", "Police station"] or (
			_streetlights[lamp] == "Park" and s.get("stories",{}).has("restore"))
	for id in _lamps:
		_lamps[id].visible = s.lights.get(id,false)
	var signaling = s.get("countdown",-1) >= 0
	_signal.light_energy = 4.0+sin(s.time*8.0)*2.5 if signaling else 0.75
