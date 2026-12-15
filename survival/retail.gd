extends RefCounted

func build(view,id,base,roof,plan):
	# The Blender shells use the floor as origin, but cut away with the roof.
	var shop = id=="shop"
	var shell = view._house_piece(roof,"MarketHall" if shop else "MidnightArcade")
	shell.position.y = -roof.position.y
	view._house_piece(base,"MarketTile" if shop else "MidnightTile")
	var sign = Vector3(.82,3.55,4.52) if shop else Vector3(0,3.64,4.73)
	view._sign(roof,sign-roof.position,plan.title,"fff0c1" if shop else "adfffc",.016)

func cladding(view,base,prop,center):
	var shop = prop.id=="shop"
	var liner = "MarketLiner" if shop else "MidnightLiner"
	var offset = prop.rect.get_center()-center
	var dims = prop.rect.size
	if dims.x==4:
		var panel = view._house_piece(base,liner)
		if offset.y>0:
			panel.rotation.y = PI
		else:
			var west = "MarketProduce" if shop else "MidnightSneaker"
			var east = "MarketChiller" if shop else "MidnightBoutique"
			var display = view._house_piece(base,west if offset.x<0 else east)
			display.scale.z = .86
			display.position.z = .028
	elif dims.y==8:
		var panel = view._house_piece(base,liner)
		panel.scale.x = 2
		panel.rotation.y = -signf(offset.x)*PI/2
		var badge = view._house_piece(base,"MarketCitrus" if shop else "MidnightStar")
		badge.rotation.y = panel.rotation.y
	elif dims.y==4:
		for side in [-1,1]:
			var panel = view._house_piece(base,liner)
			panel.rotation.y = side*PI/2
			if side>0:
				panel.name = liner+"Reverse"

func fixture(view,base,prop,room):
	var shop = room=="shop"
	var dims = prop.rect.size
	if prop.kind=="Shelf":
		var rack = view._house_piece(base,"MarketAisle" if shop else "MidnightAisle")
		rack.scale.x = dims.x/2.0
		view._cut(rack,prop.rect,rack.get_aabb().end.y,true)
	else:
		var counter = view._house_piece(base,"MarketBin" if shop else "MidnightCounter")
		var stock = view._house_piece(base,"MarketHarvest" if shop else "MidnightBags")
		view._supplies[prop.id] = stock
		view._cut(counter,prop.rect,counter.get_aabb().end.y,true)
		view._cut(stock,prop.rect,stock.get_aabb().end.y,true)
	view.shade(base,Vector3.UP*.04,dims.x*1.35,dims.y*1.45)
