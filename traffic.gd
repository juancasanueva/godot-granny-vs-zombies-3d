extends RefCounted

const KIT := preload("res://models/block/traffic.glb")
const PAINT = ["Orchard","Rusty","Mulberry","Bluebell"]
const HALF = Vector2(1.54,0.82)
var cars := []
var gates := []
var work_sites := []
var props = preload("res://props.gd").new()
var oil = preload("res://oil_barrels.gd").new()
var vehicles = preload("res://vehicles.gd").new()
var city
var interiors
var carnival
var station
var beach

func build(map):
	city = map.city
	interiors = map.interiors
	carnival = map.carnival
	station = map.station
	beach = map.beach
	var kit = KIT.instantiate()
	for part in kit.find_children("*","MeshInstance3D",true,false):
		map.models[part.name] = part.mesh
		part.mesh.surface_get_material(0).vertex_color_use_as_albedo = true
	kit.free()
	props.build(map)
	if map.mall:
		_car(map,Vector2(-44,-53),0)
		_car(map,Vector2(-38,-53),PI)
		return
	var w = map.extent.x
	var z = map.center.y
	# Keep the arrival group, zebra crossings and closed lanes clear.
	_car(map,Vector2([-14.6,-21.2,-24.8][map.road_layout],2.1),0)
	_car(map,Vector2(17.7 if map.road_layout != 2 else 25.8,-2.14),PI)
	_car(map,Vector2(-w-1.94,z+1.6),-PI/2)
	_car(map,Vector2(w-2.1,z-2.2),PI/2)
	_car(map,Vector2(-24.6 if map.road_layout == 2 else -19.1,2*z-2.04),PI)
	_car(map,Vector2(1.2,2*z+2.16),0)
	if map.index:
		_car(map,Vector2(7.7,z-2.1),PI)
		_car(map,Vector2(-w+11.8,z+2.1),0)
	if map.road_layout == 2:
		_car(map,Vector2(4.85,2.28),PI)
	if city:
		# Stagger the stalled cars so there's always an open lane.
		_car(map,Vector2(-30.8,-1.92),0,"BurntCar")
		_car(map,Vector2(14.24,-15.65),-PI/2,"BurntVan")
		_car(map,Vector2(28.1,-48.18),PI,"BurntPickup")
		_car(map,Vector2(-5.72,-52.05),0,"BurntVan")
		_car(map,Vector2(33.0,2.1),0,"BurntPickup")
		_car(map,Vector2(-17.8,-11.2),PI/2,"Bluebell")
		_car(map,Vector2(-14.22,-38.6),-PI/2,"Rusty")
		_car(map,Vector2(31.2,-23.0),0,"Orchard")
		_car(map,Vector2(-29.6,-26.9),PI,"Mulberry")

	# Single-lane closures lead to a paired closure on the far street.
	var w_offset = map.extent.x-1.82
	if station:
		_work(map,Vector2(25,2.1),Vector2.RIGHT)
		_work(map,Vector2(-28,z-2.1),Vector2.LEFT)
		return
	if beach:
		# The tide closes the avenues; keep the outer detour open.
		return
	_work(map,Vector2([16.0,10.5,9.3][map.road_layout],1.85),Vector2.RIGHT if map.road_layout == 2 else Vector2.LEFT)
	_work(map,Vector2(-w_offset,-13.6),Vector2.DOWN)
	_work(map,Vector2(w+1.82,2*z+13.4),Vector2.UP)
	var far_x = [-7.8,18.3,8.2][map.road_layout]
	for side in [-1,1]:
		_work(map,Vector2(far_x,2*z+side*1.72),Vector2.RIGHT*side,side>0)
	if map.index:
		_work(map,Vector2(-20 if map.index==1 else -9,z-1.85),Vector2.RIGHT)

func _work(map,at,approach,signed := true):
	work_sites.append({at=at,sideways=approach.x!=0,signed=signed})
	props.mark_lane(map,at,approach)

func _car(map, at, yaw, model := ""):
	if model.is_empty():
		model = PAINT[(cars.size()+map.index)%PAINT.size()]
		if city:
			model = "PoliceCruiser" if cars.size()%2 == 0 else "Ambulance"
	var car = map._place(model,at.x,at.y,map.elevation(at) if map.mall else 0.0,yaw)
	if model in ["PoliceCruiser","Ambulance"]:
		city.wire_beacons(map,car)
	cars.append(car)
	var across = absf(sin(yaw))>0.5
	map._block(at,Vector2(1.38,2.64) if across else Vector2(2.64,1.38))
	map.shade(car,Vector3.UP*0.018,3.54,1.81)
	if model.begins_with("Burnt"):
		return
	map.light(car,Vector3(2.63,0.68,0),"ffdfa1",0.86,2.62)
	map.light(car,Vector3(-2.39,0.71,0),"ff4826",0.49,1.74)
	vehicles.register(car)

func reset(map):
	vehicles.reset()
	if city:
		city.reset(map)
	props.reset()
	if map.mall:
		return
	for gate in gates:
		map.remove_block(gate.rect)
		gate.node.free()
	gates.clear()
	# A gate may have been pushed onto a destroyed attraction. Remove its
	# old grid cells before restoring the attraction's footprint.
	if carnival:
		carnival.reset(map)
	if station:
		station.reset(map)
		map.railway.reset()
	if beach:
		beach.reset(map)
	for side in [-1,1]:
		_gate(map,Vector2(-7.48,side*1.72),true,side<0)
		_gate(map,Vector2(map.avenues[-1]+side*1.72,-16 if station else -8.6),false,side>0)
		_gate(map,Vector2(map.extent.x+side*1.72,map.center.y+(4.65 if map.index==0 else 7.3)),false,side<0)
		if map.index:
			_gate(map,Vector2(-1.9,map.center.y+side*1.72),true,side>0)

	for site in work_sites:
		_gate(map,site.at,site.sideways,site.signed)
	oil.reset(map)

func _part(map, root, name, pos):
	var part := MeshInstance3D.new()
	part.name = name
	part.mesh = map.models[name]
	part.position = pos
	root.add_child(part,true)
	return part

func _gate(map, at, sideways, signed):
	var node = map.group(map.street,Vector3(at.x,0,at.y))
	node.name = "Roadblock"
	node.rotation.y = PI/2 if sideways else 0
	var half = Vector2(HALF.y,HALF.x) if sideways else HALF
	var rect = Rect2(at-half,half*2)
	map.add_block(rect)
	for side in [-1,1]:
		_part(map,node,"Support",Vector3(side*1.24,0,0))
		_part(map,node,"Beacon",Vector3(side*0.88,1.49,0))
	for height in [0.57,1.22]:
		_part(map,node,"Stripe",Vector3(0,height,0))
	if signed:
		_part(map,node,"Placard",Vector3(0,0.952,0.124))
		_part(map,node,"Placard",Vector3(0,0.952,-0.124)).rotation.y = PI
	map.shade(node,Vector3.UP*0.022,1.97,0.78)
	var lamp = map.light(node,Vector3(0,1.71,0.32),"ff971b",1.3,2.32)
	gates.append({node=node,rect=rect,lamp=lamp,hp=3,wobble=0.,phase=at.x+at.y})

func step(game, dt, motion):
	vehicles.step(game,dt)
	if city:
		city.step(game.clock)
	if carnival:
		carnival.step(game.clock,dt)
	if station:
		station.step(game.clock,dt,game.settings.values.flashes)
		game.district.railway.step(game,dt)
	if beach:
		beach.advance(game,dt,motion)
	props.step(game,dt,motion)
	for gate in gates:
		gate.lamp.light_energy = 0.25+1.92*pow(maxf(0,sin(game.clock*5.2+gate.phase)),4)
		gate.wobble = maxf(0,gate.wobble-dt)
		gate.node.rotation.x = sin(gate.wobble*34)*gate.wobble*0.4
		if motion.is_zero_approx():
			continue
		var point = game.hero.position+motion
		var next = Vector2(point.x,point.z)
		if not gate.rect.has_point(next):
			continue
		var offset = next-gate.rect.get_center()
		var margin = gate.rect.size/2-offset.abs()
		var shift = Vector2(motion.x,0) if margin.x < margin.y else Vector2(0,motion.z)
		if shift.dot(offset)<0:
			_push(game,gate,shift*0.74)

func _push(game,gate,shift):
	var map = game.district
	var target = Rect2(gate.rect.position+shift,gate.rect.size)
	# Don't push into the scenery, a crate, another barrier or a live actor.
	if map.ring(target.get_center())>3.18:
		return
	if beach and beach.channels.any(func(r): return r.grow(0.65).intersects(target)):
		return
	for rect in map.obstacles:
		if rect != gate.rect and rect.intersects(target.grow(0.23)):
			return
	for crate in game.loot.crates:
		var p = crate.node.position
		if target.grow(0.36).has_point(Vector2(p.x,p.z)):
			return
	for enemy in game.enemies:
		var p = enemy.node.position
		if target.has_point(Vector2(p.x,p.z)):
			return
	map.remove_block(gate.rect)
	gate.rect = target
	map.add_block(target)
	var pos = target.get_center()
	gate.node.position = Vector3(pos.x,map.elevation(pos),pos.y)

func first_hit(start, end):
	var closest = null
	var distance = INF
	for gate in gates:
		var p = gate.node.position
		var half = Vector3(gate.rect.size.x/2-0.31,1,gate.rect.size.y/2-0.31)
		var bounds = AABB(p+Vector3.UP-half,half*2)
		var point = bounds.intersects_segment(start,end)
		if point != null and start.distance_squared_to(point)<distance:
			distance = start.distance_squared_to(point)
			closest = {gate=gate,point=point}
	closest = vehicles.first_hit(start,end,closest)
	if station:
		return station.first_hit(start,end,closest)
	if carnival:
		return carnival.first_hit(start,end,closest)
	if beach:
		closest = beach.first_hit(start,end,closest)
	return interiors.first_hit(start,end,closest)

func projectile_hit(start, end):
	return oil.projectile_hit(start,end,first_hit(start,end))

func blast(game,center,radius):
	vehicles.blast(game,center,radius)
	if station:
		station.blast(game,center,radius)
	if interiors.glass:
		interiors.glass.blast(game,center,radius)
	if carnival:
		carnival.blast(game,center,radius)
	if beach:
		beach.movers.blast(game,center,radius)
		beach.breakers.blast(game,center,radius)
	props.blast(center,radius)
	for gate in gates.duplicate():
		if center.distance_to(gate.node.position)<radius+0.52:
			hit(game,gate,3)
	oil.ignite_nearby(game,center,radius)

func hit(game,gate,amount):
	if gate.has("mover"):
		beach.movers.hit(game,gate,amount)
		return
	if gate.has("breaker"):
		beach.breakers.hit(game,gate,amount)
		return
	if gate.has("booth"):
		station.hit(game,gate,amount)
		return
	if gate.has("vehicle"):
		vehicles.hit(game,gate,amount)
		return
	if gate.has("attraction"):
		carnival.hit(game,gate,amount)
		return
	if gate.has("wall"):
		return
	if gate.has("pane"):
		interiors.glass.hit(game,gate,amount)
		return
	var pos = gate.node.position+Vector3.UP
	game.spray(pos,"+ffbc35",6)
	gate.hp -= amount
	gate.wobble = 0.24
	if gate.hp>0:
		game.sound("bounce")
		return
	game.district.remove_block(gate.rect)
	gates.erase(gate)
	game.sound("clear")
	game.shake = maxf(game.shake,0.12)
	# Reuse the assembled GLB pieces as tumbling debris, not a second model.
	for part in gate.node.get_children():
		if part is MeshInstance3D and part.mesh is not PlaneMesh:
			part.reparent(game.effects)
			var velocity = (part.position-pos)*1.8 + Vector3.UP*3.6
			velocity += Vector3.RIGHT.rotated(Vector3.UP,part.position.y*5)*1.55
			game.effects._add(part,"chip",1.14,velocity)
	gate.node.queue_free()
