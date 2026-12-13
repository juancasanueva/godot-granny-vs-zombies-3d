extends "res://carnival.gd"

# The same four footprints drive the surf, minimap, collision and pathfinding.
const LOW = 12.0
const WARNING = 3.0
const HIGH = 8.0
var lobby = preload("res://beach_lobby.gd").new()
var movers = preload("res://beach_movers.gd").new()
var breakers = preload("res://beach_breakers.gd").new()
var hotels := []
var channels: Array[Rect2] = []
var high := false
var warning := false
var elapsed := 0.0
var shore := ShaderMaterial.new()
var flood := ShaderMaterial.new()
var buildings := []

func load_models(map):
	var kit = preload("res://models/block/beach.glb").instantiate()
	for part in kit.find_children("*","MeshInstance3D",true,false):
		map.models[part.name] = part.mesh
		part.mesh.surface_get_material(0).vertex_color_use_as_albedo = true
	kit.free()

func _place(map,kind,at,yaw := 0.0):
	var node = map._place(kind,at.x,at.y,0.124,yaw)
	var bounds = node.transform*node.get_aabb()
	var half = Vector2(bounds.size.x,bounds.size.z)*0.5
	if kind == "Palm" or kind == "TidePost":
		half = Vector2.ONE*0.52
	elif kind == "Parasol":
		half = Vector2(1.37,1.26)
	else:
		at = Vector2(bounds.get_center().x,bounds.get_center().z)
		half += Vector2.ONE*0.32
		if kind != "Hotel":
			buildings.append(bounds)
	# The lobby supplies walls and individual panes instead of a solid block.
	if kind != "Hotel":
		map._block(at,half)
	map.shade(map.street,Vector3(at.x,0.148,at.y),half.x*1.41,half.y*1.37)
	# Include Granny's silhouette when she rounds a hotel corner.
	_watch(node,bounds.grow(0.65) if kind == "Hotel" else bounds)
	foreground.back().parts.append(node)
	return node

func _sign(node,at,text,size,tint):
	var label := Label3D.new()
	label.position = at
	label.font_size = 88
	label.pixel_size = size/88.
	label.text = text
	label.outline_size = 4
	label.outline_modulate = Color("20192c")
	label.modulate = Color(tint)
	node.add_child(label)
	foreground.back().parts.append(label)
	return label

func build_block(map,kind,mid):
	var at = mid+Vector2.UP*1.5
	match kind:
		"hotel":
			var hotel = _place(map,"Hotel",at)
			hotels.append(foreground.back())
			for i in 5:
				var pos = Vector3(0,9.37-1.42*i,3.51)
				signs.append(_sign(hotel,pos,"HOTEL"[i],1.22,"fff2aa"))
			map.wire_lamp(hotel,light(hotel,Vector3(0,3.1,4.52),"ff648e",5.2,7.2))
		"restaurant":
			var shack = _place(map,"Seafood",at)
			_sign(shack,Vector3(0,3.94,2.29),"CRAB SHACK" if mid.x<0 else "SEAFOOD",.84,"ffdd84")
			_sign(shack,Vector3(0,1.47,2.44),"CLOSED",.41,"ffb299").rotation.z = -0.19
			map._lamp(at+Vector2(-5.84,3.31),"ff9966")
			map._block(at+Vector2(-5.84,3.31),Vector2.ONE*.41)
	for side in [-1,1]:
		var palm = mid+Vector2(side*6.44,5.87 if side>0 else -6.31)
		_place(map,"Palm",palm,mid.x+side)
		if mid.x != 0:
			_place(map,"Parasol",mid+Vector2(side*11.62,side*4.4),-side*.25)
			_place(map,"Palm",mid+Vector2(side*12.01,-side*3.36),side*2.7)
	return mid+Vector2.DOWN*4.55

func sight_lines(hero,camera):
	super.sight_lines(hero,camera)
	lobby.sight_lines(hero,camera)

func _plane(map,rect,mat,height):
	var node := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = rect.size
	node.mesh = plane
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position = Vector3(rect.get_center().x,height,rect.get_center().y)
	node.material_override = mat
	map.street.add_child(node)

func perimeter(map):
	shore.shader = preload("res://beach.gdshader")
	shore.set_shader_parameter("half_size",map.extent)
	shore.set_shader_parameter("radius",map.RADIUS)
	shore.set_shader_parameter("avenue",map.avenues.back())
	var half = map.extent+Vector2.ONE*82
	_plane(map,Rect2(map.center-half,2*half),shore,0.135)
	flood.shader = shore.shader
	flood.set_shader_parameter("crossing",true)
	for x in map.avenues:
		for z in [-17,-41]:
			var mid = Vector2(x,z)
			var rect = Rect2(mid-Vector2(8,2.2),Vector2(16,4.4))
			channels.append(rect)
			# Leave room for the curl of foam beyond the solid waterline.
			_plane(map,rect.grow(0.55),flood,0.175)
			for side in [-1,1]:
				var post = _place(map,"TidePost",mid+Vector2(5.77*side,3.18*side))
				map.wire_lamp(post,light(post,Vector3.UP*2.12,"ffc474",1.82,3.18))
	for s in [-1,1]:
		for i in range(-4,5):
			var p = Vector2(i*10,map.center.y+s*(map.extent.y+6.37))
			var palm = map._place("Palm",p.x,p.y,0.12,i)
			map.tall.append(palm)
			if i%2:
				map._lamp(p+Vector2(2.4,-s*0.56),"ffb878")
	lobby.build(map)
	movers.build(map)
	breakers.build(map)

# Non-destructible scenery uses the same camera cutaway as the fairground.
func first_hit(start,end,closest):
	var distance = start.distance_squared_to(closest.point) if closest else INF
	for bounds in buildings:
		var point = bounds.intersects_segment(start,end)
		if point != null and start.distance_squared_to(point)<distance:
			distance = start.distance_squared_to(point)
			closest = {gate={wall=true},point=point}
	closest = movers.first_hit(start,end,closest)
	return breakers.first_hit(start,end,closest)

func _water(phase):
	warning = phase >= LOW-WARNING and phase < LOW
	var rise = smoothstep(LOW-WARNING,LOW,phase)
	for mat in [shore,flood]:
		mat.set_shader_parameter("rise",rise)
		mat.set_shader_parameter("clock",elapsed)

func reset(map):
	if high:
		for rect in channels:
			map.remove_block(rect)
	high = false
	elapsed = 0.0
	_water(0.)
	lobby.reset(map)
	movers.reset(map)
	breakers.reset(map)

func _dry(game,node):
	if not is_instance_valid(node):
		return
	var p = Vector2(node.position.x,node.position.z)
	for rect in channels:
		if rect.has_point(p):
			node.position = game.district.constrain(node.position)
			node.position.y = game.ground(node.position)
			return

func advance(game,dt,motion=Vector3.ZERO):
	_advance_tide(game,dt)
	movers.step(game,dt,motion)
	breakers.step(game,dt,motion)

func _advance_tide(game,dt):
	elapsed += dt
	var phase = fposmod(elapsed,LOW+HIGH)
	_water(phase)
	var closed = phase >= LOW
	if closed == high:
		return
	high = closed
	for rect in channels:
		if high:
			game.district.add_block(rect)
		else:
			game.district.remove_block(rect)
	breakers.tide(game,high)
	_dry(game,game.hero)
	for ball in game.district.traffic.props.balls:
		_dry(game,ball.root)
	for enemy in game.enemies:
		enemy.repath = 0.0
		_dry(game,enemy.node)
	for mission in game.mission.contracts():
		for actor in mission.crew.members:
			actor.route.repath = 0.0
			_dry(game,actor)
	if is_instance_valid(game.sidekick.model):
		game.sidekick._route.repath = 0.0
		_dry(game,game.sidekick.model)
	for item in game.loot.items:
		_dry(game,item.node)
