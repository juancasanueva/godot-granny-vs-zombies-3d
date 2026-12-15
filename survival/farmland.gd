extends RefCounted

# Crop beds are low, walkable dressing. Keep the well approach, west fir
# and either location of the missing cat free of plants.
const BEDS = [
	["Cabbages",-4.58,4.95], ["Pumpkins",-2.24,5.08],
	["SweetCorn",.18,5.15], ["Carrots",3.24,5.83],
]

var barn: MeshInstance3D

func build(view,center):
	var kit = preload("res://models/block/ravenwood_farm.glb").instantiate()
	for part in kit.find_children("*","MeshInstance3D",true,false):
		view.models[part.name] = part.mesh
		part.mesh.surface_get_material(0).vertex_color_use_as_albedo = true
	kit.free()
	view._place("FarmTrack",center.x,center.y)
	for bed in BEDS:
		var x = center.x+bed[1]
		var z = center.y+bed[2]
		view._place("CropBed",x,z)
		var plants = view._place(bed[0],x,z)
		if bed[0] in ["SweetCorn","Carrots"]:
			view.foliage.dress(plants,"Fern")

func landmark(view,prop):
	var p = prop.rect.get_center()
	var piece = view._place(prop.kind,p.x,p.y)
	view._cut(piece,prop.rect,piece.get_aabb().size.y,true)
	view.shade(piece,Vector3.UP*.021,prop.rect.size.x*1.2,prop.rect.size.y*1.4)
	if prop.kind=="RedBarn":
		barn = piece
		for side in [-1,1]:
			view.light(piece,Vector3(side*1.63,1.58,1.94),"ffad54",2.5,4.7)

func fixture(view,base,prop):
	var well = prop.id=="well"
	var piece = _part(view,base,"StoneWell" if well else "AppleCrate")
	view._cut(piece,prop.rect,piece.get_aabb().size.y,true)
	view.shade(base,Vector3.UP*.033,1.88,1.39)
	if well:
		view.light(base,Vector3(0,1.06,.21),"65dedf",.88,1.58)
	else:
		var apples = _part(view,base,"Apples")
		view._supplies[prop.id] = apples
		view._cut(apples,prop.rect,apples.get_aabb().end.y,true)

func _part(view,base,model):
	var piece := MeshInstance3D.new()
	piece.name = model
	piece.mesh = view.models[model]
	base.add_child(piece)
	return piece
