extends RefCounted

var mast: MeshInstance3D
var signal_trace: MeshInstance3D
var running: MeshInstance3D
var fan: MeshInstance3D
var radio_light: OmniLight3D

func build(view,center):
	var kit = preload("res://models/block/ravenwood_industrial.glb").instantiate()
	for part in kit.find_children("*","MeshInstance3D",true,false):
		view.models[part.name] = part.mesh
		part.mesh.surface_get_material(0).vertex_color_use_as_albedo = true
	kit.free()
	view._place("ServiceYard",center.x,center.y)

func fixture(view,base,prop):
	match prop.kind:
		"Mast":
			mast = _part(view,base,prop,"RelayMast")
			view.light(base,Vector3(.78,2.67,1.31),"ffc278",.83,3.8)
		"Digger":
			_part(view,base,prop,"Crawler")
		"Dumpster":
			_part(view,base,prop,"SteelSkip")
		"power":
			_part(view,base,prop,"DieselGenerator")
			fan = _part(view,base,prop,"RadiatorFan",Vector3(-.217,.659,.414))
			running = _part(view,base,prop,"Running")
		"tower":
			_part(view,base,prop,"RadioDesk")
			signal_trace = _part(view,base,prop,"RadioSignal")
			radio_light = view.light(base,Vector3(0,1.52,.47),"53ffdc",1.3,2.6)
		"container":
			_part(view,base,prop,"ToolChest")
			view._supplies[prop.id] = _part(view,base,prop,"ToolSet")
		"story":
			_part(view,base,prop,"Transformer")
			view._stories[prop.id] = _part(view,base,prop,"Switchgear")
	view.shade(base,Vector3.UP*.049,prop.rect.size.x*1.35,prop.rect.size.y*1.45)

func _part(view,base,prop,model,offset := Vector3.ZERO):
	var piece = MeshInstance3D.new()
	piece.name = model
	piece.mesh = view.models[model]
	piece.position = offset
	base.add_child(piece)
	view._cut(piece,prop.rect,offset.y+piece.get_aabb().end.y,true)
	return piece

func sync(s,dt):
	var powered = s.get("power",false)
	if powered:
		fan.rotate_z(dt*12.)
	running.visible = powered
	signal_trace.visible = powered
	radio_light.visible = powered
