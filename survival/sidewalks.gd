extends RefCounted

# A single shared batch of paving slabs and curbs per block. The sunken joints
# show the darker foundation below; there are no collision seams at the ramps.
const TILES = ["a39b99","aca69d","a59fa1","b3aba4","a49e9c"]
var paving: MultiMesh

func build(view,base,center):
	if not paving:
		paving = _paving()
	var path := MultiMeshInstance3D.new()
	path.name = "Sidewalk"
	path.multimesh = paving
	path.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	base.add_child(path)
	# Paint one crossing per shared road edge, never over the canal or boundary.
	if center.x < 26:
		_crossing(view,base,Vector3(13,0,8.75),0)
	if center.y < 0 and center.y != -78:
		_crossing(view,base,Vector3(-8.75,0,13),PI/2)

func _paving() -> MultiMesh:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	var slab := BoxMesh.new()
	var concrete := StandardMaterial3D.new()
	concrete.vertex_color_use_as_albedo = true
	concrete.roughness = .73
	slab.material = concrete
	batch.mesh = slab
	# Each side owns the corner at its clockwise end.
	batch.instance_count = 4*(17*2+1+10)
	var index = 0
	for side in 4:
		var turn = Basis(Vector3.UP,PI/2*side)
		for tile in 17:
			var corner = tile==16
			var x = 8.67 if corner else -7.5+tile
			var tint = TILES[(tile*3+side)%TILES.size()]
			index = _slab(batch,index,turn,Vector3(x,-.034,8.665),
				Vector3(1.30 if corner else .964,.056,1.30),tint)
			var curb = "cfbfa8" if not corner else "e5cc98"
			index = _slab(batch,index,turn,Vector3(8.75 if corner else x,-.034,9.42),
				Vector3(1.47 if corner else .977,.079,.16),curb)
		index = _slab(batch,index,turn,Vector3(9.42,-.034,8.67),
			Vector3(.16,.079,1.30),"e5cc98")
		# Contrasting ribbed corner pads lead to the zebra crossings.
		for i in 5:
			for z in [8.14,9.16]:
				index = _slab(batch,index,turn,Vector3(8.27+.20*i,0,z),
					Vector3(.104,.016,.23),"f2b74c")
	return batch

func _slab(batch,index,turn,p,size,tint):
	batch.set_instance_transform(index,Transform3D(turn*Basis.from_scale(size),turn*p))
	batch.set_instance_color(index,Color(tint).srgb_to_linear())
	return index+1

func _crossing(view,base,at,angle):
	var path = view.group(base,at)
	path.name = "Crosswalk"
	path.rotation.y = angle
	for i in 7:
		view.box(path,Vector3((i-3)*.95,-.029,0),Vector3(.47,.015,1.45),"dfd6bf")
