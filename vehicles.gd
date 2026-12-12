extends RefCounted

const DURABILITY = 8
var fleet := []
var finish := ShaderMaterial.new()

func _init():
	finish.shader = preload("res://vehicles.gdshader")

func register(car):
	# A pair of parking bays can share a navigation block, but not a hit box.
	var bounds = car.transform * car.get_aabb()
	var hood = car.transform * Vector3(1.63,1.18,0)
	fleet.append({vehicle=true,node=car,bounds=bounds,hood=hood,hp=DURABILITY,
		lights=car.find_children("*","Light3D",true,false),smoke=0.,cooling=0.})

func reset():
	for car in fleet:
		if car.hp == DURABILITY:
			continue
		car.node.material_override = null
		car.hp = DURABILITY
		car.cooling = 0.
		for light in car.lights:
			light.show()

func first_hit(start,end,closest):
	var distance = start.distance_squared_to(closest.point) if closest else INF
	for car in fleet:
		if car.hp == 0:
			continue
		var point = car.bounds.intersects_segment(start,end)
		if point != null and start.distance_squared_to(point) < distance:
			distance = start.distance_squared_to(point)
			closest = {gate=car,point=point}
	return closest

func blast(game,center,radius):
	for car in fleet:
		var nearest = center.clamp(car.bounds.position,car.bounds.end)
		if car.hp > 0 and nearest.distance_squared_to(center) <= radius*radius:
			hit(game,car,car.hp)

func hit(game,car,amount):
	if car.hp == 0:
		return
	car.hp = maxi(0,car.hp-amount)
	car.node.material_override = finish
	car.node.set_instance_shader_parameter("damage",1.0-float(car.hp)/DURABILITY)
	car.node.set_instance_shader_parameter("heat",1.0-float(car.hp)/DURABILITY)
	for light in car.lights:
		light.hide()
	for i in 7:
		var ray = Vector3.RIGHT.rotated(Vector3.UP,i*TAU/7)
		var spark = game.art.ball(game.effects,car.hood,Vector3(0.05,0.12,0.05),"+ffbc35")
		game.effects._add(spark,"chip",0.35,ray*1.9+Vector3.UP*(1.4+i%3))
	_smoke(game,car)
	if car.hp > 0:
		game.sound("clang")
		return
	# This is a visual blast. Don't propagate it back through traffic and oil.
	car.cooling = 6.0
	game.effects.detonate(car.node.position,3.0)
	game.sound("boom")
	game.shake = maxf(game.shake,0.19)

func step(game,dt):
	for car in fleet:
		if car.hp == DURABILITY:
			continue
		if car.hp == 0:
			if car.cooling == 0:
				continue
			car.cooling = maxf(0,car.cooling-dt)
			car.node.set_instance_shader_parameter("heat",car.cooling/6.0)
			if car.cooling == 0:
				continue
		car.smoke -= dt
		if car.smoke <= 0:
			_smoke(game,car)

func _smoke(game,car):
	var severity = 1.0-float(car.hp)/DURABILITY
	var drift = Vector3(0.43,1.66,sin(game.clock*4.3)*0.38)
	var tint = Color("9b989bca").lerp(Color("25212cec"),severity)
	game.effects._puff(car.hood,tint,0.95+severity,drift,1.55)
	car.smoke = 0.26-severity*0.14
