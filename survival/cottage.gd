extends RefCounted

const FIXTURES = {
	"container":"GrannyPantry", "hide":"GrannyWardrobe", "Bed":"GrannyBed",
	"Television":"GrannyTelevision", "light":"GrannyLamp",
}

var bedroom_wall: Node3D

func build(view,base,roof):
	view._house_piece(base,"GrannyFloor")
	view._house_piece(roof,"GrannyRoof")
	view._house_piece(roof,"GrannySiding").position.y = -roof.position.y

func fixture(view,base,prop):
	var piece = view._house_piece(base,FIXTURES[prop.kind])
	# Keep the low quilt visible at the hide spot. The narrow lamp only
	# obscures Granny if the camera ray actually crosses its shade.
	if prop.kind=="light":
		view._facade(piece,base.position,false)
		view._lamps[prop.id] = view.light(base,Vector3(-.74,2.18,-.57),"ffb967",4.7,8)
	elif prop.kind!="Bed":
		view._cut(piece,prop.rect,piece.get_aabb().end.y,true)
	if prop.kind=="container":
		var stock = view._house_piece(base,"GrannyPreserves")
		stock.name = "Stock"
		view._supplies[prop.id] = stock
		view._cut(stock,prop.rect,stock.get_aabb().end.y,true)
	view.shade(base,Vector3.UP*.036,prop.rect.size.x*1.35,prop.rect.size.y*1.45)

func cladding(view,base,dims):
	# Attach paintings to the same cutaway as the wall, not the roof.
	var p = base.position
	if dims.x==4:
		var panel = view._house_piece(base,"GrannyPanel")
		if p.z>0:
			panel.rotation.y = PI
		elif p.x<0:
			view._house_piece(base,"GrannyLandscape").position.x = .55
	elif dims.y==8:
		for z in [-2,2]:
			var panel = view._house_piece(base,"GrannyPanel")
			panel.rotation.y = -signf(p.x)*PI/2
			panel.position.z = z
		if p.x<0:
			view._house_piece(base,"GrannyClock").rotation.y = PI/2
		else:
			bedroom_wall = base
			base.name = "BedroomWall"
	elif dims.y==4:
		for side in [-1,1]:
			view._house_piece(base,"GrannyPanel").rotation.y = side*PI/2
