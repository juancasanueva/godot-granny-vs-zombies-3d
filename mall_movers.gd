extends RefCounted

# Park the rentals along the storefronts; leave both avenues and the outer loop clear.
const CARS = [
	Vector3(-4.3,.68,-3.6), Vector3(23,-.81,-7.2), Vector3(-29,1.28,-7.6),
	Vector3(54,.5,-6.8), Vector3(-53,-.34,-8.6), Vector3(9.7,.73,-28),
	Vector3(-10.6,1.48,-40), Vector3(28,-.35,-38.5),
]
const VALETS = [
	Vector3(-58.4,.4,-49.9), Vector3(-22.8,-1.2,-46.5),
	Vector3(-46.2,1.09,-37.4), Vector3(-29,-.47,-38.1),
	Vector3(55.8,-.4,-39.2), Vector3(34.8,.82,-37.2),
	Vector3(-23,.25,-8.2), Vector3(31,-1.2,-6.4),
]
const BOARDS = [
	Vector2(4.5,-4.8), Vector2(-10.6,-11.2), Vector2(26.5,-9), Vector2(-49,-9),
	Vector2(51.1,-9.6), Vector2(-37.8,-8), Vector2(-5.3,-27.9), Vector2(5,-28),
	Vector2(-9.8,-43), Vector2(9.7,-42), Vector2(23.7,-42.5), Vector2(51.6,-38.7),
]
const BALLS = [
	Vector2(-2.6,-5.7), Vector2(5.8,-3.1), Vector2(-25.4,-6), Vector2(26,-6.3),
	Vector2(48.7,-6.4), Vector2(-54.5,-6.6), Vector2(-9.3,-27.7), Vector2(7.5,-27.3),
	Vector2(-58,-45.9), Vector2(-22.1,-50.5), Vector2(-38,-37.8), Vector2(10.3,-38.5),
	Vector2(32,-39.3), Vector2(47.7,-38),
]

func build(map,props):
	var kit = preload("res://models/block/mall_movers.glb").instantiate()
	for part in kit.find_children("*","MeshInstance3D",true,false):
		map.models[part.name] = part.mesh
		part.mesh.surface_get_material(0).vertex_color_use_as_albedo = true
	kit.free()

	# Keep the original cart forks, contact rules, blast response and replay homes.
	for kind in ["RideOn","ValetCart"]:
		for pose in (CARS if kind=="RideOn" else VALETS):
			props._cart(map,Vector2(pose.x,pose.z),pose.y)
			_dress(props.loose.back(),map,kind)
	for kind in ["SaleBoard","Basketball"]:
		for at in (BOARDS if kind=="SaleBoard" else BALLS):
			props._movable(map,at,kind=="Basketball")
			_dress(props.loose.back(),map,kind)

func _dress(item,map,kind):
	item.model.name = kind
	item.model.mesh = map.models[kind]
