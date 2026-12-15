extends RefCounted

# Models share the doorway plan but have separate roof and room dressing.
const FACADES = {"school":"BellSchool","police_cache":"Precinct","gas":"ServiceStation","downtown":"Apothecary"}
const FIXTURES = {
	"school":["SchoolLockers","LunchBooks","LibraryBooks"],
	"police_cache":["EvidenceSafe","EvidenceFiles","Records"],
	"gas":["DrinkCooler","ColdDrinks","MotorOil"],
	"downtown":["MedicineCabinet","RemedyStock","DispensaryShelf"],
}
const WALLS = {
	"school":["SchoolPanel","OrbitLesson","StudentArt"],
	"police_cache":["PrecinctPanel","CaseBoard","PrecinctShield"],
	"gas":["GaragePanel","RepairRack","WheelDisplay"],
	"downtown":["ApothecaryPanel","ApothecaryPlaque","EyeChart"],
}

func build(view,id,base,roof):
	# A floor-level origin keeps the cladding lined up with the live doors.
	var shell = view._house_piece(roof,FACADES[id])
	shell.position.y = -roof.position.y
	match id:
		"downtown":
			view._sign(roof,Vector3(0,.53,4.68),"Pharmacy","fff5cf",.016)
			view._house_piece(base,"PharmacyTile")
			view._house_piece(base,"HerbalRunner")
			view._house_piece(roof,"RoofUnit").position.y = -roof.position.y
		"school":
			view._sign(roof,Vector3(0,.26,4.69),"School","fff5cf",.014)
			view._house_piece(base,"SchoolFloor")
		"police_cache":
			view._house_piece(base,"StationFloor")
			view._house_piece(base,"DispatchMat")
			view._sign(roof,Vector3(0,.336,4.682),"Police","f2faff",.017)
		"gas":
			view._house_piece(base,"GarageTile")
			var canopy = view._house_piece(roof,"FuelCanopy")
			canopy.position = -roof.position
			view._canopy(canopy,base.position+roof.position)
			view._sign(canopy,Vector3(0,3.298,7.89),"Raven Fuel","fff3cd",.013)
			for side in [-1,1]:
				for dx in [-.63,.63]:
					view.box(base,Vector3(side*3+dx,.015,6),Vector3(.082,.014,2.93),"eebb4f")
				view.box(base,Vector3(side*3,.015,7.44),Vector3(1.34,.014,.078),"eebb4f")

func cladding(view,base,prop,center: Vector2):
	# Four-metre panels share their parent wall's cutaway. Leave the openings clear.
	var walls = WALLS[prop.id]
	var size: Vector2 = prop.rect.size
	var offset: Vector2 = prop.rect.get_center()-center
	if size.x>size.y:
		var panel = view._house_piece(base,walls[0])
		panel.scale.x = size.x/4
		if offset.y>0:
			panel.rotation.y = PI
		elif offset.x<0:
			view._house_piece(base,walls[2]).position = Vector3(.94,1.82,.198)
	elif size.y==8:
		for z in [-2,2]:
			var panel = view._house_piece(base,walls[0])
			panel.rotation.y = -signf(offset.x)*PI/2
			panel.position.z = z
		if offset.x<0:
			var display = view._house_piece(base,walls[1])
			display.position = Vector3(.198,1.82,.65)
			display.rotation.y = PI/2
			if prop.id=="school":
				view._sign(display,Vector3(.78,.15,.077),"Keep quiet","ebffed",.0046)
	else:
		for side in [-1,1]:
			view._house_piece(base,walls[0]).rotation.y = side*PI/2

func fixture(view,base,prop,room):
	match prop.kind:
		"hide":
			_part(view,base,prop,"StaffWardrobe")
		"Pump":
			_part(view,base,prop,"PetrolPump")
		"FuelSign":
			var pylon = _part(view,base,prop,"FuelPylon")
			view._sign(pylon,Vector3(0,3.3,.28),"Gas","fff2c8",.007)
			for i in 3:
				view._sign(pylon,Vector3(0,2.26-i*.45,.195),["1.89","1.96","2.08"][i],"fff2d6",.006)
		"police":
			_part(view,base,prop,"DispatchRadio")
			view.light(base,Vector3(0,1.56,.54),"56e4fa",1.3,2.8)
		"Shelf":
			# The classroom's wider, freestanding shelf footprint holds the desk.
			var desk = room=="school" and prop.rect.size.x==2
			_part(view,base,prop,"TeachersDesk" if desk else FIXTURES[room][2])
		"container":
			_part(view,base,prop,FIXTURES[room][0])
			var stock = _part(view,base,prop,FIXTURES[room][1])
			stock.name = "Stock"
			view._supplies[prop.id] = stock
	view.shade(base,Vector3.UP*.028,prop.rect.size.x*1.27,prop.rect.size.y*1.25)

func _part(view,base,prop,model):
	var piece = view._house_piece(base,model)
	view._cut(piece,prop.rect,piece.get_aabb().end.y,true)
	return piece
