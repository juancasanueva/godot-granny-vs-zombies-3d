extends "res://carnival_art.gd"

var attractions := []
var foreground := []
var powered := true

func _ride(map, kind, at, half, height, hp, variant := 0):
	var node = group(map.street,Vector3(at.x,0.124,at.y))
	node.name = kind+str(attractions.size()) if map.street.has_node(kind) else kind
	var rect = Rect2(at-half,half*2)
	map.obstacles.append(rect)
	var bounds = AABB(node.position-Vector3(half.x,0,half.y),Vector3(half.x*2,height,half.y*2))
	match kind:
		"FerrisWheel": wheel(node)
		"HauntedHouse": haunted_house(node)
		"BigTop": big_top(node,variant)
		"TicketBooth": ticket_booth(node)
		"FoodTruck": food_truck(node,variant)
		"BumperCar": bumper_car(node,variant)
	shade(node,Vector3.UP*0.024,half.x*1.52,half.y*1.52)
	_watch(node,bounds)
	attractions.append({attraction=true,node=node,rect=rect,bounds=bounds,hp=hp,max_hp=hp,wobble=0.})

func _watch(node,bounds):
	var parts = node.find_children("*","GeometryInstance3D",true,false)
	foreground.append({node=node,bounds=bounds,parts=parts,faded=false})

func _tickets(map, at):
	_ride(map,"TicketBooth",at,Vector2(1.59,1.43),4.1,3)

func _truck(map, at, variant):
	_ride(map,"FoodTruck",at,Vector2(3.49,1.77),3.7,5,variant)

func _cars(map, mid):
	var floor_at = Vector3(mid.x,0.135,mid.y)
	box(map.street,floor_at,Vector3(19,0.014,10.6),"433557")
	for s in [-1,1]:
		box(map.street,floor_at+Vector3(s*9.39,0.01,0),Vector3(0.17,0.01,10.6),GOLD)
		box(map.street,floor_at+Vector3(0,0.01,s*5.2),Vector3(18.6,0.01,0.16),GOLD)
		hoop(map.street,floor_at+Vector3(s*5,0.01,0),3.12,0.051,"da706b")
		_glow(map.street,floor_at+Vector3(s*5,2.1,1),MINT if s<0 else PINK,8.)
		map._block(mid+Vector2(s*5.22,-6.1),Vector2.ONE*0.39)
	for i in 4:
		var offset = [Vector2(-7.3,1.8),Vector2(-3.4,-3.3),Vector2(1.1,-1.7),Vector2(6.6,2.2)][i]
		_ride(map,"BumperCar",mid+offset,Vector2(1.65,1.64),1.45,2,i)

func build_block(map, kind, mid):
	match kind:
		"wheel":
			_ride(map,"FerrisWheel",mid+Vector2(-4.2,3),Vector2(5.65,2.72),11.7,9)
			_tickets(map,mid+Vector2(4.5,4.45))
			_truck(map,mid+Vector2(5,-3.25),1)
			return mid+Vector2(0,6.8)
		"haunted":
			_ride(map,"HauntedHouse",mid+Vector2(0,-3.5),Vector2(5.1,3.6),10,9)
			_tickets(map,mid+Vector2(-7.8,2))
			_tickets(map,mid+Vector2(7.7,3.4))
		"midway":
			_truck(map,mid+Vector2(-5.6,-2.5),0)
			_truck(map,mid+Vector2(4,-3.1),1)
			_tickets(map,mid+Vector2(8,3.1))
			_tickets(map,mid+Vector2(-7.9,3.7))
			for i in [-1,0]:
				var at = Vector3(mid.x+9*i+4.5,0.12,mid.y)
				var line = festoon(map.street,at,0.)
				_watch(line,AABB(at-Vector3(4.5,0,0.18),Vector3(9,3.6,0.36)))
			tube(map.street,Vector3(mid.x+9,1.86,mid.y),0.11,0.11,3.48,TEAL,8)
			for i in [-1,0,1]:
				map._block(mid+Vector2(9*i,0),Vector2.ONE*0.39)
		"circus","sideshow":
			var side = signf(mid.x)
			_ride(map,"BigTop",mid+Vector2(side*3,-1.6),Vector2(4.56,4.56),8.4,7,int(side>0))
			_truck(map,mid+Vector2(-side*6.6,-2.9),int(side<0))
			_tickets(map,mid+Vector2(-side*6,3.8))
			return mid+Vector2(0,4.7)
		"dodgems":
			_cars(map,mid)
			_tickets(map,mid+Vector2(8,-4.7))
			var arch = group(map.street,Vector3(mid.x,0.12,mid.y-6.1))
			marquee(arch,Vector3.UP*3.55,"DODGEMS",10.8)
			_watch(arch,AABB(arch.position-Vector3(5.4,0,0.14),Vector3(10.8,4.35,0.28)))
	return mid+Vector2(0,3.1)

func perimeter(map):
	var north = -map.extent.y*2
	for side in [-1,1]:
		for i in range(-4,5):
			var z = north-7.6 if side<0 else 7.6
			festoon(map.street,Vector3(i*9,0.12,z),0)
			if i%2:
				map._lamp(Vector2(i*9,z-side*1.6),"ff9745" if side<0 else "ff6797")
			if side<0 or abs(i)>1:
				var p = Vector3(i*9,0.124,z+side*6.4)
				canopy(map.street,p,3.9,3.3,RED if i%2 else TEAL)
		for i in range(-2,3):
			festoon(map.street,Vector3(side*(map.extent.x+7.5),0.12,map.center.y+i*9),PI/2)
	marquee(map.street,Vector3(1,4.8,north-8),"MIDNIGHT FAIR",14)

# Game time, not an independent tween: a paused or hidden district stays still.
func step(time,dt):
	rotor.rotation.z = time*0.24
	for seat in gondolas:
		seat.rotation.z = -rotor.rotation.z
	for ride in attractions:
		if ride.wobble>0:
			ride.wobble = maxf(0,ride.wobble-dt)
			ride.node.rotation.x = sin(ride.wobble*46)*ride.wobble*0.22
	if powered:
		for i in lights.size():
			var phase = time+i*2.7
			var dip = fposmod(phase,4.9)
			var flicker = 0.1 if dip<0.08 or (dip>0.15 and dip<0.26) else 1.0
			lights[i].light_energy = (4.7+0.7*sin(phase*11))*flicker
		for i in circuits.size():
			var t = fposmod(time+i*0.62,3.7)
			circuits[i].emission_energy_multiplier = 0.1 if t>3.44 and t<3.56 else 2.8+0.6*sin(time*6+i)

func set_power(on):
	powered = on
	for lamp in lights:
		lamp.visible = on
	for label in signs:
		label.visible = on
	for circuit in circuits:
		circuit.emission_enabled = on

func sight_lines(hero,camera):
	for prop in foreground:
		if not prop.node.visible:
			continue
		var blocked = prop.bounds.intersects_segment(hero+Vector3.UP,camera) != null
		if blocked != prop.faded:
			prop.faded = blocked
			for part in prop.parts:
				part.transparency = 0.87 if blocked else 0.

func first_hit(start,end,closest):
	var distance = start.distance_squared_to(closest.point) if closest else INF
	for ride in attractions:
		if ride.hp <= 0:
			continue
		var point = ride.bounds.grow(-0.2).intersects_segment(start,end)
		if point != null and start.distance_squared_to(point)<distance:
			distance = start.distance_squared_to(point)
			closest = {gate=ride,point=point}
	return closest

func blast(game,center,radius):
	var p = Vector2(center.x,center.z)
	for ride in attractions:
		var closest = p.clamp(ride.rect.position,ride.rect.end)
		if ride.hp>0 and p.distance_to(closest)<=radius:
			hit(game,ride,ride.hp)

func hit(game,ride,amount):
	var pos = ride.node.position+Vector3.UP
	var offset = game.hero.position-pos
	offset.y = 0
	var impact = pos+offset.clamp(-ride.bounds.size/2,ride.bounds.size/2)
	game.spray(impact,"+ffc345",7)
	ride.hp = maxi(0,ride.hp-amount)
	ride.wobble = 0.18
	if ride.hp>0:
		game.sound("clang")
		return
	game.district.remove_block(ride.rect)
	ride.node.hide()
	game.shake = maxf(game.shake,0.17)
	game.sound("clear")
	for i in 22:
		var radial = Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
		var center = pos+radial*ride.bounds.size*0.42
		var piece = box(game.effects,center,Vector3(0.54,0.12,0.19),[RED,GOLD,TEAL,IVORY][i%4])
		game.effects._add(piece,"chip",1.3,radial*2.9+Vector3.UP*(2+i%6))

func reset(map):
	for ride in attractions:
		if ride.hp == 0:
			map.add_block(ride.rect)
		ride.hp = ride.max_hp
		ride.wobble = 0
		ride.node.rotation.x = 0
		ride.node.show()
	for prop in foreground:
		if prop.faded:
			for part in prop.parts:
				part.transparency = 0
			prop.faded = false
	set_power(true)
	step(0.,0.)
