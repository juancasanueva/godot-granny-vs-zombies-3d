extends SceneTree

var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	var script = load("res://survival/cemetery.gd")
	if not script or not script.can_instantiate():
		quit(1)
		return
	var cemetery = script.new()
	var town = preload("res://survival/town.gd").new()
	town.generate(75)
	var center: Vector2 = town.zones.Cemetery
	# Isolate the cemetery's new footprints from the rest of the generated map.
	var lot = town.get_script().new()
	cemetery.layout(lot)
	var view = preload("res://survival/scenery.gd").new()
	view.street = Node3D.new()
	cemetery.build(view,lot)
	check(view.street.has_node("CemeteryCrypt") and view.street.has_node("ChurchyardPath"),
		"A paved aisle leads to the burial vault")
	for prop in lot.props:
		var p = prop.rect.get_center()
		check(not prop.rect.grow(town.RADIUS).intersects(Rect2(center,Vector2(0.1,8))),
			"Keep the central aisle open")
		check(not prop.rect.grow(town.RADIUS).has_point(town.sites.cemetery.p),
			"Keep the groundskeeper's chest accessible")
		var seen := false
		for part in view.street.find_children(prop.kind+"*","MeshInstance3D",false,false):
			if part.position == view._at(p):
				seen = true
		check(seen and prop.rect in lot.solids,"Visible and solid: "+prop.kind)
	check(lot.props.size() >= 5 and view._cutaways.size() == lot.props.size(),
		"Crypt, gate wings and trees can fade out of the camera's way")
	var shapes := {}
	var count := 0
	for prop in town.props:
		if prop.kind != "Grave":
			continue
		var base = view.group(view.street,view._at(prop.rect.get_center()))
		cemetery.grave(view,base,prop)
		var monument = base.get_child(0)
		check(monument.mesh.surface_get_material(0).vertex_color_use_as_albedo and
			monument.mesh.get_surface_count() > 1,"Painted stone and lit offerings")
		shapes[monument.mesh] = true
		count += 1
	check(count == 6 and shapes.size() >= 3,"Vary the six grave silhouettes")
	cemetery.sync({time=0.0})
	var vigil = view.street.get_node("Vigil")
	var initial = vigil.light_energy
	cemetery.sync({time=0.4})
	check(vigil.light_energy != initial, "Candlelight flickers with world time")
	view.street.free()
	if not failed:
		print("Ravenwood cemetery: monuments, gate, crypt, cutaways and candlelight OK")
	quit(int(failed))
