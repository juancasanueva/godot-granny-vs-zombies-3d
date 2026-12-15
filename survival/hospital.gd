extends RefCounted

func build(view,town):
	var lobby = town.rooms.hospital.get_center()
	var stairs = town.STAIRS.get_center()
	var deck = town.ROOF.get_center()
	var pad = town.sites.board.p
	view._place("TriageFloor",lobby.x,lobby.y)
	view._place("EvacStairs",stairs.x,stairs.y)
	var floor_mesh = view._place("RescueDeck",deck.x,deck.y,town.RISE)
	floor_mesh.scale = Vector3(town.ROOF.size.x/15.,1,town.ROOF.size.y/10.)
	view._place("LandingCircle",pad.x,pad.y,town.RISE)
	for side in [-1,1]:
		view.light(view.street,Vector3(side*4.1,2.65,lobby.y),"86cdff",2.5,6.5)
	_entry(view,town.sites.hospital_main,"GeneralEntrance","Hospital",1.45)
	_entry(view,town.sites.hospital_side,"EmergencyEntrance","Emergency",1.05)

func _entry(view,site,model,title,depth):
	var canopy = view._place(model,site.center.x,site.center.y)
	view._sign(canopy,Vector3(0,3.16,depth+.025),title,"fff6da",.008)
	# Hide the suspended sign with the canopy, never flatten it across an open door.
	view._canopy(canopy,Vector3.ZERO)

# Mount the trim on each wall so it follows that wall's individual cutaway.
func cladding(view,base,prop):
	var dims = prop.rect.size
	match prop.id:
		"hospital":
			var span = maxf(dims.x,dims.y)
			var wide = span>3
			var windows = view._house_piece(base,"WardWindows" if wide else "WardBay")
			windows.scale.x = span/(6.36 if wide else 2.12)
			if dims.y>dims.x:
				windows.rotation.y = signf(base.position.x)*PI/2
		"stairwell":
			view._house_piece(base,"StairLiner")
		"foundation":
			view._house_piece(base,"TriageWall").scale.x = dims.x/6.
			var panel = view._house_piece(base,"RadiologyPanel" if base.position.x<0 else "VitalsPanel")
			# Recess the cases into the dado, within the player's wall clearance.
			panel.scale.z = .5
			panel.position.z = .135
			var title = "Ravenwood" if base.position.x<0 else "General"
			view._sign(base,Vector3(0,2.47,.33),title,"ebfbff",.012)
		"deck":
			var rail = view._house_piece(base,"DeckGuard")
			rail.scale.x = maxf(dims.x,dims.y)/10.
			if dims.y>dims.x:
				rail.rotation.y = PI/2

func fixture(view,base,prop):
	match prop.kind:
		"container":
			view._house_piece(base,"AidCabinet")
			view._supplies[prop.id] = view._house_piece(base,"AidStock")
			view._cut(base,prop.rect,1.88)
		"beacon":
			view._house_piece(base,"DistressBeacon")
			view._signal = view.light(base,Vector3(0,1.87,0),"ff4650",3,6)
			view._signal.name = "SignalLight"
			view._cut(base,prop.rect,2.23)
		"Vent":
			var unit = view._house_piece(base,"AirHandler")
			var dims = prop.rect.size
			unit.scale = Vector3(maxf(dims.x,dims.y)/2.5,1,minf(dims.x,dims.y)/1.25)
			if dims.y>dims.x:
				unit.rotation.y = PI/2
			view._cut(base,prop.rect,1.3)
