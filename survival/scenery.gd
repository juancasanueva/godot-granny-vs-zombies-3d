extends "res://block.gd"

const INK := "29304b"
const BRASS := "d5944f"
const CREAM := "ffe3b1"
const CYAN := "+64edf1"
const AMBER := "+ffb653"
const SEAGLASS := "+54ef99"

const BOARDING := ["BoardedAsh","BoardedBrick","BoardedWillow"]
const FITTINGS := {
	"home":"Granny", "school":"Classroom", "police_cache":"Precinct", "gas":"Garage",
	"shop":"Market", "mall":"Midnight", "downtown":"Apothecary", "hospital":"Ward",
}

var civic = preload("res://survival/civic.gd").new()
var cottage = preload("res://survival/cottage.gd").new()
var retail = preload("res://survival/retail.gd").new()
var hospital = preload("res://survival/hospital.gd").new()
var forest = preload("res://survival/forest.gd").new()
var roads = preload("res://survival/roads.gd").new()
var farmland = preload("res://survival/farmland.gd").new()
var industrial = preload("res://survival/industrial.gd").new()
var cemetery = preload("res://survival/cemetery.gd").new()
var playground = preload("res://survival/playground.gd").new()
var sidewalks = preload("res://survival/sidewalks.gd").new()
var _districts := {}
var _roofs := {}
var _doorways := {}
var _lamps := {}
var _streetlights := {}
var _room_contents := {}
var _supplies := {}
var _stories := {}
var _cutaways := []
var _facades := []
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
	for source in [preload("res://props.gd").KIT,preload("res://models/block/ravenwood_houses.glb"),
			preload("res://models/block/ravenwood_granny.glb"),preload("res://models/block/ravenwood_fittings.glb"),
			preload("res://models/block/ravenwood_civic.glb"),preload("res://models/block/ravenwood_retail.glb"),
			preload("res://models/block/ravenwood_pharmacy.glb"),
			preload("res://models/block/ravenwood_hospital.glb"),preload("res://models/block/ravenwood_forest.glb")]:
		var kit = source.instantiate()
		for part in kit.find_children("*","MeshInstance3D",true,false):
			models[part.name] = part.mesh
			part.mesh.surface_get_material(0).vertex_color_use_as_albedo = true
		kit.free()
	preload("res://downtown.gd").new().load_models(self)
	_paving(town)
	for district in town.zones:
		street = group(world)
		street.name = district
		_districts[district] = street
		_block(district, town.zones[district])
	street = _districts.Cemetery
	cemetery.build(self,town)
	roads.build(self,town)
	# Carts can roll across district boundaries; don't cull them with their shop.
	street = world
	playground.build(self,town)
	_waterfront(town)
	for id in town.buildings:
		var plan = town.buildings[id]
		street = _districts[town.zone(plan.area.get_center())]
		_building(id, plan)
	street = _districts.Hospital
	hospital.build(self,town)
	for id in town.initial_doors:
		var site = town.sites[id]
		street = _districts[town.zone(site.center)]
		_door(id, site)
	for prop in town.props:
		if prop.kind.begins_with("Cemetery") or prop.kind.begins_with("Road"):
			continue
		var p = prop.rect.get_center()
		street = _districts[town.zone(p)]
		_object(town, prop, p)
	street = world

func _at(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x,y,p.y)

func elevation(p: Vector2) -> float:
	var local = (p-p.snapped(Vector2.ONE*26)).abs()
	return roads.CURB if maxf(local.x,local.y)<=9.5 else roads.ASPHALT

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
			var backdrop
			if i in [6,7,8,9]:
				backdrop = _place("CityTower", 42*side, 11-i*8, -0.03, -side*PI/2)
				backdrop.scale.y = 0.6+i%3*0.15
			else:
				backdrop = _place("Fir", 42.0 * side, 11 - i * 8, -0.03, i)
				backdrop.scale *= 1.6
			if side>0:
				_facade(backdrop,Vector3.ZERO,true)
		for i in 10:
			_place("Pickets", -36 + i * 8, -39 + 52.3 * side, -0.03).scale.x = 2.6
			var cottage = _place("CottageOak" if i%2 else "CottageBlue", -36 + 8*i, -39+56*side, -0.03, PI if side>0 else 0.0)
			if side>0:
				_facade(cottage,Vector3.ZERO,true)

func _block(district: String, p: Vector2):
	var base = group(street, _at(p))
	var urban = district in ["Downtown","Police station","Shopping mall","Industrial area","Hospital","Gas station"]
	box(base,Vector3(0,-0.05,0),Vector3(19,0.07,19),"424257")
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
	sidewalks.build(self,base,p)
	_garden(district,p,urban)
	if district == "Forest":
		forest.build(self,p)
	if district == "Farmland":
		farmland.build(self,p)
	if district == "Industrial area":
		industrial.build(self,p)
	if district == "Park":
		hoop(base,Vector3(0,0,-6),2.1,0.08,"b89c7e")

func _garden(district, p, urban):
	# Keep plantings on the verges, off doorways, paving and the canal decks.
	if district=="Hospital":
		return
	for side in [-1,1]:
		var color = "BloomRose" if side<0 else "BloomSun"
		var edge = p.x+side*6.82
		if district=="Cemetery":
			for row in [-3,0,3]:
				_bed(p.x+side*4.29,p.y+row+0.58,"BloomRose",side*.24)
		elif district in ["Farmland","Forest"]:
			for i in 4:
				var z = p.y-6+i*3.23
				_place("Grass",edge,z,-.012,PI/2).scale.y = 1.7
				_bed(edge+side*sin(i)*.27,z,color,i)
		elif district=="Park":
			_bed(p.x+side*2.9,p.y-7.1,color,PI/2)
			_bed(edge,p.y-.96,color,0)
		else:
			var offset = 2.45 if district=="Industrial area" else side*.9
			_bed(edge,p.y+offset,color,0,urban)
			if not urban:
				for z in [-5.3,5.25]:
					_bed(p.x+side*2.45,p.y+z,color,PI/2)
					_place("Grass",p.x+side*3.28,p.y+z,-.01).scale.y = 1.4
			elif district not in ["Industrial area","Gas station"]:
				_bed(p.x+side*3.65,p.y+5.25,color,PI/2,true)

func _bed(x,z,color,angle,planter := false):
	var ground = -.006
	if planter:
		var bed = group(street,Vector3(x-.36*sin(angle),0,z-.36*cos(angle)))
		bed.name = "Planter"
		bed.rotation.y = angle
		box(bed,Vector3.UP*.075,Vector3(1.43,.16,2.1),"858699")
		box(bed,Vector3.UP*.165,Vector3(1.52,.07,2.19),"d1b998")
		box(bed,Vector3.UP*.198,Vector3(1.32,.02,1.98),"553f37")
		ground = .204
	var fern = _place("Fern",x-.78*sin(angle),z-.78*cos(angle),ground,angle)
	fern.scale *= .9
	var blooms = _place(color,x,z,ground,angle)
	# The flower clumps share the ferns' root pivot and wind envelope.
	foliage.dress(blooms,"Fern")
	shade(street,Vector3(x,ground+.013,z),1.69,1.3)

func _waterfront(town):
	var water := ShaderMaterial.new()
	water.shader = preload("res://survival/puddle.gdshader")
	paving_materials.append(water)
	var surface := PlaneMesh.new()
	# Leave room for a ragged, feathered shoreline around the splash zone.
	surface.size = town.PUDDLE_SIZE*2.4
	surface.material = water
	for i in town.PUDDLES.size():
		var p: Vector2 = town.PUDDLES[i]
		var pool := MeshInstance3D.new()
		pool.name = "Puddle_%d" % i
		pool.mesh = surface
		pool.position = _at(p,elevation(p)+.024)
		pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_districts[town.zone(p)].add_child(pool)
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

func _house_piece(parent, model: String) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.name = model
	piece.mesh = models[model]
	parent.add_child(piece)
	return piece

func _house_shell(base,rect,refuge):
	var p = rect.get_center()
	# Vary the silhouettes by lot without consuming the seeded layout RNG.
	var index = posmod(roundi(p.x/4)+roundi(p.y/13),BOARDING.size())
	var piece = _house_piece(base,"RefugeCabin" if refuge else BOARDING[index])
	if refuge:
		var beacon = light(base,Vector3(0,2.38,2.04),"61ff9a",2.65,5.1)
		beacon.name = "RefugeLight"
	else:
		piece.scale.x = rect.size.x/4.0
	shade(base,Vector3.UP*.021,rect.size.x*1.35,rect.size.y*1.4)
	_facade(piece,base.position,false)

func _facade(piece,offset,backdrop):
	var bounds: AABB = piece.transform*piece.get_aabb()
	bounds.position += offset
	_facades.append({node=piece,bounds=bounds,backdrop=backdrop})

func _canopy(piece,offset):
	# Overhangs can clip Granny's head before they cross the chest-height ray.
	var bounds: AABB = piece.transform*piece.get_aabb()
	bounds.position += offset-Vector3.UP*.95
	bounds.size.y += .95
	_facades.append({node=piece,bounds=bounds.grow(.35),backdrop=true})

func _show_facades(eye,camera):
	# A tall aerial must not cause the cabin to disappear at its own doorstep.
	# Check the actual sight line instead of projecting the whole roof height.
	for part in _facades:
		var blocked = part.bounds.intersects_segment(eye,camera)!=null
		if part.backdrop:
			part.node.visible = not blocked
		else:
			Fade.apply(part.node,.98 if blocked else 0.0)

func _building(id: String, plan):
	var area: Rect2 = plan.area
	var base = group(street, _at(area.get_center()))
	base.name = id + "_building"
	var home = id == "home"
	if not home:
		box(base,Vector3(0,-0.03,0),Vector3(10,0.075,8),"666980")
		for i in range(-3,4):
			box(base,Vector3(0,0.008,i),Vector3(10,0.01,0.024),INK)
	for side in [-1,1]:
		# The market sits three metres south of the park's centre.
		var length = 4.0
		if id=="shop":
			length = 1.0 if side>0 else 3.0
		box(base,Vector3(0,0,(4+length/2)*side),Vector3(1.88,.024,length),"8f8790")
	var roof = group(base, Vector3(0,2.88,0))
	roof.name = "Roof"
	_roofs[id] = roof
	for side in [-1,1]:
		var porch = light(base,Vector3(-1.3,1.9,4.5*side),"ffa562",1.3,3.85)
		_streetlights[porch] = street.name
	if id in civic.FACADES:
		civic.build(self,id,base,roof)
		return
	if id in ["shop","mall"]:
		retail.build(self,id,base,roof,plan)
		return
	box(roof,Vector3.ZERO,Vector3(10.6,0.25,8.6),INK)
	if home:
		cottage.build(self,base,roof)
		return
	_roof_detail(roof,plan.tint)
	box(roof,Vector3(0,0.34,4.14),Vector3(9.8,1,0.4),plan.tint)
	box(roof,Vector3(0,-0.16,4.39),Vector3(9.95,0.08,0.08),AMBER)
	_sign(roof,Vector3(0,0.32,4.38),plan.title)
	for side in [-1,1]:
		# The fittings follow the roof cutaway, not the playable room.
		var wall = group(roof,Vector3(side*5.15,-1.23,0))
		wall.rotation.y = side*PI/2
		box(wall,Vector3(0,0,0),Vector3(2.94,1.3,.06),INK)
		for i in [-1,0,1]:
			box(wall,Vector3(i*.93,0,.045),Vector3(.82,1.15,.04),"4b677b" if i else "70919a")
		box(wall,Vector3(0,-.7,.035),Vector3(3.13,.14,.24),CREAM)
		box(wall,Vector3(0,.71,.035),Vector3(3.13,.14,.25),plan.tint)
		tube(wall,Vector3(3.49,-.13,0),.085,.085,2.87,"667389",8)

func _roof_detail(roof,tint):
	var unit = group(roof,Vector3(2.86,.13,-1.9))
	unit.name = "RoofUnit"
	box(unit,Vector3.UP*.11,Vector3(2.32,.22,1.69),"424257")
	box(unit,Vector3.UP*.49,Vector3(2.16,.65,1.53),"898d9e")
	for side in [-1,1]:
		var fan = Vector3(side*.52,.83,0)
		tube(unit,fan,.435,.435,.045,INK,12)
		for i in 4:
			box(unit,fan+Vector3.UP*.04,Vector3(.8,.024,.04),"a9aea9").rotation.y = i*PI/4
		for i in 3:
			box(unit,Vector3(side*.52,.37+i*.15,.78),Vector3(.87,.073,.04),"454c65")
		box(roof,Vector3(side*5.1,.23,0),Vector3(.19,.28,8.35),tint)
	box(roof,Vector3(0,.23,-4.12),Vector3(10.3,.28,.19),tint)
	box(roof,Vector3(.12,.22,-1.9),Vector3(3.5,.18,.4),"5d6576")
	box(roof,Vector3(-1.6,.22,-2.86),Vector3(.4,.18,2.32),"5d6576")

func _door(id: String, site):
	var base = group(street, _at(site.center))
	var window = site.kind=="window"
	for side in [-1,1]:
		box(base,Vector3(0.97*side,1.32,0),Vector3(0.11,2.64,0.37),CREAM)
		box(base,Vector3(0.965*side,1.96,0),Vector3(0.13,0.40,0.40),CYAN if window else AMBER)
	var panel = group(base)
	panel.name = id + "_panel"
	var room = id.rsplit("_",true,1)[0]
	_house_piece(panel,FITTINGS[room]+("Window" if window else "Door"))
	var lock = box(panel,Vector3(0,1.06,0),Vector3(0.21,0.26,0.24),"+ff6359")
	var brace = box(panel,Vector3(0,1.21,0),Vector3(2.35,0.4,0.33),"d49557")
	brace.name = "Barricade"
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
	if room=="home" and prop.kind in cottage.FIXTURES:
		cottage.fixture(self,base,prop)
		return
	if prop.kind in ["Pump","FuelSign","police"] or (room in civic.FACADES and prop.kind in ["container","Shelf"]) or (
			prop.kind=="hide" and (room in civic.FACADES or room in ["shop","mall"])):
		civic.fixture(self,base,prop,room)
		return
	if room in ["shop","mall"] and prop.kind in ["container","Shelf"]:
		retail.fixture(self,base,prop,room)
		return
	if prop.kind in ["Vent","beacon"] or (id=="hospital" and prop.kind=="container"):
		hospital.fixture(self,base,prop)
		return
	if id=="forest" or ((id=="cache" or prop.kind=="Fir") and town.zone(p)=="Forest"):
		forest.fixture(self,base,prop)
		return
	if prop.kind in ["Mast","Digger"] or id in ["power","tower","tower_cache","restore"] or (
			prop.kind=="Dumpster" and town.zone(p)=="Industrial area"):
		industrial.fixture(self,base,prop)
		return
	match prop.kind:
		"Canal":
			_channel(base,dims)
		"Sealed","safe":
			_house_shell(base,rect,prop.kind=="safe")
		"Dumpster":
			box(base,Vector3(0,0.69,0),_at(dims,1.14),"267061")
			box(base,Vector3(0,1.27,0),_at(dims,0.17),INK)
			for side in [-1,1]:
				box(base,Vector3(side*0.69,0.71,0.58),Vector3(0.16,0.85,0.08),"44907a")
				box(base,Vector3(side*0.51,1.39,0),Vector3(0.1,0.09,0.8),"465774")
			box(base,Vector3(0,0.85,0.58),Vector3(0.57,0.31,0.05),CREAM)
			_place("BinBag",p.x+1.23,p.y+.13,0,.45).scale *= .76
			_place("Newsprint",p.x+.85,p.y+1.24,.006,.73)
			_place("SodaCan",p.x-.56,p.y+.95,.11).rotation.z = PI/2
			_cut(base,rect,1.43)
		"Wall":
			var tint = town.buildings.get(id,{}).get("tint","547794")
			var h = 0.94 if id=="deck" else 2.8
			if id in ["foundation","stairwell"]:
				h = town.RISE
			box(base,Vector3(0,h/2,0),Vector3(dims.x,h,dims.y),tint)
			box(base,Vector3(0,h,0),Vector3(dims.x+0.06,0.12,dims.y+0.06),CREAM)
			box(base,Vector3(0,0.23,0),Vector3(dims.x+0.04,0.46,dims.y+0.04),INK)
			if id=="stairwell" and p.x<0:
				box(base,Vector3(0,2.4,2.29),Vector3(1.39,.51,.08),INK)
				_sign(base,Vector3(0,2.4,2.35),"↑ Roof","abf8ff",.007)
			if id=="home":
				cottage.cladding(self,base,dims)
			elif id in civic.FACADES:
				civic.cladding(self,base,prop,town.rooms[id].get_center())
			elif id in ["shop","mall"]:
				retail.cladding(self,base,prop,town.rooms[id].get_center())
			elif id in ["hospital","foundation","deck","stairwell"]:
				hospital.cladding(self,base,prop)
			_cut(base,rect,h)
		"Fir","alarm","Barrier","Lantern":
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
				var bounds = piece.get_aabb().size
				piece.scale = Vector3(dims.x/bounds.x,.9/bounds.y,dims.y/bounds.z)
			elif prop.kind=="alarm":
				piece.scale.x = dims.x / piece.get_aabb().size.x
				roads.headlights(self,base,piece,model)
			elif model=="Fir":
				piece.scale *= 0.85
			_cut(piece,rect,piece.get_aabb().size.y*piece.scale.y,true)
		"container","hide","Shelf":
			if id=="farm":
				farmland.fixture(self,base,prop)
				return
			if id=="bush":
				_place("Hedge",p.x,p.y,0,PI/2).scale.y = 1.6
				return
			var h = 2.36 if prop.kind=="hide" else 1.27
			var tint = "784839"
			box(base,Vector3(0,h/2,0),Vector3(dims.x,h,dims.y),tint)
			for i in 3:
				box(base,Vector3(0,0.22+i*h*0.32,dims.y/2),Vector3(dims.x-0.1,h*0.24,0.08),"af7043")
			if prop.kind=="container":
				for side in [-1,1]:
					box(base,Vector3(.51*side,h/2,.45),Vector3(.085,h,.05),"523632")
				box(base,Vector3(0,h-.23,.48),Vector3(.23,.26,.055),BRASS)
				_supplies[id] = box(base,Vector3(0,h,0),Vector3(dims.x,0.08,dims.y),AMBER)
			elif prop.kind=="Shelf":
				for i in 4:
					var color = ["578e79","b34953","d99852","6985a7"][i]
					box(base,Vector3(0.4*i-0.6,h+0.22,0),Vector3(0.29,0.45,0.41),color)
			_cut(base,rect,h)
		"light":
			var lamp = _house_piece(base,FITTINGS[room]+"Lamp")
			_facade(lamp,base.position,false)
			_lamps[id] = light(base,Vector3(-0.74,2.18,-0.57),"ffb967",4.7,8)
		"story":
			# Leave the crate behind after pickup; it still blocks sight and movement.
			box(base,Vector3(0,0.17,0),Vector3(1.3,0.34,0.8),"87523d")
			var story = group(base,Vector3.UP*0.34)
			_story(story,id)
			_stories[id] = story
		"fountain":
			farmland.fixture(self,base,prop)
		"Grave":
			cemetery.grave(self,base,prop)
		"SwingFrame":
			playground.swings(self,base,prop)
		"Bench":
			playground.bench(self,base)
		"Basin":
			playground.basin(self,base)
		"HayStack","OrchardTractor","RedBarn":
			farmland.landmark(self,prop)
		_:
			_console(base,prop.kind)

func _console(base, kind):
	var tv = kind=="Television"
	var width = 1.7 if tv else 1.2
	box(base,Vector3(0,0.59,0),Vector3(width,1.18,0.8),"394565")
	box(base,Vector3(0,1.48,0),Vector3(width,0.83,0.6),CREAM)
	box(base,Vector3(0,1.48,0.31),Vector3(width-0.22,0.55,0.04),INK if tv else CYAN)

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
		_:
			box(base,Vector3(0,0.42,0),Vector3(1.3,0.84,0.8),"514461")
			if id=="cache":
				box(base,Vector3(0,0.86,0),Vector3(1.37,0.16,0.86),SEAGLASS)
			else:
				box(base,Vector3(0,0.93,0),Vector3(0.53,0.18,0.64),CREAM if id=="origin" else "c74558").rotation.y = -0.4
	light(base,Vector3(0,1.5,0.65),"ffc46f",2.0,3.9)

func _cut(node, rect: Rect2, h: float, mesh := false):
	var part = {node=node, area=rect, h=h, mesh=mesh, cut=false}
	_cutaways.append(part)
	return part

func sync(town, s: Dictionary, camera: Vector3, dt := 0.0):
	var p: Vector2 = s.pos
	var view := Vector2(camera.x,camera.z)-p
	var sight := view / maxf(camera.y-town.height(p),1.0)
	var direction := sight.normalized()
	var current = town.room(p)
	if dt>0:
		foliage.step(dt,_at(p,town.height(p)),s.storm.intensity)
	foliage.leaves.visible = current=="" and not foliage.positions.is_empty()
	playground.sync(town,s,dt)
	cemetery.sync(s)
	for name in _districts:
		_districts[name].visible = p.distance_squared_to(town.zones[name]) < 45*45
	for id in _roofs:
		var area: Rect2 = town.rooms[id].grow(0.7)
		_roofs[id].visible = not (area.has_point(p) or area.has_point(p+sight*3.0) or area.has_point(p+sight*4.5))
	for id in _room_contents:
		var explored = current == id or s.get("rooms",{}).has(id)
		for node in _room_contents[id]:
			node.visible = explored
	_show_facades(_at(p,town.height(p)+1.0),camera)
	roads.position_gates(p,sight)
	for part in _cutaways:
		var area: Rect2 = part.area
		var blocked := false
		if area.get_center().distance_squared_to(p) < 400:
			var closest: Vector2 = (p+sight*part.h*0.5).clamp(area.position,area.end)
			var along: float = (closest-p).dot(direction)
			blocked = along > 0 and along < sight.length()*part.h+1 and absf((closest-p).cross(direction)) < 1.9
			if part.node==industrial.mast:
				# The top of the tapered tower is much narrower than its footings.
				var offset = area.get_center()-p
				blocked = blocked and offset.dot(direction)>0 and absf(offset.cross(direction))<1.53
			elif part.node==cottage.bedroom_wall and current=="home":
				# At spawn the east wall masks the entire bed, but not Granny.
				blocked = true
		if blocked != part.cut:
			part.cut = blocked
			if part.node==farmland.barn or part.node==industrial.mast:
				# Overlapping siding and lattice beams otherwise compound their opacity.
				var fade = .995 if part.node==industrial.mast else .98
				Fade.apply(part.node,fade if blocked else 0.0)
			elif part.mesh:
				_fader.attraction(part.node,blocked)
			else:
				part.node.scale.y = 0.18 if blocked else 1.0
	roads.sync(s)
	industrial.sync(s,dt)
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
