extends RefCounted

const MARKERS := ["SaintsCross", "RoseHeadstone", "WatchfulAngel"]

var vigil: OmniLight3D
var origin: Vector2

func layout(town):
	var center: Vector2 = town.zones.Cemetery
	town._prop("CemeteryCrypt",center+Vector2(0,-6.35),Vector2(4.2,2.7))
	for side in [-1,1]:
		town._prop("CemeteryGate",center+Vector2(side*3.35,4.7),Vector2(3.3,0.64))
		town._prop("CemeteryYew",center+Vector2(side*5.85,-3.3),Vector2(1.05,1.05))

func build(view, town):
	var kit = preload("res://models/block/ravenwood_cemetery.glb").instantiate()
	for part in kit.find_children("*","MeshInstance3D",true,false):
		view.models[part.name] = part.mesh
		part.mesh.surface_get_material(0).vertex_color_use_as_albedo = true
	kit.free()
	origin = town.zones.Cemetery
	view._place("ChurchyardPath",origin.x,origin.y)
	for prop in town.props:
		if not prop.kind.begins_with("Cemetery"):
			continue
		var p = prop.rect.get_center()
		var piece = view._place(prop.kind,p.x,p.y)
		if p.x < origin.x:
			piece.rotation.y = PI
		view._cut(piece,prop.rect,piece.get_aabb().size.y,true)
	view.light(view.street,view._at(origin+Vector2(0,-4),2.6),"77ddff",5.5,5.8)
	vigil = view.light(view.street,view._at(origin+Vector2(0,4.4),2.2),"ffab49",5,6)
	vigil.name = "Vigil"

func grave(view, base, prop):
	var offset: Vector2 = prop.rect.get_center()-origin
	# Stagger the designs in the two rows without consuming the layout RNG.
	var column := int(offset.x > 0)
	var row := roundi(offset.y/3)+1
	var marker := MeshInstance3D.new()
	marker.name = MARKERS[(row+column)%MARKERS.size()]
	marker.mesh = view.models[marker.name]
	marker.rotation.y = 0.26 if column == 0 else -0.07
	base.add_child(marker)
	view._cut(marker,prop.rect,marker.get_aabb().size.y,true)

func sync(s):
	vigil.light_energy = 5.0+0.32*sin(s.time*7.0)+0.17*sin(s.time*15.0)
